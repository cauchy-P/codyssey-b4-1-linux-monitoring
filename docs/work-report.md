# B4-1 수행 내역과 검증 상태

Ubuntu 가상 머신에서 분리된 계정·그룹, UFW, SSH, 제공 ARM64 앱, 모니터와 cron을 사용했다. 실제 출력은 `logs/`에 보관했다. 설정 및 검증 절차는 `setup.sh`, `configure_security.sh`, `tests/verify.sh`에 있다.

- `logs/security-verify.log`: SSH 설정과 리슨, 방화벽 허용 규칙, 계정, 권한, 앱 부팅, 모니터 정상·프로세스 없음·포트 없음 경로, cron 등록 확인. 별도 `logs/ssh-login-test.log`는 가상 머신 내부 루프백 SSH에서 같은 임시 공개키로 agent-admin 접속 성공과 root 접속 거부를 확인한 결과다. 시험 후 임시 인증 설정은 복원했다.
- `logs/system-state.log`: 5단계 부팅과 실제 출력 `Agent READY`, cron 등록과 서로 다른 분의 모니터 로그, 디렉터리 권한, UFW·SSH 설정. 평가 기준의 `Agent REDDY`는 명세의 `Agent READY`와 다른 표기다.
- `logs/rotation-test.log`, `logs/rotation-limit.log`: 시험을 위해 로그 크기를 인위적으로 늘린 뒤 10MB 임계값과 현재 로그 포함 10개 파일 유지를 관찰했다. 일반 운용 중 자연 증가한 결과는 아니다.
- `logs/warning-test.log`: 통제된 가짜 명령 출력으로 방화벽 확인 실패와 자원 임계값을 주입해 경고 4개가 출력되고 종료 코드 0임을 확인했다. 이 수치는 실제 부하 측정이 아니다. 시험 스크립트는 `tests/verify-warnings.sh`다.
- 명세의 `AGENT_KEY_PATH`는 파일 경로를 요구하나 제공 바이너리는 키 디렉터리를 요구해 디렉터리를 지정했을 때 부팅됐다. `t_secret.key`도 생성했지만 명세의 정확한 환경변수 값과 실제 실행을 동시에 충족하지 못해 해당 요구는 미충족으로 남긴다. `tests/key-path-probe.sh`로 각 경로를 두 번씩 확인한 실제 결과는 `logs/key-path-probe.log`이며, `python3 tests/check_key_path.py`는 명세 경로 실패를 탐지해 1로 종료한다. 기존 앱이 포트를 점유하므로 디렉터리 실험에서 뒤따르는 포트 실패는 이 경로 비교의 결과가 아니다.
- 각 체크리스트의 설명·응용은 학습자가 실제로 설명하는지 확인하기 전까지 미확인이다. 로그·스크립트 존재만으로 모든 필수 요건이 검증된 것은 아니다.

## 2026-12-19 Ubuntu VM 추가 검증

[실행 기록](../logs/vm-verification.log)과 [검증 스크립트](../tests/verify-vm.sh)를 보관했다. 배포된 모니터와 작업 폴더의 SHA-256이 일치했다. 격리 네트워크에서는 호스트 이름 조회 경고가 있었지만 UFW가 종료 코드 0으로 inactive를 반환했다. 앱 프로세스는 기존 VM에서 확인하고 격리된 포트에는 임시 TCP 리스너를 열었다. 실제 앱의 바인딩은 기본 네트워크에서 별도로 확인했다.

독립작업 폴더에서 b41 실행 중 재검증하는 명령은 다음과 같다. 키 값은 출력하지 않는다.

```bash
export LIMA_HOME="$PWD/.lima"
monitor_hash=$(shasum -a 256 monitor.sh | cut -d' ' -f1)
key_hash=$(grep '내용: .* (1줄)' '../미션 명세.md' | awk '{print $3}' | tr -d '\134' | shasum -a 256 | cut -d' ' -f1)
limactl shell --workdir / b41 -- sudo -n bash -s -- "$monitor_hash" "$key_hash" < tests/verify-vm.sh
```
