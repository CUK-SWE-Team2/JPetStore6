# JPetStore6 전체 상품 상세정보 반영 미리보기

작업 브랜치 `feat/pet-data`. 자료 확인일은 2026-11-22(한국 시간)이다. 개발 DB 기본 디렉터리에는 잠금 파일이 있어 직접 접근하지 않았다. 이전 불도그 검증 DB를 정상 종료한 상태에서 복사해 기준 백업을 만들고, 그 백업의 별도 복사본에서 검증했다.

## 현재 구조

Spring MVC의 기존 상품·품목 컨트롤러가 PRODUCT ID로 `PetDetailService`와 MyBatis 매퍼를 호출한다. HSQLDB 2.7.4 파일 DB는 `JPETSTORE_DB_DIR`로 설정한다. 기존 `CATEGORY.CATID → PRODUCT.CATEGORY`, `PRODUCT.PRODUCTID → ITEM.PRODUCTID` 관계와 `pet_profile`, `pet_fact`, `source_reference`, `pet_fact_source`를 사용한다. 스키마 변경은 없다. 컨트롤러의 `PetDetailView`는 화면에 사용할 사실만 분류하고, 하단 출처는 원문 URL별 최신 사용 개정본을 표시한다. 사실별 원래 출처 개정 연결은 DB에 유지된다.

## 전체 상품 등록 현황

수량은 격리 DB에 세 스크립트를 적용한 뒤 현재 조회되는 사실 수다. 검증 완료는 모든 계획 정보가 확인된 경우를 뜻한다. 이번 검토에는 이 상태로 분류한 상품이 없다. 부분 완료 상품에는 확인 가능한 정보만 적재했고, 매칭 실패와 확인 필요 상품에는 일반 정보 또는 안전 안내와 함께 `catalog_identity = UNKNOWN`을 기록했다.

| 상품 ID | 기존 표시명 | 카테고리 | 상태 | 사실 수 | 확인하거나 보류한 내용 |
|---|---|---|---|---:|---|
| `AV-CB-01` | Amazon Parrot | BIRDS | 매칭 실패 | 3 | 아마존앵무류 통칭. 정확한 종 보류. |
| `AV-SB-02` | Finch | BIRDS | 매칭 실패 | 3 | 핀치 통칭. 정확한 종 보류. |
| `FL-DLH-02` | Persian | CATS | 부분 완료 | 6 | 품종 특성·털 관리·호흡 주의와 고양이군 수직 공간. |
| `FL-DSH-01` | Manx | CATS | 부분 완료 | 6 | 품종 성향·척추 건강과 고양이군 수직 공간. |
| `K9-BD-01` | Bulldog | DOGS | 부분 완료 | 14 | 기존 불도그 시범 데이터와 반려견 예방 관리. |
| `K9-CW-01` | Chihuahua | DOGS | 부분 완료 | 4 | 털 유형별 관리·훈련·거친 놀이 주의. |
| `K9-DL-01` | Dalmation | DOGS | 매칭 실패 | 2 | 카탈로그 철자 Dalmation과 AKC 표준명 Dalmatian이 달라 품종 연결 보류. |
| `K9-PO-02` | Poodle | DOGS | 부분 완료 | 2 | 푸들로 확인. 크기 변종에 따른 값은 보류. |
| `K9-RT-01` | Golden Retriever | DOGS | 부분 완료 | 6 | 운동·털·수명과 반려견 일반 예방 관리. |
| `K9-RT-02` | Labrador Retriever | DOGS | 부분 완료 | 6 | 운동·털·수명과 반려견 일반 예방 관리. |
| `FI-FW-01` | Koi | FISH | 확인 필요 | 3 | 관상용 코이 일반 정보만 확보. 상품의 계통·학명과 세부 사육조건 확인 필요. |
| `FI-FW-02` | Goldfish | FISH | 부분 완료 | 4 | Carassius auratus 확인. 세부 품종·사육 수치 보류. |
| `FI-SW-01` | Angelfish | FISH | 매칭 실패 | 2 | Angelfish 통칭. 해수 설명만으로 정확한 종을 특정할 수 없음. |
| `FI-SW-02` | Tiger Shark | FISH | 부분 완료 | 1 | Galeocerdo cuvier 확인. 일반 반려동물 사육·추천 적합성 미확인. |
| `RP-LI-02` | Iguana | REPTILES | 매칭 실패 | 3 | Iguana 통칭. 종에 따라 다른 온도·습도·UVB 수치 보류. |
| `RP-SN-01` | Rattlesnake | REPTILES | 매칭 실패 | 2 | 방울뱀류의 독사 위험 확인. 정확한 종 미확인, 직접 취급 및 일반 추천 대상에서 보류. |

## 출처와 범위

다음은 전체 카탈로그 추가 SQL에서 실제 연결되는 자료다. 기존 Bulldog 및 확장 검토의 원문 주소와 날짜도 DB에 보존한다.

| 기관 | 자료 | 적용 범위 |
|---|---|---|
| CDC | [Dogs](https://www.cdc.gov/healthy-pets/about/dogs.html) | 동물군 |
| CDC | [Birds](https://www.cdc.gov/healthy-pets/about/birds.html) | 동물군 |
| Centers for Disease Control and Prevention | [Fish](https://www.cdc.gov/healthy-pets/about/fish.html) | 동물군 |
| CDC | [Reptiles and Amphibians](https://www.cdc.gov/healthy-pets/about/reptiles-and-amphibians.html) | 동물군 |
| CDC / NIOSH | [Venomous Snakes at Work](https://www.cdc.gov/niosh/outdoor-workers/about/venomous-snakes.html) | 동물군 |
| RSPCA | [Creating a Good Home for Cats](https://www.rspca.org.uk/adviceandwelfare/pets/cats/environment) | 동물군 |
| American Kennel Club | [Poodle Dog Breed Information](https://www.akc.org/dog-breeds/poodle-standard/) | 품종 |
| Merck Veterinary Manual | [Overview of Aquarium Fish](https://www.merckvetmanual.com/exotic-and-laboratory-animals/aquarium-fish/overview-of-aquarium-fish) | 동물군 |
| Merck Veterinary Manual | [Routine Health Care of Fish](https://www.merckvetmanual.com/all-other-pets/fish/routine-health-care-of-fish) | 동물군 |
| Smithsonian Tropical Research Institute | [Shorefishes of the Eastern Pacific — Tiger Shark](https://biogeodb.stri.si.edu/sftep/en/thefishes/species/103) | 종 |

FishBase의 금붕어 식별 결과는 앞선 검토에 기록했다. 자연 서식 자료의 수온·크기를 가정 수족관 권장치로 환산하지 않았다. 개의 표준명 대조에는 AKC 품종 페이지를 확인했으며, Dalmatian은 철자 차이를 숨기고 자동 매칭하지 않았다. [금붕어 출처 기록](pet-data-expansion-review.md) · [AKC Dalmatian](https://www.akc.org/dog-breeds/dalmatian/)

AKC·RSPCA·Merck의 원문·사진·표 재사용에는 기관별 제한이 있고, CDC 자료도 출처와 비보증 표시 및 제3자 권리 확인이 필요하다. Smithsonian 이용약관 페이지는 403 응답이어서 해당 페이지의 표·이미지·수치 재사용을 보류했다. 시범 SQL에는 독자적으로 작성한 요약과 확인 가능한 링크만 포함했다. 정량 자료의 비교 기준이 맞지 않거나 근거가 부족한 경우 숫자를 적재하지 않았다. [AKC](https://www.akc.org/terms-of-use/) · [RSPCA](https://www.rspca.org.uk/utilities/termsandconditions/copyrightandtrademarks) · [Merck](https://www.merckvetmanual.com/resourcespages/permissions) · [CDC](https://www.cdc.gov/other/agencymaterials.html)

## 적재 순서와 전후 비교

[불도그 미리보기](bulldog-detail-preview.sql), [확장 미리보기](pet-data-expansion-preview.sql), [전체 카탈로그 미리보기](pet-detail-catalog-preview.sql) 순서다. 기본 DB에서 상품 ID·이름·카테고리를 비교하고, 기존 프로필과 사실 개정은 건드리지 않는다. 동일 키와 출처 개정의 중복 생성을 막는다. 세 파일 모두 애플리케이션 자동 초기화 밖에 있다.

| 테이블 | 격리 백업 기준 | 미리보기 적용 후 |
|---|---:|---:|
| PRODUCT | 16 | 16 |
| pet_profile | 5 | 16 |
| pet_fact | 30 | 67 |
| source_reference | 12 | 27 |
| pet_fact_source | 26 | 56 |

현재 조회 사실 67건 중 **출처가 연결된 검증 사실 55건**과 **확인 필요 12건**이다. 기존 기준 대비 사실 37건을 추가했고, 그중 7건은 종·품종 확인 상태다. 롤백 시 기준 건수로 돌아왔으며 두 번 적용해도 동일 건수를 유지했다. 16개 모두 기존 서비스로 프로필과 출처가 연결된 사실을 조회했다.

Maven 테스트 102개와 WAR 빌드가 통과했다. 격리 파일 DB로 Tomcat을 두 차례 시작해 매번 16개 Product 화면과 불도그 Item 두 화면을 조회했다. 출처 영역의 위치, 링크 중복 여부, 미확인 표시와 데이터 격리를 확인했고, 첫 번째 실행에서 가격·재고·장바구니·로그인도 확인했다. 로그아웃·주문, 실제 리뷰·AI 브랜치 연동 및 모바일 기기에서의 육안 검증은 이번에 수행하지 않았다.

실제 DB 반영은 승인 후 진행한다. 대상 서버를 정상 종료해 잠금이 해제되면 개발 DB 디렉터리 전체를 별도 위치에 복사하고, 복사본에서 열림 여부와 건수를 검증한다. 실제 상품 식별값, 사실 키·최신 개정, 출처 URL·개정 충돌을 미리보기와 비교한다. 차이가 있으면 별도 검토한다. 승인된 SQL은 단일 트랜잭션으로 실행하고 건수와 연결을 확인한 뒤 커밋한다. 불일치 시 롤백한다. 커밋 이후 복구가 필요한 경우 서버를 종료하고 백업 복원을 별도로 승인받는다.

## 승인 후 개발 DB 반영 결과

2026-11-22에 기본 개발 DB에 반영했다. 기존 잠금 파일은 갱신이 멈춰 있었고 실행 중인 Java 프로세스를 발견하지 못했다. 개발 DB를 열기 전 전체 디렉터리를 복사하고 파일 해시가 원본과 일치하는지 확인했다. 백업의 별도 복사본에서 SQL을 실행해 사전 검증했고, 원본의 해시가 백업 시점과 동일함을 다시 확인한 뒤 개발 DB에 단일 트랜잭션으로 적용했다.

| 테이블 | 개발 DB 반영 전 | 반영 후 |
|---|---:|---:|
| PRODUCT | 16 | 16 |
| pet_profile | 5 | 16 |
| pet_fact | 22 | 67 |
| source_reference | 8 | 27 |
| pet_fact_source | 18 | 56 |

커밋 전에 상품 식별값, 승인된 프로필과 최신 사실, 연결된 출처 개정을 미리보기와 대조했다. 커밋과 정상 종료 후 같은 개발 DB를 다시 열어 값과 건수를 확인했다. 백업은 작업공간의 `.jpetstore-2.1-verification/approved-20261122-234904/backup`에 보관했다.
