#!/usr/bin/env bash
set -euo pipefail
stub_dir=$(mktemp -d)
trap 'rm -rf "$stub_dir"' EXIT
chmod 755 "$stub_dir"
printf '#!/bin/sh\nexit 1\n' > "$stub_dir/sudo"
printf '#!/bin/sh\nprintf "21.0 11.0\\n"\n' > "$stub_dir/ps"
cat > "$stub_dir/df" <<'STUB'
#!/bin/sh
printf '%s\n' 'Filesystem Blocks Used Available Capacity Mounted' '/dev/test 100 81 19 81% /'
STUB
chmod 755 "$stub_dir"/*
printf '%s\n' 'Controlled test: firewall status unavailable; CPU 21%, memory 11%, disk 81%.'
sudo -u agent-admin env PATH="$stub_dir:/usr/bin:/bin" AGENT_HOME=/home/agent-admin/agent-app /home/agent-admin/agent-app/bin/monitor.sh
printf '%s\n' 'monitor_exit: 0'
