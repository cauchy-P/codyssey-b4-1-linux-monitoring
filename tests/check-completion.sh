#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")/.."
for script in monitor.sh setup.sh configure_security.sh tests/verify.sh tests/verify-warnings.sh tests/key-path-probe.sh; do
  bash -n "$script"
done
for file in evidence/security-verify.log evidence/system-state.log evidence/rotation-test.log evidence/rotation-limit.log evidence/ssh-login-test.log evidence/warning-test.log evidence/key-path-probe.log; do test -s "$file"; done
if ! python3 tests/check_key_path.py; then
  printf '%s\n' '미충족: 명세의 키 파일 경로로 앱이 부팅되지 않습니다.' >&2
fi
printf '%s\n' '미완료: 키 경로 명세 불일치 및 학습자 설명 평가를 확인하세요.' >&2
exit 1
