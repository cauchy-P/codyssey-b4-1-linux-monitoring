#!/usr/bin/env bash
set -euo pipefail
[[ $(id -u) -eq 0 ]] || { echo 'Run as root in the isolated VM' >&2; exit 1; }
groupadd -f agent-common
groupadd -f agent-core
for user in agent-admin agent-dev agent-test; do
  id "$user" >/dev/null 2>&1 || useradd -m -s /bin/bash "$user"
  usermod -a -G agent-common "$user"
done
usermod -a -G agent-core agent-admin
usermod -a -G agent-core agent-dev
app_home=/home/agent-admin/agent-app
chmod 755 /home/agent-admin
install -d -o agent-admin -g agent-common -m 2750 "$app_home"
install -d -o agent-admin -g agent-common -m 2770 "$app_home/upload_files"
install -d -o agent-admin -g agent-core -m 2770 "$app_home/api_keys" /var/log/agent-app
install -d -o agent-dev -g agent-core -m 2750 "$app_home/bin"
printf '%s\n' agent_api_key_test > "$app_home/api_keys/t_secret.key"
chown agent-admin:agent-core "$app_home/api_keys/t_secret.key"
chmod 660 "$app_home/api_keys/t_secret.key"
cp "$app_home/api_keys/t_secret.key" "$app_home/api_keys/secret.key"
chown agent-admin:agent-core "$app_home/api_keys/secret.key"
chmod 660 "$app_home/api_keys/secret.key"
install -o agent-admin -g agent-core -m 750 /tmp/agent-app-linux-arm64 "$app_home/agent-app-linux-arm64"
install -o agent-dev -g agent-core -m 750 /tmp/monitor.sh "$app_home/bin/monitor.sh"
printf '%s\n' 'agent-admin ALL=(root) NOPASSWD: /usr/sbin/ufw status' > /etc/sudoers.d/agent-monitor-ufw
chmod 440 /etc/sudoers.d/agent-monitor-ufw
visudo -cf /etc/sudoers.d/agent-monitor-ufw
printf '%s\n' '* * * * * AGENT_HOME=/home/agent-admin/agent-app /home/agent-admin/agent-app/bin/monitor.sh >> /var/log/agent-app/cron-output.log 2>&1' | crontab -u agent-admin -
systemctl enable --now cron
sudo -u agent-admin env AGENT_HOME="$app_home" AGENT_PORT=15034 AGENT_UPLOAD_DIR="$app_home/upload_files" AGENT_KEY_PATH="$app_home/api_keys" AGENT_LOG_DIR=/var/log/agent-app nohup "$app_home/agent-app-linux-arm64" > /var/log/agent-app/app-boot.log 2>&1 < /dev/null &
