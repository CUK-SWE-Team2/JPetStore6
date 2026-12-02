# JPetStore6 시연 서버 관리

현재 상태: 사용자 승인으로 **stopped** 확인. HSQLDB 정상 저장·백업 후 중지했으며 EIP와 EBS는 유지한다.

## 실제 접속 및 리소스

- URL: **https://32.236.90.31/** (Elastic IP를 보유하는 동안 중지·시작 후에도 동일)
- 브라우저의 첫 인증창: 사용자 `demo`, 암호는 로컬 `.deployment-private/access.json`의 `gate_password`.
- 앱 로그인: 사용자 `demo_final`, 암호는 같은 파일의 `app_password`.
- 실제 개인정보, 재사용 비밀번호, 결제정보를 입력하지 않는다. 기존 DB의 앱 비밀번호 한도는 25자다.
- Claude API 키는 접속 정보 파일에 포함하지 않는다. 서버 `/etc/jpetstore.env` (root, 0600)에서만 읽는다.
- 계정 `336425345446`, 리전 `ap-southeast-2`, 프로필 `jpetstore-demo`.

| 종류 | 이번 배포 리소스 |
| --- | --- |
| EC2 | `i-072a009c95bf89dba` (`t3.small`, CPU Standard) |
| EBS | `vol-066a6dfbf5f82996c` (암호화 gp3 20GB, 3000 IOPS / 125 MB/s) |
| Elastic IP | `32.236.90.31`, 할당 `eipalloc-091b8993e6dfaaa9f` |
| 보안 그룹 | `sg-0d1948d95754f6481` |
| 공개키 등록 | `jpetstore-demo-20261201`, `key-0da807b375b315dcc` |
| ENI | `eni-0e9c68e65ad5a7346` (인스턴스 종료 시 자동 삭제) |

이번 리소스에는 `Application=JPetStore6`, `Project=Happy Path`, `Purpose=demo` 태그를 붙였다.
기존 VPC/서브넷/라우팅, `umc-movie-server`, 기존 보안 그룹, AWS 관리 KMS 키는 변경하지 않았다.
기존 인스턴스 `i-0bf4f34a28fbc75c8`는 아래 명령의 대상이 아니다.

## 비용

AWS Price List API에서 조회한 USD 단가, 세전 / 크레딧 차감 전 추정치:

| 상태 | 시간당 | 하루 | 월 730시간 |
| --- | ---: | ---: | ---: |
| EC2 실행, EBS와 EIP 보유 | 약 0.03403 | 약 0.81672 | 24.842 |
| EC2 중지, EBS와 EIP 보유 | 약 0.00763 | 약 0.18312 | 5.57 |

- EC2 USD 0.0264/시간, EIP USD 0.005/시간, gp3 USD 0.096/GB-월.
- EIP는 실행 중 일반 공인 IPv4와 같은 단가지만 **중지 중에도 과금**된다.
  EIP만 하루 USD 0.12 / 월 USD 3.65이며, EBS를 합치면 중지 중 월 USD 5.57이다.
- 고정 URL을 유지하려면 중지 중 EIP를 Release 하지 않는다.
- 트래픽 초과, 세금, Claude API 사용료는 별도다. 실제 청구 금액은 Billing 반영 후 확인한다.
- Free 플랜 상태와 크레딧은 배포 전 확인했다. 유료 플랜 전환은 하지 않았다.
  기존 다른 리소스도 같은 크레딧을 소모할 수 있다.
- RDS, NAT Gateway, Load Balancer, Route 53, 고객 관리 KMS 키, 유료 백업 서비스는 생성하지 않았다.
- [AWS 공인 IPv4 요금](https://aws.amazon.com/vpc/pricing/)

## SSH 및 앱 관리

프로젝트 루트의 PowerShell에서 실행한다. 비밀키는 `.deployment-private/id_ed25519`이며 Git에서 제외한다.
SSH는 현재 관리자 공인 IP `182.219.8.54/32`에서만 허용했다.
다른 네트워크로 바뀌면 **이번 보안 그룹의 SSH 규칙만** 새 관리자 IP `/32`로 갱신해야 한다.

```powershell
ssh -i .deployment-private/id_ed25519 -o IdentitiesOnly=yes -o StrictHostKeyChecking=yes -o UserKnownHostsFile=.deployment-private/known_hosts ec2-user@32.236.90.31
```

서버 내부 명령:

```sh
sudo systemctl status jpetstore nginx --no-pager
sudo systemctl restart jpetstore
sudo systemctl list-timers jpetstore-certbot.timer --no-pager
sudo systemctl status jpetstore-certbot.service --no-pager
sudo openssl x509 -in /etc/letsencrypt/live/jpetstore-demo/fullchain.pem -noout -dates
```

진단 시 `/etc/jpetstore.env`, 프로세스 환경 전체, `.env`, 비밀키를 출력하지 않는다.
nginx access log는 비활성화되어 있고 공통 인증 암호의 Authorization 헤더는 Tomcat으로 전달하지 않는다.
앱은 비루트 사용자로 실행하며 DB와 로그·임시 경로만 쓸 수 있다.

## 시연 전 EC2 다시 시작

**시연 10분 이상 전에 시작하고 아래 준비 상태를 확인한다.** 중지/시작은 이번 EC2 하나에만 적용한다.
아래 명령은 사용자가 직접 실행할 때의 예이며, 에이전트에게 요청할 경우 연결된 AWS 도구로 처리한다.

```powershell
$jpetstoreAwsCli = 'C:\Program Files\Amazon\AWSCLIV2\aws.exe'
& $jpetstoreAwsCli ec2 start-instances --profile jpetstore-demo --region ap-southeast-2 --instance-ids i-072a009c95bf89dba
& $jpetstoreAwsCli ec2 wait instance-status-ok --profile jpetstore-demo --region ap-southeast-2 --instance-ids i-072a009c95bf89dba
```

Java/Tomcat, nginx, 인증서 타이머는 부팅 시 자동 실행한다.
DB와 인증서는 EBS에 남고 EIP는 같은 인스턴스 연결을 유지한다.
DB 재시작과 OS 재부팅은 실제 검증했다. 승인 후 EC2 Stop을 확인했고 Start는 시연 당일에 진행할 예정이다.

학교 노트북에서는 AWS 콘솔 로그인 → 리전 **Sydney (ap-southeast-2)** → EC2 → 인스턴스에서
`i-072a009c95bf89dba` (`jpetstore-demo-20261201`)만 선택 → **인스턴스 상태 → 인스턴스 시작**.
`running` 및 상태 검사 통과 후 https://32.236.90.31/ 로 접속한다.
CLI의 `jpetstore-demo` 프로필은 콘솔에서 선택하지 않고 동일한 AWS 계정 `336425345446`으로 로그인한다.

### 인증서 만료 및 장기 중지 후 복구

인증서는 짧은 유효기간의 IP 인증서다. 현재 최초 인증서 만료는 `2026-12-07 09:39:02 UTC`
(`2026-12-07 18:39:02 KST`)이며, 이후 자동 갱신 시 달라진다.

1. nginx 시작 전 인증서의 잔여 유효기간을 확인한다. 24시간 미만이면 HTTPS 앱 대신
   HTTP의 ACME 경로만 제공하고 회원가입·로그인은 503으로 차단한다.
2. 부팅 후 약 30~60초 내 및 매일 두 번 Certbot 갱신 확인을 실행한다.
   중지 중에는 갱신할 수 없지만, EIP와 TCP 80을 유지하면 다시 시작한 서버에서 같은 IP를 재검증할 수 있다.
3. 갱신 성공 후 nginx 설정을 HTTPS로 복구하고 reload한다. 갱신 실패 시 앱은 차단 상태를 유지한다.
4. 바로 복구하려면 SSH 접속 후 다음을 실행한다:

```sh
sudo systemctl start jpetstore-certbot.service
sudo systemctl status jpetstore-certbot.service --no-pager
sudo openssl x509 -checkend 86400 -noout -in /etc/letsencrypt/live/jpetstore-demo/fullchain.pem
```

TCP 80은 ACME 갱신에 필요하므로 중지 중에도 이번 보안 그룹에서 유지한다.
문제가 있으면 시스템 시간, 인터넷 연결, TCP 80 인바운드, 인증서 발급 제한 및 Certbot 로그를 확인한다.
정상 인증서 확인을 생략하거나 브라우저의 인증서 경고를 무시해서 사용하지 않는다.
자동 갱신 dry run 및 인증서 유효기간 부족을 모의한 차단/복원 시험을 통과했다.

## 재배포와 데이터 백업

로컬 `.\mvnw.cmd -B verify`로 빌드한 WAR를 SCP로 서버에 전송한 뒤:

```sh
sudo bash /home/ec2-user/jpetstore-deploy/deploy/redeploy.sh /absolute/path/new-jpetstore.war
```

DB 경로는 `/var/lib/jpetstore/data`이며 WAR 밖에 있다.
재배포 스크립트는 앱을 정지해 DB와 이전 WAR를 백업하고 새 WAR를 설치한다.
스키마 변경이 포함된 배포를 되돌릴 때는 정지 상태에서 이전 WAR와 해당 DB 백업을 함께 복구한다.
DB가 열린 상태에서 파일을 복사하거나 두 JVM이 같은 DB를 동시에 열면 안 된다.

이번 검증의 정상 종료 백업:
`/var/lib/jpetstore/backups/verification-20261130T184624Z/data.tar.gz`.
백업에는 시연 계정 정보가 있으므로 로컬에서도 `.deployment-private` 안에 보관한다.
이번 백업은 로컬 `.deployment-private/data-backup.tar.gz`에도 내려받았고 SHA-256 일치를 확인했다.

## EC2 중지 (별도 사용자 승인 후)

중지 시 URL은 유지되지만 사이트에 접속할 수 없다. EBS와 EIP 비용은 계속 발생한다.
가능하면 앱을 정상 종료한 뒤 EC2를 중지한다. 다음 시작 시 앱은 자동 실행한다.

```sh
sudo systemctl stop jpetstore
```

로컬에서:

```powershell
& $jpetstoreAwsCli ec2 stop-instances --profile jpetstore-demo --region ap-southeast-2 --instance-ids i-072a009c95bf89dba
& $jpetstoreAwsCli ec2 wait instance-stopped --profile jpetstore-demo --region ap-southeast-2 --instance-ids i-072a009c95bf89dba
```

## 시연 종료 후 완전 삭제 (별도 사용자 승인 후)

**삭제하면 DB와 URL을 되돌릴 수 없으므로 먼저 필요한 백업을 내려받는다.**
실행 직전 `resources.json`의 각 ID와 `Application=JPetStore6` 태그를 대조한다.

```powershell
& $jpetstoreAwsCli ec2 terminate-instances --profile jpetstore-demo --region ap-southeast-2 --instance-ids i-072a009c95bf89dba
& $jpetstoreAwsCli ec2 wait instance-terminated --profile jpetstore-demo --region ap-southeast-2 --instance-ids i-072a009c95bf89dba
& $jpetstoreAwsCli ec2 release-address --profile jpetstore-demo --region ap-southeast-2 --allocation-id eipalloc-091b8993e6dfaaa9f
& $jpetstoreAwsCli ec2 delete-security-group --profile jpetstore-demo --region ap-southeast-2 --group-id sg-0d1948d95754f6481
& $jpetstoreAwsCli ec2 delete-key-pair --profile jpetstore-demo --region ap-southeast-2 --key-name jpetstore-demo-20261201
```

루트 EBS는 `DeleteOnTermination=true`로 확인했다. 종료 후 해당 볼륨과 ENI가 삭제됐는지 확인한다.
**EC2 종료만으로 EIP 요금이 끝나지 않으므로 Release 성공을 반드시 확인**한다.
기존 VPC·서브넷·인터넷 게이트웨이·KMS 키·AMI 원본 스냅샷은 삭제하지 않는다.
별도 EBS 스냅샷/AMI/유료 백업은 이번 배포에서 생성하지 않았다.
마지막으로 이번 태그의 유료 리소스가 남지 않았는지 확인하고, 더 이상 필요 없는 로컬 비밀 파일을 정리한다.
