#!/usr/bin/env bash
set -u
app_home=/home/agent-admin/agent-app
monitor="$app_home/bin/monitor.sh"
failures=0
check() {
  local label=$1
  shift
  if "$@"; then printf 'PASS %s\n' "$label"; else printf 'FAIL %s\n' "$label"; failures=$((failures+1)); fi
}
check ssh_config bash -c "sshd -T | grep -qx 'port 20022' && sshd -T | grep -qx 'permitrootlogin no'"
check ssh_listen bash -c "ss -ltn | grep -q ':20022 '"
check firewall bash -c "ufw status | grep -q '^Status: active' && ufw status | grep -q '20022/tcp' && ufw status | grep -q '15034/tcp'"
for user in agent-admin agent-dev agent-test; do check "account:$user" id "$user"; done
check owner_mode bash -c "test \"\$(stat -c '%U:%G:%a' '$monitor')\" = 'agent-dev:agent-core:750'"
check test_upload sudo -u agent-test test -w "$app_home/upload_files"
check test_denied_keys bash -c "! sudo -u agent-test test -r '$app_home/api_keys/secret.key'"
check test_denied_logs bash -c '! sudo -u agent-test test -r /var/log/agent-app/monitor.log'
check boot bash -c "grep -q 'Agent READY' /var/log/agent-app/app-boot.log && [ \"\$(grep -c '\[OK\]' /var/log/agent-app/app-boot.log)\" -ge 5 ]"
check monitor sudo -u agent-admin env AGENT_HOME="$app_home" "$monitor"
stub_dir=$(mktemp -d /tmp/agent-monitor-test.XXXXXX)
chmod 755 "$stub_dir"
printf '#!/bin/sh\nexit 1\n' > "$stub_dir/pgrep"
chmod 755 "$stub_dir/pgrep"
check missing_process bash -c "! sudo -u agent-admin env PATH='$stub_dir:/usr/bin:/bin' AGENT_HOME='$app_home' '$monitor'"
rm "$stub_dir/pgrep"
printf '#!/bin/sh\nexit 0\n' > "$stub_dir/ss"
chmod 755 "$stub_dir/ss"
check missing_port bash -c "! sudo -u agent-admin env PATH='$stub_dir:/usr/bin:/bin' AGENT_HOME='$app_home' '$monitor'"
rm -rf "$stub_dir"
check cron_entry bash -c "crontab -u agent-admin -l | grep -q '^\* \* \* \* \* .*monitor.sh'"
printf 'failures=%s\n' "$failures"
(( failures == 0 ))
