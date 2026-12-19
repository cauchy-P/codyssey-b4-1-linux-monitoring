#!/usr/bin/env bash
# Run as root in the running B4-1 VM. Arguments are monitor and expected key SHA-256.
set -euo pipefail
export LC_ALL=C
home=/home/agent-admin/agent-app
monitor=$home/bin/monitor.sh
admin() { runuser -u agent-admin -- "$@"; }
date -u
grep '^PRETTY_NAME=' /etc/os-release
uname -sm
printf '%s  %s\n' "$1" "$monitor" | sha256sum -c -
echo '=== key (exact bytes including final newline) ==='
admin stat -c '%n %U:%G %a' "$home/api_keys/t_secret.key"
test "$(admin sha256sum "$home/api_keys/t_secret.key" | cut -d' ' -f1)" = "$2"
admin cmp "$home/api_keys/t_secret.key" "$home/api_keys/secret.key"
echo 'PASS t_secret.key equals specified line and secret.key'
echo '=== VM listener ==='
socket=$(ss -H -ltnp 'sport = :15034')
echo "$socket"
grep -F '0.0.0.0:15034' <<< "$socket" | grep -q agent-app
pid=$(sed -n 's/.*pid=\([0-9]*\).*/\1/p' <<< "$socket")
readlink "/proc/$pid/exe"
tr '\0' '\n' < "/proc/$pid/environ" | grep '^AGENT_KEY_PATH='
echo '=== UFW as agent-admin ==='
admin id
rc=0
admin /usr/sbin/ufw status || rc=$?
echo "without sudo exit=$rc"
test "$rc" -ne 0
before=$(admin sudo -n /usr/sbin/ufw status)
echo "$before"
grep -q '^Status: active' <<< "$before"
echo 'sudo -n ufw status exit=0'
echo '=== isolated network namespace, temporary TCP listener, real VM process and UFW ==='
unshare -n runuser -u agent-admin -- python3 - "$monitor" <<'PY'
import socket, subprocess, sys
from pathlib import Path
log = Path('/var/log/agent-app/monitor.log')
with socket.socket() as listener:
    listener.bind(('0.0.0.0', 15034))
    listener.listen()
    status = subprocess.check_output(['sudo','-n','/usr/sbin/ufw','status'], text=True)
    print(status, end='')
    assert status.startswith('Status: inactive')
    size = log.stat().st_size
    result = subprocess.run([sys.argv[1]], capture_output=True, text=True)
    print(result.stdout, result.stderr, sep='', end='')
    print('monitor exit=', result.returncode, sep='')
    assert result.returncode == 0 and '[WARNING] firewall' in result.stdout
    line = result.stdout.strip().splitlines()[-1]
    assert line.startswith('PID:') and line in log.read_bytes()[size:].decode()
    print('PASS monitor.log appended after warning')
PY
test "$before" = "$(admin sudo -n /usr/sbin/ufw status)"
echo 'PASS VM UFW active and rules unchanged'
