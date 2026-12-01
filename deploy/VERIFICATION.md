# 실제 배포 검증 결과 — 2026-12-01 KST

URL: **https://32.236.90.31/**. 사용자 승인 후 EC2를 중지했고 실제 `stopped` 상태를 확인했다. 다시 시작하면 같은 URL을 사용한다.
시험은 로컬 PC에서 공인 URL로 수행했다. 브라우저 자동 조작 대신 실제 HTTPS 요청과 폼 제출로 검증했다.
서버 내부 점검과 외부 검증을 구분해 기록했다.

| 검증 | 결과와 근거 |
| --- | --- |
| 빌드 | Java 21에서 Maven verify 성공, 단위/컴포넌트 137개 + Tomcat 화면 통합 10개 통과 |
| WAR 무결성 | 로컬과 서버 SHA-256 `57ee96215feaeee5760449d0c6edb62b696b9388a039b0c214583d68cc644fc0` 일치 |
| 외부 HTTPS | OS 재부팅 후에도 TLS 1.3으로 CA 신뢰·IP SAN 일치 검증 통과. 인증서 검증 우회 없음 |
| 로그인·회원가입 보호 | 공통 접속 암호 없으면 HTTPS 401. HTTP는 308 전환만 제공하고 폼 미노출 |
| 세션 | Secure / HttpOnly / SameSite=Lax 확인 |
| 포트 | Tomcat은 127.0.0.1:8080 전용. 외부 TCP 8080 접속 차단 확인 |
| 회원 | 별도 시연 계정 `demo_final` 가입 및 로그인 성공 |
| 상품 | fish 검색 결과와 Bulldog 동물 상세정보·학명 표시 확인 |
| 주문 | 가짜 카드 번호만 사용해 `EST-1` 시연 주문 `1000` 생성 성공. 실제 결제 API 없음 |
| 한글 리뷰 | `FI-SW-01`에 한글 리뷰 등록·수정·새로고침 후 원문 일치 |
| 실제 Claude | 배포 앱에서 실제 API 호출, 질문/답변 4회를 거쳐 후보 상품과 추천 이유 최종 표시 |
| DB 서비스 재시작 | 정상 종료 및 정지 상태 백업 후 재시작. 재로그인, 주문·한글 리뷰 유지 |
| OS 재부팅 | boot ID 변경 확인. jpetstore/nginx 자동 실행 및 HTTPS·DB 데이터 재검증 통과 |
| 인증서 갱신 | Let's Encrypt staging 발급 및 renew dry run 성공. 갱신 후 nginx hook 성공 |
| 인증서 복구 | 검사 유효기간 기준을 크게 설정해 부족 상황 모의. HTTP 503과 회원가입 폼 차단 확인 후 갱신 서비스로 HTTPS 복원 |
| 비밀 관리 | `/etc/jpetstore.env` root:root 0600, nginx 암호 해시 root:nginx 0640. 키 값 출력 없음 |
| 비용 제약 | t3.small 1대, 암호화 gp3 20GB, 기본 IOPS/처리량, CPU Standard, EIP 1개 확인 |
| 기존 자원 | 기존 umc 인스턴스는 running, IP `32.237.100.239`와 기존 두 보안 그룹 유지. 기존 자원 변경 API 미실행 |
| AWS 플랜 | 배포 후에도 Free / ACTIVE 확인. API 잔여 크레딧 USD 115.239734, 비용 반영 지연 가능 |

외부 시험별 UTC 시각과 세부 결과: [verification.json](verification.json).
관리, 재시작, 만료 인증서 복구, 비용, 완전 삭제: [OPERATIONS.md](OPERATIONS.md).

DB 백업 원본: `/var/lib/jpetstore/backups/verification-20261130T184624Z/data.tar.gz`.
백업 SHA-256: `fd72ff126de77c804ea7fba3631547523d3315d4caef4e5770805d8f15739f64`.

## 확인 범위와 제한

- EC2는 사용자 승인 후 정상 중지했다. Stop→Start의 Start는 시연 당일에 진행할 예정이다.
  OS 재부팅과 서비스 재시작, 부팅 후 HTTPS 복원 및 DB 보존은 실제 검증했다.
- 실제 인증서를 만료시키거나 시스템 시계를 바꾸지는 않았다. 만료 판정과 같은 분기를 모의하고,
  별도로 실제 ACME 갱신 dry run을 실행했다.
- Claude 추천 상담은 세션 기반이므로 서비스 재시작 후 진행 중 상담 세션은 새로 시작해야 한다.
- 기존 앱 비밀번호 평문 저장 방식은 유지했다. 전용 임시 비밀번호와 외부 접속 암호를 사용하며 실제 개인정보 입력을 금한다.
- 기존에 깨진 리뷰 데이터 복구는 하지 않았다. 이번 한글 신규 입력의 저장·수정·재조회 및 재시작 보존을 검증했다.
- 부하 시험이나 전체 보안 감사는 수행하지 않았다. 시연 기능과 배포·복구 경로를 검증한 결과다.
- Git push, PR, 기존 리소스 변경, 유료 플랜 전환은 수행하지 않았다.

중지 전 HSQLDB `modified=no`, 잠금 파일 없음, DB 스크립트 저장, gzip 백업 검증 및 sync 완료.
중지 직전 백업: `/var/lib/jpetstore/backups/pre-stop-20261130T190117Z/data.tar.gz`.
JPetStore EC2 `stopped`, EIP `32.236.90.31` 및 EBS 연결 유지 확인.
기존 umc EC2는 `running`과 기존 IP/보안 그룹 유지 확인. Terminate 및 리소스 생성/삭제 미실행.
