#!/usr/bin/env bash
set -euo pipefail
[[ $(id -u) -eq 0 ]] || exit 1
printf 'Port 20022\nPermitRootLogin no\n' > /etc/ssh/sshd_config.d/00-agent-mission.conf
sshd -t
systemctl restart ssh
ufw --force reset
ufw default deny incoming
ufw default allow outgoing
ufw allow 20022/tcp
ufw allow 15034/tcp
ufw --force enable
