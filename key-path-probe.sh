#!/usr/bin/env bash
# Run inside the isolated VM with the app already holding its required port.
set -u
home_dir=/home/agent-admin/agent-app
for key_path in "$home_dir/api_keys/t_secret.key" "$home_dir/api_keys"; do
  for attempt in 1 2; do
    printf '\n--- key path: %s attempt %s ---\n' "$key_path" "$attempt"
    timeout 8s sudo -u agent-admin env AGENT_HOME="$home_dir" AGENT_PORT=15034 \
      AGENT_UPLOAD_DIR="$home_dir/upload_files" AGENT_KEY_PATH="$key_path" \
      AGENT_LOG_DIR=/var/log/agent-app "$home_dir/agent-app-linux-arm64" 2>&1 || true
  done
done
