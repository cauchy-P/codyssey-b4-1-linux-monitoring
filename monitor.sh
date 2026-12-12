#!/usr/bin/env bash
set -u
app_path="${AGENT_HOME:-/home/agent-admin/agent-app}/agent-app-linux-arm64"
log_dir=/var/log/agent-app
log_file="$log_dir/monitor.log"
pid=$(pgrep -f "^${app_path}$" | head -n 1 || true)
if [[ -z "$pid" ]]; then
  printf '[ERROR] application process is not running\n' >&2
  exit 1
fi
# The packaged app launches a child worker; measure the worker when present.
worker_pid=$(pgrep -P "$pid" -f "^${app_path}$" | head -n 1 || true)
[[ -z "$worker_pid" ]] || pid=$worker_pid
if ! ss -H -ltn 'sport = :15034' | grep -q .; then
  printf '[ERROR] TCP port 15034 is not listening\n' >&2
  exit 1
fi
read -r cpu mem < <(ps -p "$pid" -o %cpu=,%mem= | awk '{print $1, $2}')
disk=$(df -P / | awk 'NR==2 {gsub(/%/, "", $5); print $5}')
if ! sudo -n /usr/sbin/ufw status 2>/dev/null | grep -q '^Status: active'; then
  printf '[WARNING] firewall is inactive or cannot be checked\n'
fi
awk -v v="$cpu" 'BEGIN {if (v > 20) print "[WARNING] CPU threshold exceeded"}'
awk -v v="$mem" 'BEGIN {if (v > 10) print "[WARNING] memory threshold exceeded"}'
awk -v v="$disk" 'BEGIN {if (v > 80) print "[WARNING] disk threshold exceeded"}'
mkdir -p "$log_dir"
(
  flock -x 9
  if [[ -f "$log_file" ]] && (( $(stat -c %s "$log_file") >= 10485760 )); then
    rm -f "$log_file.9"
    for ((i=8; i>=1; i--)); do
      [[ ! -e "$log_file.$i" ]] || mv "$log_file.$i" "$log_file.$((i+1))"
    done
    mv "$log_file" "$log_file.1"
  fi
  printf '[%s] PID:%s CPU:%s%% MEM:%s%% DISK_USED:%s%%\n' "$(date '+%Y-%m-%d %H:%M:%S')" "$pid" "$cpu" "$mem" "$disk" >> "$log_file"
) 9>"$log_dir/.monitor.lock"
printf 'PID:%s CPU:%s%% MEM:%s%% DISK_USED:%s%%\n' "$pid" "$cpu" "$mem" "$disk"
