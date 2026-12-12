#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")"
bash -n monitor.sh setup.sh configure_security.sh verify.sh verify-warnings.sh
for file in evidence/security-verify.log evidence/system-state.log evidence/rotation-test.log evidence/rotation-limit.log evidence/ssh-login-test.log evidence/warning-test.log; do test -s "$file"; done
printf '%s\n' '미완료: 키 경로 명세 불일치 및 학습자 설명 평가를 확인하세요.' >&2
exit 1
