# JPetStore6 동물 상세정보 추가 적재 미리보기

확인일은 **2026-11-22, 한국 시간**이다. 작업 브랜치는 `feat/pet-data`이다. 이 문서는 개발 DB 반영 전 검토 자료다.

## 현재 구조와 조사 범위

Spring MVC의 `DispatcherServlet`에서 상품 요청을 받고, `CatalogController → PetDetailService → PetDetailMapper/XML → HSQLDB`로 조회한다. HSQLDB 2.7.4이며, `JPETSTORE_DB_DIR` 지정값을 우선 사용하고 기본 경로는 `<user.home>/.jpetstore/data`다. 기본 개발 DB 파일과 잠금 파일이 있어 직접 연결하지 않았다. 아래 목록과 수량은 기존 애플리케이션 설정으로 초기화한 **별도 파일 DB** 기준이며 개발 DB의 실시간 목록은 미확인이다.

`CATEGORY.CATID`는 `PRODUCT.CATEGORY`에서, `PRODUCT.PRODUCTID`는 `ITEM.PRODUCTID`에서 참조한다. `PRODUCT.PRODUCTID`는 `VARCHAR(10)` PK이며, `pet_profile.product_id`에서 PK 겸 FK로 사용한다. 프로필은 동물군·학명·품종명을 저장하고, `pet_fact`는 사실 키·개정 번호·범위·대상·확인 상태·요약을 저장한다. `source_reference`는 URL·개정 번호·기관·제목·확인일·이용 조건을 저장한다. `pet_fact_source`가 두 레코드를 연결한다. 기존 테이블과 매퍼를 사용하며 별도 설명·단위 컬럼을 추가하지 않는다. [스키마](../src/main/resources/database/pet-detail-schema.sql) · [서비스](../src/main/java/org/mybatis/jpetstore/service/PetDetailService.java)

## 기존 카탈로그 16개

| 상품 ID | 상품명 | 카테고리 | 조사 상태 |
|---|---|---|---|
| FI-SW-01 | Angelfish | FISH | 해수 표기와 통칭만으로 정확한 종을 특정하기 어려움 |
| FI-SW-02 | Tiger Shark | FISH | 특수 사육·안전 검토 보류. 종명 대응 후보와 사육 적합성을 분리해 확인해야 함 |
| FI-FW-01 | Koi | FISH | 관상 계통과 학명 표기 근거를 추가 대조할 대상 |
| FI-FW-02 | Goldfish | FISH | 이번 미리보기. 종 식별, 상품의 세부 품종은 미확인 |
| K9-BD-01 | Bulldog | DOGS | 기존 프로필에 훈련 사실 추가 제안 |
| K9-PO-02 | Poodle | DOGS | 상품의 크기 변종 확인 필요 |
| K9-DL-01 | Dalmation | DOGS | 표준 품종명과 카탈로그 철자가 달라 수동 확인 필요 |
| K9-RT-01 | Golden Retriever | DOGS | 기존 시범 데이터 유지 |
| K9-RT-02 | Labrador Retriever | DOGS | 기존 시범 데이터 유지 |
| K9-CW-01 | Chihuahua | DOGS | 이번 미리보기. 품종 식별, 개별 품목의 털 유형 미확인 |
| RP-SN-01 | Rattlesnake | REPTILES | 통칭으로 종 미확인. 독성·취급 위험을 검토할 때까지 일반 추천에서 보류 |
| RP-LI-02 | Iguana | REPTILES | 통칭으로 종 미확인 |
| FL-DSH-01 | Manx | CATS | 기존 프로필에 사람 적응 관련 사실 추가 제안 |
| FL-DLH-02 | Persian | CATS | 기존 프로필에 호흡 관련 주의사항 추가 제안 |
| AV-CB-01 | Amazon Parrot | BIRDS | 여러 종을 가리키므로 식별 보류 |
| AV-SB-02 | Finch | BIRDS | 통칭으로 종 미확인 |

## 저장 예정 데이터

`Chihuahua`와 `Goldfish` 프로필 2건을 추가하고, 나머지 3건의 기존 프로필을 재사용한다. 개의 학명은 기존 시범 데이터와 같이 `Canis familiaris`, 고양이는 `Felis catus`를 사용한다. FishBase 식별 목록에서 Goldfish와 `Carassius auratus`의 대응을 확인했다. 세부 품종은 확인되지 않아 `NULL`로 둔다. [FishBase 종 식별 목록](https://www.fishbase.se/identification/SpeciesList.php?genus=Carassius) · [기존 학명 기록](pet-detail-pilot-review.md)

| 상품 ID | 사실 키 | 범위 | 저장 예정 요약 | 출처 |
|---|---|---|---|---|
| K9-CW-01 | `coat_care` | BREED · Chihuahua | 단모형과 장모형의 관리가 다르다. 장모형은 털이 엉키지 않도록 매주 빗질한다. | [American Kennel Club](https://www.akc.org/expert-advice/dog-breeds/chihuahua-right-for-you/) |
| K9-CW-01 | `training_positive` | BREED · Chihuahua | 보상을 활용하는 훈련에 잘 반응하는 경향이 있다. | [American Kennel Club](https://www.akc.org/expert-advice/dog-breeds/chihuahua-right-for-you/) |
| K9-CW-01 | `rough_play` | BREED · Chihuahua | 체구가 작아 거친 놀이 중 다칠 수 있다는 점을 고려한다. | [American Kennel Club](https://www.akc.org/expert-advice/dog-breeds/chihuahua-right-for-you/) |
| FI-FW-02 | `aquarium_space` | SPECIES · Carassius auratus | 작은 장식용 어항은 금붕어의 성장 공간과 안정적인 수질을 확보하기 어렵다. | [RSPCA](https://education.rspca.org.uk/en/web/rspca/adviceandwelfare/pets/fish/environment) |
| FI-FW-02 | `water_tests` | GROUP · FISH | 관상어의 예방 관리에는 수질 검사와 정기적인 물갈이 및 여과기 관리가 포함된다. | [Merck Veterinary Manual](https://www.merckvetmanual.com/all-other-pets/fish/routine-health-care-of-fish) |
| FI-FW-02 | `tank_hygiene` | GROUP · FISH | 먹이를 주거나 수조와 그 안의 용품을 만진 뒤 손을 씻는다. | [Centers for Disease Control and Prevention](https://www.cdc.gov/healthy-pets/about/fish.html) |
| K9-BD-01 | `early_socialization` | BREED · Bulldog | 어릴 때부터 사회화와 기본 훈련을 시작한다. | [American Kennel Club](https://www.akc.org/expert-advice/dog-breeds/bulldog-right-for-you/) |
| FL-DSH-01 | `settling_with_new_people` | BREED · Manx | 가족과 강한 유대를 형성하는 경향이 있고 낯선 사람에게 적응하는 데 시간이 걸릴 수 있다. | [The Cat Fanciers’ Association](https://cfa.org/breed/manx/) |
| FL-DLH-02 | `face_conformation` | BREED · Persian | CFA는 콧구멍이 유난히 좁았던 페르시안에서 호흡 문제가 발생한 사례를 설명한다. | [The Cat Fanciers’ Association](https://cfa.org/breed/persian/) |

출처의 확인일은 모두 2026-11-22다. 표의 한국어 문장은 근거를 검토해 작성한 요약이며, 기관이 작성한 원문이나 평가 점수는 포함되지 않는다. 기존 AKC Bulldog·CFA Manx·Persian 출처는 확인일을 갱신한 새 개정본을 추가하며, 기존 사실과 출처 연결은 그대로 둔다.

## 자료 이용 제한과 보류 사항

- AKC와 CFA는 원문·이미지·로고 복제에 제한을 두고 있다. Merck는 재사용 허가 절차를 제공하며, RSPCA의 교육용 예외에는 별도 조건이 있다. 이 미리보기는 제목·링크·독립적인 사실 요약만 포함한다. [AKC 약관](https://www.akc.org/terms-of-use/) · [CFA 약관](https://cfa.org/terms-of-use/) · [Merck 재사용 허가](https://www.merckvetmanual.com/resourcespages/permissions) · [RSPCA 저작권](https://www.rspca.org.uk/utilities/termsandconditions/copyrightandtrademarks)
- CDC는 공개영역 자료를 이용할 때도 출처와 비보증 표시를 요구하고, 사진과 제3자 자료의 권리는 별도로 확인하도록 안내한다. CDC가 이 프로젝트를 보증한다는 의미는 없다. [CDC 자료 이용 조건](https://www.cdc.gov/other/agencymaterials.html)
- FishBase 식별 페이지는 열렸지만, 이용 조건을 확인하려고 연 홈페이지는 403 응답이었다. 종명 대조에만 참고했고 표·사진·DB 데이터 추출은 보류했다. FishBase의 종 기록 최대 길이와 RSPCA의 사육 개체 성장 사례는 동일한 측정·표본 기준으로 볼 근거가 없어, 단일 크기 수치로 합치지 않았다. 자연 서식지 수치와 수족관 사육 기준도 구분했다. [FishBase 식별 목록](https://www.fishbase.se/identification/SpeciesList.php?genus=Carassius) · [RSPCA 관상어 안내](https://science.rspca.org.uk/en/web/rspca/adviceandwelfare/pets/fish)
- 관리 난이도 등급, 품종별 미확인 수명·크기·수온 및 일반화하기 어려운 활동 점수는 이번 배치에 넣지 않았다. 기존 `UNKNOWN` 항목은 유지한다.

## 실제 반영 전 차이와 복구 절차

| 테이블 | 격리 DB 기준 전 | 제안 반영 후 |
|---|---:|---:|
| PRODUCT | 16 | 16 |
| pet_profile | 5 | 7 |
| pet_fact | 22 | 31 |
| source_reference | 8 | 15 |
| pet_fact_source | 18 | 27 |

[미리보기 SQL](pet-data-expansion-preview.sql)은 기존 상품 ID·카테고리·이름과 프로필의 식별 정보를 대조한다. 같은 프로필, 사실 키 또는 출처 개정본이 있으면 기존 행을 갱신하지 않는다. 실제 적용 전에는 위 다섯 상품의 식별값, 계획된 사실 키의 전체 개정, 출처 URL·개정 충돌을 개발 DB의 읽기 전용 점검에서 비교한다. 값이 다르면 양쪽 값을 검토하고 승인 범위를 다시 확인한다. 개발 DB의 실제 차이는 이 격리 결과와 다를 수 있다.

승인 이후 정상 종료로 DB 잠금을 해제하고 전체 DB 디렉터리를 별도 위치에 백업한 뒤, 복사본에서 개방 가능 여부와 기준 건수를 확인한다. 반영 SQL은 UTF-8로 읽어 단일 트랜잭션에서 실행한다. 커밋 전에 상품 건수, 추가 건수, 외래키 및 출처 연결을 확인하고 불일치하면 롤백한다. 커밋 이후 복구가 필요한 경우 서버를 종료하고 백업 복원은 별도 승인으로 진행한다. 미리보기 SQL은 서버의 자동 초기화에 연결되어 있지 않다.

격리 파일 DB에서 SQL을 실행하고 롤백했을 때 기준 건수로 돌아왔다. 적용 후 재실행에서도 표의 반영 후 건수가 유지됐다. Spring 컨텍스트를 정상 종료하고 같은 파일을 다시 열어 신규 사실과 출처를 조회했다. 미등록 상품, 프로필 없는 상품, 품종이 비어 있는 Goldfish 및 기존 Bulldog 상품 조회도 확인했다. 개발 DB 반영, 실데이터 백업, Tomcat 재시작은 이 단계에서 실행하지 않았다.

## AI 조회 계약

`PetDetailService.getPetDetailByProductId(productId)`의 기존 반환 계약을 사용한다. 프로필의 `animalGroup`, `speciesScientificName`, `breedName`과 사실의 유형·요약·범위·상태, 출처의 기관·URL·확인일을 전달한다. 추천 근거는 출처가 연결된 `VERIFIED` 사실로 제한한다. Goldfish의 사육공간은 종 수준, 수질과 위생은 관상어 동물군 수준이라는 구분을 유지한다. 특수 동물 보류 항목은 이 배치에 추가되지 않으므로 추천 후보 정책에서도 별도 검토 대상이다.
