# JPetStore6 EC2 시연 배포

## 현재 상태 (2026-12-01)

- 브랜치: `chore/deploy-setup`. 사용자 승인 후 EC2와 Elastic IP를 생성해 배포했다.
  Git push / PR은 수행하지 않았다. 실제 URL: **https://32.236.90.31/**.
  [실제 리소스 ID](resources.json), [외부 검증 결과](verification.json), [서버 관리 절차](OPERATIONS.md).
- AWS MCP 인증 계정: `336425345446`, 역할 `AccountFullAccessRole`.
- 로컬 AWS CLI 2.42.7에서 `sts get-caller-identity --profile jpetstore-demo` 실행 성공.
  MCP와 **Account `336425345446`, UserId, 역할 ARN이 모두 동일**함을 확인했다.
  CLI는 `C:\Program Files\Amazon\AWSCLIV2\aws.exe`에 설치되어 있다.
- Free 플랜 ACTIVE, 잔여 크레딧 USD 115.239734,
  플랜 만료 `2027-05-26T08:15:48.855Z` (조회 시점 값).
- Sydney `t3.small` 한 대와 암호화 gp3 20GB, Elastic IP 한 개 생성 및 배포 완료.
- 현재 리전에서 기존 `umc-movie-server` 발견. 해당 리소스는 변경하지 않는다.
- Java 21에서 `mvnw.cmd -B verify` 성공: 단위/컴포넌트 테스트 137개,
  Tomcat 9.0.120 화면 통합 테스트 10개, 실패/오류/건너뜀 없음.
  외부 HTTPS에서 실제 Claude 추천, 회원·상품·주문·한글 리뷰 HTTP 왕복,
  서비스 재시작 및 OS 재부팅 후 DB 영속성을 검증했다.
- 빌드 산출물: `target/jpetstore.war`, SHA-256
  `57EE96215FEAEEE5760449D0C6EDB62B696B9388A039B0C214583D68CC644FC0`.
  WAR 내 `.env`, `credentials`, PEM/KEY 파일명 미검출. 배포 shell 문법 검사 통과.

## 승인 대상 구성과 예상 비용

`ap-southeast-2`, Amazon Linux 2023 x86_64, `t3.small` 한 대,
암호화 gp3 20GB (기본 3,000 IOPS / 125 MB/s), 공인 IPv4 하나.
CPU 크레딧은 `standard`, 상세 모니터링 비활성화, IMDSv2 필수.
고정 URL을 위해 Elastic IP 한 개를 사용한다. RDS, NAT Gateway, Load Balancer,
유료 플랜 전환은 포함하지 않는다.

AWS Price List API 조회 단가, USD, 세전 / 크레딧 차감 전:

| 항목 | 시간당 | 24시간 | 730시간 월 |
| --- | ---: | ---: | ---: |
| t3.small Linux | 0.0264 | 0.6336 | 19.272 |
| Elastic IP 공인 IPv4 | 0.005 | 0.12 | 3.65 |
| gp3 20GB | 약 0.00263 | 약 0.06312 | 1.92 |
| 합계 | 약 0.03403 | 약 0.81672 | 24.842 |

EBS의 시간 환산은 730시간 기준 추정이다. 실제 월 길이와 사용 시간에 따라 달라진다.
트래픽 초과, 세금, Anthropic API 사용료는 별도이며 Claude 요금은 AWS 크레딧 대상이 아니다.
크레딧은 다른 기존 리소스도 함께 소진하므로 위 잔액으로 사용 기간을 보장하지 않는다.
Elastic IP는 EC2 중지 중에도 시간당 USD 0.005가 발생한다.
EC2 중지 시 gp3와 Elastic IP 합계는 하루 약 USD 0.1831, 월 약 USD 5.57이다.

새 보안 그룹과 SSH 키를 사용한다. SSH 22는 관리자 공인 IPv4 `/32`만 허용하고
Tomcat 8080 / DB 포트는 외부에 열지 않는다. 기존 VPC와 인터넷 경로를 읽기 전용으로
확인했으며, 배포 시 기존 라우팅/보안 그룹은 수정하지 않고 새 그룹을 붙인다.
초기 TCP 80은 ACME 인증서 검증 경로만 제공하며 나머지 요청은 503이다.
TCP 443은 HTTPS 설정과 내부 검증 완료 후 연다. HTTPS 설정 후 HTTP는 HTTPS로 308 전환한다.
모든 새 리소스는 `Project=Happy Path`, `Application=JPetStore6`, `Purpose=demo`로 태그한다.

## 설치와 비밀 관리

1. 승인 및 계정 확인 후 새 인스턴스를 생성하고 로컬에서 생성한 SSH 공개키만 등록한다.
2. `target/jpetstore.war`와 이 디렉터리를 SSH/SCP로 업로드한다. GitHub push는 필요 없다.
3. 새 Amazon Linux 2023 인스턴스에서만 `sudo bash deploy/bootstrap.sh /absolute/path/jpetstore.war` 실행.
   Java 21, Tomcat 9.0.120, nginx, systemd를 설치한다. 실제 EC2 설치 및 동작을 검증했다.
4. `JPETSTORE_AI_KEY`는 `/etc/jpetstore.env`에만 저장한다 (root 소유, 모드 0600).
   로컬 `.env`에 키가 있다면 값을 출력하지 않고 SSH 암호화 채널로 전송한다.
   키를 채팅, user data, shell 명령 인수, Git, 진단 로그에 넣지 않는다.
5. `sudo systemctl restart jpetstore` 후 AI 기능을 확인한다.
   키 부재 상태에서도 일반 기능은 실행되지만 AI 추천은 구성 오류를 표시한다.
6. `sudo systemctl is-enabled jpetstore nginx`, `sudo systemctl is-active jpetstore nginx` 확인.
7. 별도 무작위 접속 암호(20자 이상)를 root 전용 임시 파일로 암호화 전송하고,
   `sudo bash deploy/configure-https.sh PUBLIC_IPV4 < protected-password-file` 실행.
   스크립트 인수에는 암호를 넣지 않는다. 처리 후 서버의 암호 원문 임시 파일을 제거한다.
   참석자에게는 nginx 사용자명 `demo`와 접속 암호를 별도 전달한다.
   이 암호는 앱 로그인 및 Claude API 키와 다르다.

DB는 `/var/lib/jpetstore/data`에 저장되어 WAR 교체와 재부팅에도 유지된다.
인스턴스 종료(terminate) 및 EBS 삭제 시에는 사라지므로 먼저 정지 상태 백업을 내려받는다.
DB 파일을 열어 둔 채 복사하거나 둘 이상의 JVM에서 같은 DB를 열면 안 된다.

## 공개 전 보안 검토 및 실제 검증

- Tomcat은 loopback 전용, 기본 manager / host-manager / 예제 앱 제거,
  root 아닌 서비스 사용자, systemd 파일 쓰기 제한, OS 패키지 최신화.
- 키를 WAR에 넣지 않음. Tomcat은 기본 access log를 사용하지 않고 nginx access log도 끈다.
- 리뷰는 CSRF 토큰과 `c:out` 출력을 사용한다. AI 요청은 nginx에서 IP당 제한한다.
- 기존 SIGNON 비밀번호는 SQL에서 평문 비교한다. 팀 기능을 보존하기 위해 인증 방식을 바꾸지 않았다.
  앱 시연 계정에는 별도 무작위 임시 비밀번호를 사용하고,
  **실제 비밀번호·개인정보·결제정보를 입력하지 않는다.** 기존 예제 계정을 포함한 모든 앱 경로는
  HTTPS의 별도 공통 접속 암호 뒤에 둔다. 이 방식은 평문 저장 자체를 해결하지는 않는다.
- HTTPS 확정안: nginx TLS 1.2/1.3 + Let's Encrypt 공인 IPv4 인증서.
  유료 도메인, Route 53, ALB 없이 기존 승인 대상 공인 IPv4 하나를 사용한다.
  [공식 Certbot IP 인증서 안내](https://letsencrypt.org/2026/03/11/shorter-certs-certbot)
  에 따라 Certbot 5.4 이상과 shortlived 프로필을 사용한다.
  인증서는 약 6일 유효하므로 하루 두 번 갱신 확인, 갱신 후 nginx reload,
  staging 발급과 renew dry run 검증을 완료했다. 재부팅 후 30~60초 안에 갱신 점검도 실행한다.
  IP 변경 시 해당 IP에 맞춰 재발급해야 한다. 외부 인증서 검증 실패 시 공개 완료로 보고하지 않는다.
- nginx HTTPS 템플릿에서 Secure / HttpOnly / SameSite=Lax 세션 쿠키를 적용하고,
  HTTP 접속에서는 앱 로그인 폼을 제공하지 않는다. nginx 공통 암호는 bcrypt 해시로 저장하며,
  Authorization 헤더를 Tomcat으로 전달하지 않는다. AI 요청은 IP당 분당 6회 제한한다.
- 실제 서버 설치, 신뢰 가능한 IP 인증서 발급, 갱신 dry run을 완료했다.
  인증서 유효기간 부족을 모의해 HTTP 503 차단과 갱신 서비스의 HTTPS 복원을 검증했다.
- 공개 후 검증 통과: 홈/상품 검색, 회원 가입/로그인, 주문, 한글 리뷰 저장/수정/새로고침,
  동물 상세정보, 실제 Claude 최종 추천, 서비스 재시작 및 OS 재부팅 후 데이터 유지, 외부 8080 차단.
- 기존에 깨진 리뷰 데이터 자체를 UTF-8 필터 변경만으로 복구하지는 못한다.

## 재배포와 복구

로컬에서 `.\mvnw.cmd -B verify` 후 WAR를 서버에 SCP로 업로드한다.
서버에서 `sudo bash deploy/redeploy.sh /absolute/path/jpetstore.war` 실행.
서비스를 정지하여 DB와 이전 WAR를 `/var/lib/jpetstore/backups/<UTC시각>`에 백업한 뒤 교체한다.
헬스 체크 실패 시 웹 공개를 닫고 서비스를 정지한다. 이전 WAR를 같은 스크립트로 재배포할 수 있다.
스키마 변경이 있었다면 정지 상태에서 해당 백업의 DB까지 복구해야 한다.
복구 전 현재 DB도 따로 백업한다. 디스크 부족을 막기 위해 백업은 다운로드한 뒤 보존 개수를 관리한다.

## 서버 정지와 비용 정리 (승인 후에만 실행)

아래는 절차이며 **별도 중지/삭제 승인 전에는 실행하지 않는다**. 실제 ID는 `resources.json`에 기록했다.
각 ID의 태그가 이번 배포와 일치하는지 확인한다. 기존 리소스에는 적용하지 않는다.

1. 서버에서 `sudo systemctl stop jpetstore` 후 DB와 필요한 백업을 SCP로 내려받는다.
2. 잠시 중지: 해당 EC2만 Stop. 컴퓨트 요금은 멈추지만 **EBS 비용은 계속 발생**한다.
   Elastic IP를 해제하지 않으면 같은 URL을 유지한다. **중지 중에도 EBS와 EIP 비용은 발생**한다.
3. 완전 종료: 이번 인스턴스 ID 하나만 Terminate.
   생성 당시 루트 EBS `DeleteOnTermination=true`를 확인한다.
4. 종료 완료 후 이번 볼륨 ID가 삭제됐는지 확인하고, 이번 배포의 남은 ENI,
   별도 볼륨, 스냅샷이 없는지 확인한다. 이번 Elastic IP는 **별도로 Release 해야 요금이 끝난다**.
   AMI 원본 스냅샷과 기존 KMS 키는 이번 배포에서 생성한 리소스가 아니므로 삭제하지 않는다.
5. 이번에 만든 보안 그룹과 EC2 공개키 등록을 삭제한다. 로컬 비밀키도 더 이상 필요 없으면 정리한다.
6. 이번 태그의 유료 리소스가 남지 않았는지 확인한다. Billing에는 지연 반영될 수 있다.

생성된 리소스 ID와 삭제 명령은 `OPERATIONS.md`에서 확인한다. 사용자 승인 후 DB를 정상 저장하고 EC2의 stopped 상태를 확인했다. EIP와 EBS는 유지한다.
