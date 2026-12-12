#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")"
bash -n monitor.sh setup.sh configure_security.sh verify.sh
for file in evidence/security-verify.log evidence/system-state.log evidence/rotation-test.log evidence/rotation-limit.log; do test -s "$file"; done
printf '%s\n' '미완료: 키 경로 명세 불일치, 실제 root 원격 거부 시험 및 학습자 설명 평가를 확인하세요.' >&2
exit 1
