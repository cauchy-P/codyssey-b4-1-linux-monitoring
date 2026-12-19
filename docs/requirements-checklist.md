# B4-1 명세 필수 요구 대조

기준: [미션 명세](../../%EB%AF%B8%EC%85%98%20%EB%AA%85%EC%84%B8.md)의 각 절. `통과`는 연결된 실행 증거 범위에서 확인한 뜻이며, `실패`는 명시된 요구와 실제 결과가 다름, `미확인`은 증거가 부족함을 뜻한다. 보너스 §5는 제외한다. 이 표는 평가 기준 체크리스트를 대체하지 않는다.

| 명세 위치 | 개별 필수 요구 | 검증 방법과 실제 증거 | 상태 |
|---|---|---|---|
| §2.1 | 설정·명령 기록을 담은 수행 내역서 | [수행 내역](work-report.md)과 [설정 스크립트](../setup.sh), [보안 설정](../configure_security.sh) 대조 | 통과 |
| §2.1 | SSH 포트·root 차단 확인 내역 | [설정·접속 시험](../logs/ssh-login-test.log), [상태](../logs/system-state.log) | 통과 |
| §2.1 | 방화벽 활성·두 포트 허용 확인 내역 | [상태](../logs/system-state.log) | 통과 |
| §2.1 | 계정·그룹 생성 확인 내역 | [검증 로그](../logs/security-verify.log) `id` | 통과 |
| §2.1 | 디렉토리 구조·권한 확인 내역 | [상태](../logs/system-state.log), [검증](../logs/security-verify.log); ACL 별도 사용 없음 | 통과 |
| §2.1 | 5단계 부팅과 READY 확인 내역 | [상태](../logs/system-state.log), 단 아래 키 경로 예외 참조 | 통과 |
| §2.1 | 모니터 프로세스·포트·자원·경고 결과 | [검증](../logs/security-verify.log), [경고 시험](../logs/warning-test.log); 경고 수치는 통제된 입력 | 통과 |
| §2.1 | 지정 로그 누적 확인 내역 | [상태](../logs/system-state.log) | 통과 |
| §2.1 | 매분 cron 등록과 자동 증가 내역 | [상태](../logs/system-state.log)에서 연속 분 출력과 crontab 확인 | 통과 |
| §2.2 | Bash 관제 스크립트 소스 | [monitor.sh](../monitor.sh) | 통과 |
| §4.1 SSH | 포트 20022 | [sshd 설정·리슨](../logs/security-verify.log) | 통과 |
| §4.1 SSH | root 원격 로그인 차단 | [동일 키 루프백 로그인 시험](../logs/ssh-login-test.log) | 통과 |
| §4.1 방화벽 | UFW 또는 firewalld 활성 | [UFW 상태](../logs/system-state.log) | 통과 |
| §4.1 방화벽 | 인바운드 TCP 20022·15034만 허용 | [기본 차단과 규칙](../logs/system-state.log) | 통과 |
| §4.2 계정 | agent-admin 생성 | [id 결과](../logs/security-verify.log) | 통과 |
| §4.2 계정 | agent-dev 생성 | [id 결과](../logs/security-verify.log) | 통과 |
| §4.2 계정 | agent-test 생성 | [id 결과](../logs/security-verify.log) | 통과 |
| §4.2 그룹 | agent-common에 세 계정 포함 | [id 결과](../logs/security-verify.log) | 통과 |
| §4.2 그룹 | agent-core에 admin·dev 포함 | [id 결과](../logs/security-verify.log) | 통과 |
| §4.2 디렉토리 | AGENT_HOME 생성 | [권한 상태](../logs/system-state.log) | 통과 |
| §4.2 디렉토리 | upload_files 생성 | [권한 상태](../logs/system-state.log) | 통과 |
| §4.2 디렉토리 | api_keys 생성 | [권한 상태](../logs/system-state.log) | 통과 |
| §4.2 디렉토리 | /var/log/agent-app 생성 | [권한 상태](../logs/system-state.log) | 통과 |
| §4.2 권한 | upload_files는 common 그룹 R/W | [모드와 테스트](../logs/system-state.log), [접근 시험](../logs/security-verify.log) | 통과 |
| §4.2 권한 | api_keys는 core만 R/W | [모드](../logs/system-state.log), [test 계정 읽기 거부](../logs/security-verify.log) | 통과 |
| §4.2 권한 | 로그 디렉토리는 core만 R/W | [모드](../logs/system-state.log), [test 계정 읽기 거부](../logs/security-verify.log) | 통과 |
| §4.3 환경 | AGENT_HOME 지정 | [실행 설정](../setup.sh), [부팅](../logs/system-state.log) | 통과 |
| §4.3 환경 | AGENT_PORT=15034 | [실행 설정](../setup.sh), [부팅](../logs/system-state.log) | 통과 |
| §4.3 환경 | AGENT_UPLOAD_DIR 지정 | [실행 설정](../setup.sh), [부팅](../logs/system-state.log) | 통과 |
| §4.3 환경 | AGENT_KEY_PATH를 t_secret.key 파일로 지정 | [경로별 2회 시험](../logs/key-path-probe.log)에서 파일 경로는 부팅 2단계에서 거부됐다. 제공 앱이 디렉터리를 요구하고 3단계에서 secret.key를 검사하므로 [실행 중인 앱](../logs/vm-verification.log)도 api_keys 디렉터리를 유지한다. | 실패 |
| §4.3 키 | t_secret.key 생성 및 지정 내용 | [VM 파일 대조](../logs/vm-verification.log)에서 끝 개행을 포함한 명세 한 줄과 SHA-256 일치, secret.key와도 동일 | 통과 |
| §4.3 실행 | 일반 계정으로 앱 실행 | [부팅 출력](../logs/system-state.log)의 agent-admin | 통과 |
| §4.3 실행 | 5단계 OK 및 Agent READY | [부팅 출력](../logs/system-state.log): 디렉토리 경로를 사용한 실행 | 통과 |
| §4.3 실행 | 0.0.0.0:15034 리슨 | [VM ss 및 실행 파일](../logs/vm-verification.log)에서 제공 앱이 0.0.0.0:15034에 LISTEN | 통과 |
| §4.4 위치 | AGENT_HOME/bin/monitor.sh | [설치 코드](../setup.sh), [검증](../logs/security-verify.log) | 통과 |
| §4.4 권한 | 소유자 agent-dev | [owner_mode 검증](../logs/security-verify.log) | 통과 |
| §4.4 권한 | 그룹 agent-core | [owner_mode 검증](../logs/security-verify.log) | 통과 |
| §4.4 권한 | 모드 750 | [owner_mode 검증](../logs/security-verify.log) | 통과 |
| §4.4 권한 | cron은 core 소속 agent-admin으로 실행 | [id·cron](../logs/security-verify.log), [crontab](../logs/system-state.log) | 통과 |
| §4.4 헬스 | 앱 프로세스 없으면 exit 1 | [통제 실패 시험](../logs/security-verify.log) | 통과 |
| §4.4 헬스 | 15034 리슨 없으면 exit 1 | [통제 실패 시험](../logs/security-verify.log) | 통과 |
| §4.4 경고 | 방화벽 활성 여부 확인 | [모니터](../monitor.sh), [경고 시험](../logs/warning-test.log) | 통과 |
| §4.4 경고 | 비활성 시 경고하고 종료하지 않음 | [VM 격리 네트워크 시험](../logs/vm-verification.log)에서 실제 UFW inactive, 방화벽 경고 후 로그 추가 및 exit 0. 포트 검사용 임시 리스너 사용, VM 기본 방화벽 유지 | 통과 |
| §4.4 자원 | CPU % 수집 | [실제 출력](../logs/security-verify.log) | 통과 |
| §4.4 자원 | 메모리 % 수집 | [실제 출력](../logs/security-verify.log) | 통과 |
| §4.4 자원 | 루트 디스크 사용률 수집 | [실제 출력](../logs/security-verify.log) | 통과 |
| §4.4 임계 | CPU >20% 경고만 | [통제 입력 시험](../logs/warning-test.log), exit 0 | 통과 |
| §4.4 임계 | 메모리 >10% 경고만 | [통제 입력 시험](../logs/warning-test.log), exit 0 | 통과 |
| §4.4 임계 | 디스크 >80% 경고만 | [통제 입력 시험](../logs/warning-test.log), exit 0 | 통과 |
| §4.4 로그 | 지정 경로에 기록 | [로그 출력](../logs/system-state.log), [코드](../monitor.sh) | 통과 |
| §4.4 로그 | 날짜·PID·CPU·MEM·DISK_USED 형식 | [실제 로그](../logs/system-state.log) | 통과 |
| §4.4 회전 | 최대 10MB·10개 파일 유지 | [인위적 크기 시험](../logs/rotation-limit.log) | 통과 |
| §4.5 cron | agent-admin crontab 매분 실행 | [등록](../logs/system-state.log) | 통과 |
| §4.5 cron | 1~2분 내 자동 로그 증가 | [연속 분 로그](../logs/system-state.log) | 통과 |
| §6 환경 | Ubuntu 22.04 또는 동등 Linux | [VM OS 출력](../logs/vm-verification.log) Ubuntu 22.04.5 LTS, Linux aarch64 | 통과 |
| §7 도구 | 자동화 스크립트 Bash 사용 | [monitor.sh](../monitor.sh)와 `bash -n` 완료점검 | 통과 |
| §7 도구 | 필요한 경우에만 sudo | [agent-admin 비교 시험](../logs/vm-verification.log)에서 UFW 직접 조회는 root 필요로 exit 1, sudo -n 조회는 exit 0. [모니터](../monitor.sh)는 해당 조회에만 sudo 사용, [설정](../setup.sh)의 sudo -u는 앱 실행 계정을 낮추는 용도 | 통과 |
| §7 앱 | 제공 앱을 실행 대상으로 사용 | [제공 앱 부팅](../logs/system-state.log) | 통과 |

§3 학습 목표의 설명 가능 여부는 [동료 평가 자료](peer-review-study-guide.md)로 준비했으며 학습자가 실제 설명하기 전까지 미확인이다. 기술 요구 중 §4.3 키 경로는 명세와 제공 앱의 요구가 달라 실패로 유지한다.
