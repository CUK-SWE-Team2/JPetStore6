# 돌봄 시간과 사육 난이도 반영 미리보기

검토일 2026-11-23. 팀 브랜치 `feat/pet-data`. 대상은 [기존 상품 목록의 16개 PRODUCT](pet-detail-catalog-review.md)다. 기존 Spring MVC, HSQLDB 파일 영속화, PRODUCT ID 기반 MyBatis 조회와 표·카드 JSP를 재사용한다. 상품·품목·가격·재고는 이 SQL의 변경 대상에 포함되지 않는다.

## 조사 결과

| 대상 | 기존 근거 및 추가 검토 | 직접 돌봄 총시간 | 난이도 |
|---|---|---|---|
| Bulldog | 운동·과열·호흡·얼굴 주름 관리. PDSA는 본문에 운동 최대 1시간, 표에는 최소 1시간이라고 적어 기준이 상충한다. 모두 운동 시간이며 총시간으로 사용할 수 없다. [PDSA](https://www.pdsa.org.uk/pet-help-and-advice/looking-after-your-pet/puppies-dogs/medium-dogs/bulldog) · [RSPCA](https://www.rspca.org.uk/adviceandwelfare/pets/genetics/caring/dogs) | 확인 중 | 어려움 제안 |
| Chihuahua, Dalmation, Poodle, Golden Retriever, Labrador Retriever | 기존 품종별 근거와 반려견 일반 관리 참고. Dalmation의 품종 매칭과 Poodle의 크기 구분은 미확인이다. 운동 요구만으로 총 돌봄 시간을 만들 수 없다. [AKC Poodle](https://www.akc.org/dog-breeds/poodle-standard/) · [AKC Dalmatian](https://www.akc.org/dog-breeds/dalmatian/) | 확인 중 5개 | 확인 중 5개 |
| Manx, Persian | 고양이군 공간·놀이 관리와 기존 품종 근거 참고. 가구·개체별 작업 시간이 달라 총시간 기준은 보류한다. [RSPCA 고양이 환경](https://www.rspca.org.uk/adviceandwelfare/pets/cats/environment) | 확인 중 2개 | 확인 중 2개 |
| Koi, Goldfish, Angelfish, Tiger Shark | 수질·설비·급여 확인. Goldfish의 급여 자료는 먹이를 소비하는 시간이며 사람의 직접 돌봄 시간과 다르다. Angelfish와 Koi 세부 식별은 보류한다. Tiger Shark는 일반 추천에서 제외 검토 중이다. [RSPCA 수조 관리](https://education.rspca.org.uk/en/web/rspca/adviceandwelfare/pets/fish/environment) · [Agriculture Victoria](https://agriculture.vic.gov.au/livestock-and-animals/animal-welfare-victoria/other-pets/caring-for-your-pet-fish) | 확인 중 4개 | 확인 중 4개 |
| Amazon Parrot, Finch | 새장 청소, 급여, 상호작용은 종별 차이가 있다. 두 상품 모두 정확한 종이 미확인이다. [CDC 반려 조류](https://www.cdc.gov/healthy-pets/about/birds.html) | 확인 중 2개 | 확인 중 2개 |
| Iguana, Rattlesnake | 파충류 환경과 안전 근거를 검토했다. 두 상품 모두 정확한 종이 미확인이지만 방울뱀류의 독사 위험은 동물군 수준에서 확인된다. [CDC 파충류](https://www.cdc.gov/healthy-pets/about/reptiles-and-amphibians.html) · [CDC NIOSH 독사](https://www.cdc.gov/niosh/outdoor-workers/about/venomous-snakes.html) | 확인 중 2개 | Iguana 확인 중, Rattlesnake 어려움 제안 |

일반 검색에는 종별 일일 시간을 제시하는 보조 가이드가 있었지만, 이 카탈로그의 정확한 상품 매칭과 작업의 중복 여부를 검증할 근거가 부족해 저장 대상에서 제외했다. [보조 검색 후보](https://www.petspiration.com/ownership/how-much-time-do-you-really-need-for-a-pet-a-daily-care-guide-by-species)

## 팀 평가안 v1

- **시간**은 급여·직접 활동·청소·관리의 확인된 시간만 검토한다. 혼자 둘 수 있는 시간은 제외한다.
- **환경·설비**는 필요한 공간과 온습도 조절, 전용 설비와 일상 모니터링 여부를 본다.
- **활동·위생·건강**은 운동·놀이 요구와 반복되는 위생·건강 관리 작업을 본다.
- **전문 지식·안전**은 일반 관리 이상의 숙련이나 중대한 사람·동물 안전 위험이 확인되는지 본다.
- 중대한 안전 위험 또는 일상 환경·위생 조절이 필요한 복합 건강 부담이 확인되면 어려움 후보로 본다. 그 외에는 7개 항목의 근거를 확보해 표준적인 관리만 필요하면 쉬움, 추가 정기 관리나 설비가 필요하면 보통을 검토한다. 현재 쉬움·보통을 확정할 상품은 없다.
- 불도그와 방울뱀에 대한 어려움은 팀 기준 제안이다. 공식 기관의 등급이나 개별 동물 진단이 아니다.

## 반영과 조회 계약

1. 운영 중인 개발 DB를 정상 종료하고 백업한다. [메타데이터 DDL](pet-care-metadata-schema.sql)은 컬럼만 추가한다. HSQLDB의 DDL은 별도로 커밋되므로, 데이터 롤백으로 컬럼이 제거되지는 않는다.
2. [데이터 SQL](pet-care-data-preview.sql)을 단일 트랜잭션에서 실행하고 16개 상품과 연결을 확인한 뒤 커밋한다. 반복 실행은 기존 사실 개정과 출처 관계를 보존한다.
3. UI는 미적용 DB에서도 조회한다. 적용된 DB에서는 기존 `checkedOn`, `scopeLevel`, `scopeSubject`와 새 `sourceType`, `evidenceStatus`, `valueOrigin`, `careMinMinutes`, `careMaxMinutes`, `carePeriod`를 PRODUCT ID로 조회한다. 분 단위와 일·주 기준이 확인되지 않은 값은 비워 둔다.
4. AI는 공식·전문 근거가 붙은 검증 사실을 사용하고 `TEAM_DERIVED`의 등급을 별도 값으로 구분한다. 웹 검색으로 일부 확인한 성향·활동·수명만 보조 표시할 수 있다. 비공식 정보는 건강 경고와 필수 사육조건으로 표시하지 않는다.

격리 DB 기준 출처는 공식·전문 26건, 보조 전문 1건, 일반 웹 0건이다. 연결 사실은 각각 53건, 5건, 0건이다. 한 사실이 두 출처 유형을 가질 수 있으므로 합산 시 중복이 있다. 전체 16개에 돌봄 상태를 기록했고, 2개 난이도는 근거·팀 평가 기준을 연결했다. 실제 개발 DB 반영은 승인 대기다.
