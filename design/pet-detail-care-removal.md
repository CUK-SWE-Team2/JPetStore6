# 동물 상세정보에서 돌봄 지표 제거

2026-12-02 개발 HSQLDB 2.7.4 작업 기록.

## AI 추천 인터페이스

`PetDetailService.getPetFactsByProductId(productId)`의 메서드 이름과 반환 타입을 유지한다. 공용 매퍼에서 과거 `care_time` 키와 `CARE_DIFFICULTY` 유형을 제외하므로 이 두 사실은 공식 동물 상세정보로 추천 문맥에 전달되지 않는다. `PetFact`의 돌봄 분·기간 및 난이도 기준 필드는 제거했다. 기존 활동, 환경, 건강·안전 문구와 출처·적용 범위를 사용할 수 있다. 리뷰 작성자가 입력한 돌봄 지표는 별도 리뷰 데이터이며 기존 흐름을 유지한다.

## 기존 파일 DB 변경

개발 DB 경로는 `%USERPROFILE%/.jpetstore/data`, 베이스 이름은 `jpetstore`였다. 서버가 사용하지 않는 동안 백업을 복사한 뒤 원본과 해시를 비교했다. 출처 연결을 먼저 삭제하고, 두 사실과 해당 사실 전용 난이도 기준을 같은 트랜잭션에서 삭제했다. 삭제한 연결에서 사용했던 출처는 다른 사실에 남아 있어 44개 출처를 모두 보존했다.

| 데이터 | 전 | 후 |
|---|---:|---:|
| 상품 / 카테고리 / ITEM / 프로필 | 16 / 5 / 28 / 16 | 16 / 5 / 28 / 16 |
| 돌봄 시간·난이도 사실 이력 | 33 | 0 |
| 전체 사실 이력 | 122 | 89 |
| 사실·출처 연결 | 91 | 87 |
| 출처 | 44 | 44 |
| 기존 난이도 기준 | 1 | 0 |

`PET_FACT`에서 `CARE_MIN_MINUTES`, `CARE_MAX_MINUTES`, `CARE_PERIOD`, `RUBRIC_CODE`, `RUBRIC_VERSION`을 제거했다. 기존 DB의 난이도 기준 테이블은 빈 상태로 두었다. 새 DB 스키마에는 해당 테이블과 컬럼이 생성되지 않으며 두 사실의 적재를 제약으로 차단한다. 기존 리뷰용 데이터와 검증 상태 컬럼은 별도 관리한다.

HSQLDB의 DDL은 데이터 삭제 트랜잭션과 별개로 적용된다. 작업 실패 시 서버를 정상 종료하고 변경 파일을 보관한 뒤, 백업의 전체 DB 파일 세트를 별도 복구 디렉터리에 복사해 먼저 개방을 검사한다. 잠금 파일은 복구본에 넣지 않는다. 복구본 사용 시 서버 실행 전에 `JPETSTORE_DB_DIR`을 그 경로로 지정한다. 로컬 백업은 `%USERPROFILE%/.jpetstore/backups/pre-remove-care-20261202-120617`에 있다.

## 팀 개발 DB 적용

이 도구는 서버 시작과 분리되어 있다. 실제 DB에 적용할 때는 먼저 해당 서버를 정상 종료하고, DB 전체 파일 세트를 접근이 제한된 별도 폴더에 백업한다. 새 코드의 배포 준비가 끝난 시점에 적용한다. 팀 개발 DB의 경로를 확인하고, 먼저 그 복사본에서 아래 순서를 실행한다.

JDK 21과 애플리케이션과 같은 HSQLDB 2.7.4 JAR를 사용한다. 팀 저장소 루트의 PowerShell 예시다.

```powershell
$db = 'C:\absolute\path\to\jpetstore-data'
$jar = 'C:\absolute\path\to\hsqldb-2.7.4.jar'
java -cp $jar .\design\RemoveCare.java preview $db
java -cp $jar .\design\RemoveCare.java apply $db
java -cp $jar .\design\RemoveCare.java check $db
```

`preview`에서는 건수를 확인한다. `apply`는 두 지표와 해당 연결 및 기존 CARE_SAFETY 기준을 정리하고 전용 컬럼을 제거한다. 모든 원문 출처 행을 보존한다. 전용 컬럼에 다른 사실이 의존하거나 별도 평가 스키마가 있으면 중단한다. DDL 단계가 중단되면 로그와 백업을 확인하고 같은 명령을 재실행하거나 백업 파일 세트로 복구한다. `check`는 재개방 후 대상 행과 전용 컬럼이 없는지 검사한다. 완료 후 업데이트된 앱을 시작해 상품과 리뷰를 확인한다.
