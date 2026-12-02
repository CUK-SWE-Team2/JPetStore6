# 전체 상품 상세정보 업데이트 미리보기

기준 2026-12-01. 운영 중인 개발 DB의 로그에 Windows 파일 잠금이 있어, DB를 열지 않고 해당 업데이트 직전의 검증 백업에 직전 승인 SQL을 재현했다. 이 기준에는 PRODUCT 16개, ITEM 28개, 프로필 16개, 이력 포함 사실 115건, 출처 38건, 연결 82건이 있다. 실시간 원본과의 차이는 반영 직전 비교가 필요하다. 이 작업에서는 개발 DB를 변경하지 않았다.

## 상품별 변경 예정

| PRODUCT ID | 카테고리 | 기존 상품명 | 식별 상태 | 최신 사실 / 미확인 | 변경 예정 |
|---|---|---|---|---:|---|
| AV-CB-01 | BIRDS | Amazon Parrot | 종·품종 확인 필요 | 8 / 3 | 반려조 지침과 아마존앵무류 수명 범위 유지. 종·개체 수명 및 소음 수치 보류. |
| AV-SB-02 | BIRDS | Finch | 종·품종 확인 필요 | 8 / 3 | 반려조 지침과 핀치류 횃대 배치 유지. 종별 수명·먹이 비율 보류. |
| FL-DLH-02 | CATS | Persian | 종 또는 품종 확인 | 9 / 2 | CFA 품종·Cats Protection 공통 지침 유지. 품종 수명 수치는 추가 확인. |
| FL-DSH-01 | CATS | Manx | 종 또는 품종 확인 | 8 / 2 | CFA 품종·Cats Protection 공통 지침 유지. 개체의 털 길이 변종 수치 보류. |
| K9-BD-01 | DOGS | Bulldog | 종 또는 품종 확인 | 15 / 1 | 최신 운동·환경·건강 지침 유지. 이전 감사에서 확인한 단두형 소개·입양 전 문구의 근거 범위를 재검토. |
| K9-CW-01 | DOGS | Chihuahua | 종 또는 품종 확인 | 6 / 2 | 품종 공통 운동 문구 추가 후보. 털 길이 변종을 전제하는 손질 빈도 보류. |
| K9-DL-01 | DOGS | Dalmation | 종·품종 확인 필요 | 4 / 3 | 표기 Dalmation 유지. Dalmatian 품종 매칭 보류, RSPCA 반려견 공통 생활환경 추가. |
| K9-PO-02 | DOGS | Poodle | 품종 확인 · 변종 미확인 | 4 / 2 | 푸들 공통 털 엉킴 관리, 규칙적인 운동·놀이 추가. 신장·변종별 위험은 VARIETY_UNKNOWN. |
| K9-RT-01 | DOGS | Golden Retriever | 종 또는 품종 확인 | 7 / 2 | 품종 빗질 및 털갈이 관리 추가 후보. 운동 시간과 총 돌봄 시간 구분. |
| K9-RT-02 | DOGS | Labrador Retriever | 종 또는 품종 확인 | 7 / 2 | 품종 빗질 지침 추가 후보. 운동 시간과 총 돌봄 시간 구분. |
| FI-FW-01 | FISH | Koi | 종·품종 확인 필요 | 7 / 3 | OATA 관상용 코이 연못 지침 유지. 상품 학명 식별 보류. |
| FI-FW-02 | FISH | Goldfish | 종 또는 품종 확인 | 8 / 2 | FishBase 학명과 OATA 수조 자료 유지. 팬시·코멧 유형을 구분하고 기존 위생 중복은 별도 개정 검토. |
| FI-SW-01 | FISH | Angelfish | 종·품종 확인 필요 | 5 / 3 | 해수 엔젤피시로 확인되는 경우의 조건부 안전 안내 유지. 종별 수온·염분·합사 수치 보류. |
| FI-SW-02 | FISH | Tiger Shark | 종 또는 품종 확인 | 4 / 2 | Smithsonian 해양 종 자료 유지. 가정 수조 적합성 및 추천 보류는 출처 사실과 팀 정책을 분리할 후보. |
| RP-LI-02 | REPTILES | Iguana | 종·품종 확인 필요 | 5 / 3 | Merck 파충류 공통 지침 유지. 그린이구아나 전용 온습도·UVB 수치 보류. |
| RP-SN-01 | REPTILES | Rattlesnake | 종·품종 확인 필요 | 4 / 2 | CDC·NIOSH 독사 비접촉 안전 문구와 기존 팀 평가 유지. 종별 사육 지침 보류. |

## 구조와 적용 규칙

- PRODUCT·CATEGORY·ITEM 연결과 pet_profile의 PRODUCT ID를 유지한다. pet_fact의 최신 개정만 MyBatis에서 조회하고 pet_fact_source로 원문을 연결한다. Product.jsp와 Item.jsp는 공통 Fragment에서 범위와 상태를 표시한다.
- 기존 `verification_status`의 UNKNOWN과 `evidence_status`의 MISSING을 함께 쓰면 제약을 유지할 수 있다. 부분 확인은 검증할 수 있는 문장만 남기고 `evidence_status=PARTIAL`을 사용한다. `NOT_APPLICABLE`은 기존 저장 상태를 유지한다. 수치 충돌은 근거를 확인할 때까지 등록하지 않는다.
- 별도 식별 상태와 사유 코드 전용 컬럼은 없다. 이번 미리보기에서는 식별 판정은 위 표에, 세부 미확인 사유는 기존 `status_note`에 사용자용 문장으로 기록한다. AI에서 기계 판독 가능한 식별 상태와 사유 코드가 필요하면 별도의 선택적 컬럼을 설계한다.
- 돌봄 시간은 16개 모두 `CARE_TIME_UNSUPPORTED`. SQL에서는 기존 UNKNOWN/MISSING 행에 근거 부족 이유를 덧붙인다. 운동이나 청소 빈도를 총 돌봄 시간으로 환산하지 않는다.
- 난이도는 이미 기록된 팀 평가를 유지한다. 새 평가는 필요한 생활공간·전문 장비·영양·위생·사회화·안전 근거가 부족하면 UNASSESSED다. 충분한 근거가 있는 경우 전문 환경이나 중대한 안전 요구는 HARD, 통상적인 조건 외에 반복 관리가 필요하면 MODERATE, 모든 핵심 항목에서 일반적인 관리 조건을 충족하면 EASY 후보로 분류한다. 새 평가를 DB에 기록하기 전에 팀 기준을 확정해야 한다.

## 현재 사실 및 출처 목록

감사 재현본의 최신 사실이다. 상태는 DB 기록값이며, 11월 30일 독립 감사에서 표시한 부분 검증과 표현 수정 후보는 원 보고서에 남아 있다. 숫자는 개정 번호다.

| PRODUCT ID | 사실 키 / 개정 | 값 또는 메모 | 범위 | DB 상태 / 근거 상태 | 원문 |
|---|---|---|---|---|---|
| AV-CB-01 | amazon_group_lifespan / 1 | SOURCE_FACT | GROUP · 아마존앵무류 | VERIFIED / VERIFIED | [Merck Veterinary Manual · 2026-12-01](https://www.merckvetmanual.com/bird-owners/choosing-and-taking-care-of-a-pet-bird/choosing-a-pet-bird) |
| AV-CB-01 | bird_daily_hygiene / 1 | SOURCE_FACT | GROUP · 반려조 | VERIFIED / VERIFIED | [Association of Avian Veterinarians · 2026-12-01](https://www.aav.org/resource/resmgr/pdf_2019/AAV_Basic-Care-for-Companion.pdf) |
| AV-CB-01 | bird_hygiene / 1 | SOURCE_FACT | GROUP · 반려 조류 | VERIFIED / 미기록 | [CDC · 2026-11-22](https://www.cdc.gov/healthy-pets/about/birds.html) |
| AV-CB-01 | bird_space_enrichment / 1 | SOURCE_FACT | GROUP · 반려조 | VERIFIED / VERIFIED | [Association of Avian Veterinarians · 2026-12-01](https://www.aav.org/resource/resmgr/pdf_2019/AAV_Basic-Care-for-Companion.pdf) · [Merck Veterinary Manual · 2026-12-01](https://www.merckvetmanual.com/exotic-and-laboratory-animals/pet-birds/overview-of-pet-birds) |
| AV-CB-01 | care_difficulty / 1 | — | GROUP · BIRDS | UNKNOWN / MISSING | — |
| AV-CB-01 | care_time / 1 | — | GROUP · BIRDS | UNKNOWN / MISSING | — |
| AV-CB-01 | catalog_identity / 1 | — | GROUP · BIRDS | UNKNOWN / 미기록 | — |
| AV-CB-01 | environment_bird / 1 | SOURCE_FACT | GROUP · 반려 조류 | VERIFIED / 미기록 | [CDC · 2026-11-22](https://www.cdc.gov/healthy-pets/about/birds.html) |
| AV-SB-02 | bird_daily_hygiene / 1 | SOURCE_FACT | GROUP · 반려조 | VERIFIED / VERIFIED | [Association of Avian Veterinarians · 2026-12-01](https://www.aav.org/resource/resmgr/pdf_2019/AAV_Basic-Care-for-Companion.pdf) |
| AV-SB-02 | bird_hygiene / 1 | SOURCE_FACT | GROUP · 반려 조류 | VERIFIED / 미기록 | [CDC · 2026-11-22](https://www.cdc.gov/healthy-pets/about/birds.html) |
| AV-SB-02 | bird_space_enrichment / 1 | SOURCE_FACT | GROUP · 반려조 | VERIFIED / VERIFIED | [Association of Avian Veterinarians · 2026-12-01](https://www.aav.org/resource/resmgr/pdf_2019/AAV_Basic-Care-for-Companion.pdf) · [Merck Veterinary Manual · 2026-12-01](https://www.merckvetmanual.com/exotic-and-laboratory-animals/pet-birds/overview-of-pet-birds) |
| AV-SB-02 | care_difficulty / 1 | — | GROUP · BIRDS | UNKNOWN / MISSING | — |
| AV-SB-02 | care_time / 1 | — | GROUP · BIRDS | UNKNOWN / MISSING | — |
| AV-SB-02 | catalog_identity / 1 | — | GROUP · BIRDS | UNKNOWN / 미기록 | — |
| AV-SB-02 | environment_bird / 1 | SOURCE_FACT | GROUP · 반려 조류 | VERIFIED / 미기록 | [CDC · 2026-11-22](https://www.cdc.gov/healthy-pets/about/birds.html) |
| AV-SB-02 | finch_perch_space / 1 | SOURCE_FACT | GROUP · 핀치류 | VERIFIED / VERIFIED | [Association of Avian Veterinarians · 2026-12-01](https://www.aav.org/resource/resmgr/pdf_2019/AAV_Basic-Care-for-Companion.pdf) |
| FI-FW-01 | care_difficulty / 1 | — | GROUP · FISH | UNKNOWN / MISSING | — |
| FI-FW-01 | care_time / 1 | — | GROUP · FISH | UNKNOWN / MISSING | — |
| FI-FW-01 | catalog_identity / 1 | — | GROUP · FISH | UNKNOWN / 미기록 | — |
| FI-FW-01 | environment_pond / 1 | SOURCE_FACT | GROUP · 관상용 코이 | VERIFIED / 미기록 | [Merck Veterinary Manual · 2026-11-22](https://www.merckvetmanual.com/exotic-and-laboratory-animals/aquarium-fish/overview-of-aquarium-fish) |
| FI-FW-01 | environment_water / 1 | SOURCE_FACT | GROUP · 관상어 관리 | VERIFIED / 미기록 | [Merck Veterinary Manual · 2026-11-22](https://www.merckvetmanual.com/all-other-pets/fish/routine-health-care-of-fish) |
| FI-FW-01 | koi_pond_equipment / 1 | SOURCE_FACT | GROUP · 관상용 코이 | VERIFIED / VERIFIED | [OATA · 2026-12-01](https://ornamentalfish.org/what-we-do/advice-information/care-sheets/caresheets-coldwater-fish/how-to-look-after-pond-fish/) |
| FI-FW-01 | koi_pond_space / 1 | SOURCE_FACT | GROUP · 관상용 코이 | VERIFIED / VERIFIED | [OATA · 2026-12-01](https://ornamentalfish.org/what-we-do/advice-information/care-sheets/caresheets-coldwater-fish/how-to-look-after-pond-fish/) |
| FI-FW-02 | aquarium_hygiene / 1 | SOURCE_FACT | GROUP · 관상어 관리 | VERIFIED / 미기록 | [Centers for Disease Control and Prevention · 2026-11-22](https://www.cdc.gov/healthy-pets/about/fish.html) |
| FI-FW-02 | aquarium_space / 1 | SOURCE_FACT | SPECIES · Carassius auratus | VERIFIED / 미기록 | [RSPCA · 2026-11-22](https://education.rspca.org.uk/en/web/rspca/adviceandwelfare/pets/fish/environment) |
| FI-FW-02 | care_difficulty / 1 | — | GROUP · FISH | UNKNOWN / MISSING | — |
| FI-FW-02 | care_time / 1 | — | GROUP · FISH | UNKNOWN / MISSING | — |
| FI-FW-02 | goldfish_comet_compatibility / 1 | SOURCE_FACT | SPECIES · Carassius auratus | VERIFIED / VERIFIED | [OATA · 2026-12-01](https://ornamentalfish.org/what-we-do/advice-information/care-sheets/caresheets-coldwater-fish/how-to-look-after-goldfish-in-an-aquarium-fishtank/) |
| FI-FW-02 | goldfish_taxonomy / 1 | SOURCE_FACT | SPECIES · Carassius auratus | VERIFIED / VERIFIED | [FishBase · 2026-12-01](https://www.fishbase.se/FieldGuide/FieldGuideSummary.php?c_code=036&genusname=Carassius&speciesname=auratus) |
| FI-FW-02 | tank_hygiene / 1 | SOURCE_FACT | GROUP · FISH | VERIFIED / 미기록 | [Centers for Disease Control and Prevention · 2026-11-22](https://www.cdc.gov/healthy-pets/about/fish.html) |
| FI-FW-02 | water_tests / 1 | SOURCE_FACT | GROUP · FISH | VERIFIED / 미기록 | [Merck Veterinary Manual · 2026-11-22](https://www.merckvetmanual.com/all-other-pets/fish/routine-health-care-of-fish) |
| FI-SW-01 | aquarium_hygiene / 1 | SOURCE_FACT | GROUP · 관상어 관리 | VERIFIED / 미기록 | [Centers for Disease Control and Prevention · 2026-11-22](https://www.cdc.gov/healthy-pets/about/fish.html) |
| FI-SW-01 | care_difficulty / 1 | — | GROUP · FISH | UNKNOWN / MISSING | — |
| FI-SW-01 | care_time / 1 | — | GROUP · FISH | UNKNOWN / MISSING | — |
| FI-SW-01 | catalog_identity / 1 | — | GROUP · FISH | UNKNOWN / 미기록 | — |
| FI-SW-01 | marine_angelfish_species_check / 1 | SOURCE_FACT | GROUP · 해수 엔젤피시(Pomacanthidae) 지침 | VERIFIED / VERIFIED | [OATA · 2026-12-01](https://ornamentalfish.org/what-we-do/advice-information/care-sheets/caresheets-marine-fish/how-to-look-after-angelfish/) |
| FI-SW-02 | care_difficulty / 1 | — | GROUP · FISH | UNKNOWN / MISSING | — |
| FI-SW-02 | care_time / 1 | — | GROUP · FISH | UNKNOWN / MISSING | — |
| FI-SW-02 | tiger_shark_caution / 1 | 큰 해양 상어로, 이 자료는 일반 가정 수조의 사육 적합성을 뒷받침하지 않는다. 일반 반려동물 추천에서 보류한다. | SPECIES · Galeocerdo cuvier | VERIFIED / 미기록 | [Smithsonian Tropical Research Institute · 2026-11-22](https://biogeodb.stri.si.edu/sftep/en/thefishes/species/103) |
| FI-SW-02 | tiger_shark_marine_identity / 1 | SOURCE_FACT | SPECIES · Galeocerdo cuvier | VERIFIED / VERIFIED | [Smithsonian Tropical Research Institute · 2026-11-22](https://biogeodb.stri.si.edu/sftep/en/thefishes/species/103) |
| FL-DLH-02 | care_difficulty / 1 | — | BREED · Persian | UNKNOWN / 미기록 | — |
| FL-DLH-02 | care_time / 1 | — | GROUP · CATS | UNKNOWN / MISSING | — |
| FL-DLH-02 | cat_feeding_setup / 1 | SOURCE_FACT | GROUP · CATS | VERIFIED / VERIFIED | [Cats Protection · 2026-12-01](https://www.cats.org.uk/help-and-advice/caring-for-your-cat/diet/feeding) |
| FL-DLH-02 | coat_care / 1 | SOURCE_FACT | BREED · Persian | VERIFIED / 미기록 | [The Cat Fanciers’ Association · 2026-11-21](https://cfa.org/breed/persian/) |
| FL-DLH-02 | environment_vertical / 2 | SOURCE_FACT | GROUP · CATS | VERIFIED / VERIFIED | [Cats Protection · 2026-12-01](https://www.cats.org.uk/help-and-advice/caring-for-your-cat/home-and-environment/indoor-cats) |
| FL-DLH-02 | face_conformation / 1 | SOURCE_FACT | BREED · Persian | VERIFIED / 미기록 | [The Cat Fanciers’ Association · 2026-11-22](https://cfa.org/breed/persian/) |
| FL-DLH-02 | handwashing / 1 | SOURCE_FACT | GROUP · CATS | VERIFIED / 미기록 | [Centers for Disease Control and Prevention · 2026-11-21](https://www.cdc.gov/healthy-pets/about/) |
| FL-DLH-02 | persian_coat / 1 | SOURCE_FACT | BREED · Persian | VERIFIED / VERIFIED | [The Cat Fanciers' Association · 2026-12-01](https://cfa.org/breeds/page/3/) |
| FL-DLH-02 | temperament / 1 | SOURCE_FACT | BREED · Persian | VERIFIED / 미기록 | [The Cat Fanciers’ Association · 2026-11-21](https://cfa.org/breed/persian/) |
| FL-DSH-01 | care_difficulty / 1 | — | BREED · Manx | UNKNOWN / 미기록 | — |
| FL-DSH-01 | care_time / 1 | — | GROUP · CATS | UNKNOWN / MISSING | — |
| FL-DSH-01 | cat_feeding_setup / 1 | SOURCE_FACT | GROUP · CATS | VERIFIED / VERIFIED | [Cats Protection · 2026-12-01](https://www.cats.org.uk/help-and-advice/caring-for-your-cat/diet/feeding) |
| FL-DSH-01 | environment_vertical / 2 | SOURCE_FACT | GROUP · CATS | VERIFIED / VERIFIED | [Cats Protection · 2026-12-01](https://www.cats.org.uk/help-and-advice/caring-for-your-cat/home-and-environment/indoor-cats) |
| FL-DSH-01 | handwashing / 1 | SOURCE_FACT | GROUP · CATS | VERIFIED / 미기록 | [Centers for Disease Control and Prevention · 2026-11-21](https://www.cdc.gov/healthy-pets/about/) |
| FL-DSH-01 | settling_with_new_people / 2 | SOURCE_FACT | BREED · Manx | VERIFIED / VERIFIED | [The Cat Fanciers’ Association · 2026-11-22](https://cfa.org/breed/manx/) |
| FL-DSH-01 | spinal_risk / 1 | SOURCE_FACT | BREED · Manx | VERIFIED / 미기록 | [Merck Veterinary Manual · 2026-11-21](https://www.merckvetmanual.com/cat-owners/brain-spinal-cord-and-nerve-disorders-of-cats/congenital-and-inherited-disorders-of-the-nervous-system-in-cats) |
| FL-DSH-01 | temperament / 1 | SOURCE_FACT | BREED · Manx | VERIFIED / 미기록 | [The Cat Fanciers’ Association · 2026-11-21](https://cfa.org/breed/manx/) |
| K9-BD-01 | before_adopting / 1 | SOURCE_FACT | BREED · Bulldog | VERIFIED / 미기록 | [PDSA · 2026-11-22](https://www.pdsa.org.uk/pet-help-and-advice/looking-after-your-pet/puppies-dogs/medium-dogs/bulldog) |
| K9-BD-01 | breathing_heat / 1 | SOURCE_FACT | BREED · Bulldog | VERIFIED / 미기록 | [American Kennel Club · 2026-11-21](https://www.akc.org/expert-advice/dog-breeds/bulldog-right-for-you/) · [RSPCA · 2026-11-21](https://www.rspca.org.uk/getinvolved/campaign/borntosuffer) |
| K9-BD-01 | breed_intro / 1 | SOURCE_FACT | BREED · Bulldog | VERIFIED / 미기록 | [American Kennel Club · 2026-11-22](https://www.akc.org/dog-breeds/bulldog/) |
| K9-BD-01 | care_difficulty / 2 | TEAM_DERIVED | BREED · Bulldog | VERIFIED / VERIFIED | [PDSA · 2026-11-22](https://www.pdsa.org.uk/pet-help-and-advice/looking-after-your-pet/puppies-dogs/medium-dogs/bulldog) · [RSPCA · 2026-11-22](https://www.rspca.org.uk/adviceandwelfare/pets/genetics/caring/dogs) · [Merck Veterinary Manual · 2026-11-22](https://www.merckvetmanual.com/multimedia/table/what-is-a-brachycephalic-dog-breed) |
| K9-BD-01 | care_time / 1 | — | GROUP · DOGS | UNKNOWN / MISSING | — |
| K9-BD-01 | coat_and_folds / 1 | SOURCE_FACT | BREED · Bulldog | VERIFIED / 미기록 | [PDSA · 2026-11-22](https://www.pdsa.org.uk/pet-help-and-advice/looking-after-your-pet/puppies-dogs/medium-dogs/bulldog) |
| K9-BD-01 | early_socialization / 1 | SOURCE_FACT | BREED · Bulldog | VERIFIED / 미기록 | [American Kennel Club · 2026-11-22](https://www.akc.org/expert-advice/dog-breeds/bulldog-right-for-you/) |
| K9-BD-01 | exercise / 1 | SOURCE_FACT | BREED · Bulldog | VERIFIED / 미기록 | [American Kennel Club · 2026-11-21](https://www.akc.org/expert-advice/dog-breeds/bulldog-right-for-you/) |
| K9-BD-01 | handwashing / 1 | SOURCE_FACT | GROUP · DOGS | VERIFIED / 미기록 | [Centers for Disease Control and Prevention · 2026-11-21](https://www.cdc.gov/healthy-pets/about/) |
| K9-BD-01 | indoor_climate / 1 | SOURCE_FACT | BREED · Bulldog | VERIFIED / 미기록 | [RSPCA · 2026-11-22](https://www.rspca.org.uk/adviceandwelfare/pets/genetics/caring/dogs) |
| K9-BD-01 | lifespan / 1 | SOURCE_FACT | BREED · Bulldog | VERIFIED / 미기록 | [PDSA · 2026-11-22](https://www.pdsa.org.uk/pet-help-and-advice/looking-after-your-pet/puppies-dogs/medium-dogs/bulldog) |
| K9-BD-01 | routine_vet_care / 1 | SOURCE_FACT | GROUP · 반려견 | VERIFIED / 미기록 | [CDC · 2026-11-22](https://www.cdc.gov/healthy-pets/about/dogs.html) |
| K9-BD-01 | short_muzzle_health / 1 | SOURCE_FACT | BREED · Bulldog | VERIFIED / 미기록 | [Merck Veterinary Manual · 2026-11-22](https://www.merckvetmanual.com/multimedia/table/what-is-a-brachycephalic-dog-breed) |
| K9-BD-01 | steady_exercise / 1 | SOURCE_FACT | BREED · Bulldog | VERIFIED / 미기록 | [RSPCA · 2026-11-22](https://www.rspca.org.uk/adviceandwelfare/pets/genetics/caring/dogs) |
| K9-BD-01 | temperament / 1 | SOURCE_FACT | BREED · Bulldog | VERIFIED / 미기록 | [PDSA · 2026-11-22](https://www.pdsa.org.uk/pet-help-and-advice/looking-after-your-pet/puppies-dogs/medium-dogs/bulldog) |
| K9-CW-01 | care_difficulty / 1 | — | GROUP · DOGS | UNKNOWN / MISSING | — |
| K9-CW-01 | care_time / 1 | — | GROUP · DOGS | UNKNOWN / MISSING | — |
| K9-CW-01 | coat_care / 1 | SOURCE_FACT | BREED · Chihuahua | VERIFIED / 미기록 | [American Kennel Club · 2026-11-22](https://www.akc.org/expert-advice/dog-breeds/chihuahua-right-for-you/) |
| K9-CW-01 | rough_play / 1 | SOURCE_FACT | BREED · Chihuahua | VERIFIED / 미기록 | [American Kennel Club · 2026-11-22](https://www.akc.org/expert-advice/dog-breeds/chihuahua-right-for-you/) |
| K9-CW-01 | routine_vet_care / 1 | SOURCE_FACT | GROUP · 반려견 | VERIFIED / 미기록 | [CDC · 2026-11-22](https://www.cdc.gov/healthy-pets/about/dogs.html) |
| K9-CW-01 | training_positive / 1 | SOURCE_FACT | BREED · Chihuahua | VERIFIED / 미기록 | [American Kennel Club · 2026-11-22](https://www.akc.org/expert-advice/dog-breeds/chihuahua-right-for-you/) |
| K9-DL-01 | care_difficulty / 1 | — | GROUP · DOGS | UNKNOWN / MISSING | — |
| K9-DL-01 | care_time / 1 | — | GROUP · DOGS | UNKNOWN / MISSING | — |
| K9-DL-01 | catalog_identity / 1 | — | GROUP · DOGS | UNKNOWN / 미기록 | — |
| K9-DL-01 | routine_vet_care / 1 | SOURCE_FACT | GROUP · 반려견 | VERIFIED / 미기록 | [CDC · 2026-11-22](https://www.cdc.gov/healthy-pets/about/dogs.html) |
| K9-PO-02 | breed_intro / 1 | SOURCE_FACT | BREED · Poodle | VERIFIED / 미기록 | [American Kennel Club · 2026-11-22](https://www.akc.org/dog-breeds/poodle-standard/) |
| K9-PO-02 | care_difficulty / 1 | — | GROUP · DOGS | UNKNOWN / MISSING | — |
| K9-PO-02 | care_time / 1 | — | GROUP · DOGS | UNKNOWN / MISSING | — |
| K9-PO-02 | routine_vet_care / 1 | SOURCE_FACT | GROUP · 반려견 | VERIFIED / 미기록 | [CDC · 2026-11-22](https://www.cdc.gov/healthy-pets/about/dogs.html) |
| K9-RT-01 | care_difficulty / 1 | — | BREED · Golden Retriever | UNKNOWN / 미기록 | — |
| K9-RT-01 | care_time / 1 | — | GROUP · DOGS | UNKNOWN / MISSING | — |
| K9-RT-01 | coat_care / 1 | SOURCE_FACT | BREED · Golden Retriever | VERIFIED / 미기록 | [American Kennel Club · 2026-11-21](https://www.akc.org/expert-advice/dog-breeds/golden-retriever-right-for-you/) |
| K9-RT-01 | exercise / 1 | SOURCE_FACT | BREED · Golden Retriever | VERIFIED / 미기록 | [American Kennel Club · 2026-11-21](https://www.akc.org/expert-advice/dog-breeds/golden-retriever-right-for-you/) |
| K9-RT-01 | handwashing / 1 | SOURCE_FACT | GROUP · DOGS | VERIFIED / 미기록 | [Centers for Disease Control and Prevention · 2026-11-21](https://www.cdc.gov/healthy-pets/about/) |
| K9-RT-01 | lifespan / 1 | SOURCE_FACT | BREED · Golden Retriever | VERIFIED / 미기록 | [American Kennel Club · 2026-11-21](https://www.akc.org/expert-advice/dog-breeds/golden-retriever-right-for-you/) |
| K9-RT-01 | routine_vet_care / 1 | SOURCE_FACT | GROUP · 반려견 | VERIFIED / 미기록 | [CDC · 2026-11-22](https://www.cdc.gov/healthy-pets/about/dogs.html) |
| K9-RT-02 | care_difficulty / 1 | — | BREED · Labrador Retriever | UNKNOWN / 미기록 | — |
| K9-RT-02 | care_time / 1 | — | GROUP · DOGS | UNKNOWN / MISSING | — |
| K9-RT-02 | coat_care / 1 | SOURCE_FACT | BREED · Labrador Retriever | VERIFIED / 미기록 | [American Kennel Club · 2026-11-21](https://www.akc.org/expert-advice/dog-breeds/labrador-retriever-right-for-you/) |
| K9-RT-02 | exercise / 1 | SOURCE_FACT | BREED · Labrador Retriever | VERIFIED / 미기록 | [American Kennel Club · 2026-11-21](https://www.akc.org/expert-advice/dog-breeds/labrador-retriever-right-for-you/) |
| K9-RT-02 | handwashing / 1 | SOURCE_FACT | GROUP · DOGS | VERIFIED / 미기록 | [Centers for Disease Control and Prevention · 2026-11-21](https://www.cdc.gov/healthy-pets/about/) |
| K9-RT-02 | lifespan / 1 | SOURCE_FACT | BREED · Labrador Retriever | VERIFIED / 미기록 | [American Kennel Club · 2026-11-21](https://www.akc.org/expert-advice/dog-breeds/labrador-retriever-right-for-you/) |
| K9-RT-02 | routine_vet_care / 1 | SOURCE_FACT | GROUP · 반려견 | VERIFIED / 미기록 | [CDC · 2026-11-22](https://www.cdc.gov/healthy-pets/about/dogs.html) |
| RP-LI-02 | care_difficulty / 1 | — | GROUP · REPTILES | UNKNOWN / MISSING | — |
| RP-LI-02 | care_time / 1 | — | GROUP · REPTILES | UNKNOWN / MISSING | — |
| RP-LI-02 | catalog_identity / 1 | — | GROUP · REPTILES | UNKNOWN / 미기록 | — |
| RP-LI-02 | environment_reptile / 2 | SOURCE_FACT | GROUP · 파충류 공통 원칙 | VERIFIED / VERIFIED | [Merck Veterinary Manual · 2026-12-01](https://www.merckvetmanual.com/management-and-nutrition/nutrition-exotic-and-zoo-animals/nutrition-in-reptiles) |
| RP-LI-02 | reptile_hygiene / 1 | SOURCE_FACT | GROUP · 반려 파충류 | VERIFIED / 미기록 | [CDC · 2026-11-22](https://www.cdc.gov/healthy-pets/about/reptiles-and-amphibians.html) |
| RP-SN-01 | care_difficulty / 2 | TEAM_DERIVED | GROUP · 방울뱀류 | VERIFIED / VERIFIED | [CDC / NIOSH · 2026-11-22](https://www.cdc.gov/niosh/outdoor-workers/about/venomous-snakes.html) |
| RP-SN-01 | care_time / 1 | — | GROUP · REPTILES | UNKNOWN / MISSING | — |
| RP-SN-01 | catalog_identity / 1 | — | GROUP · REPTILES | UNKNOWN / 미기록 | — |
| RP-SN-01 | venomous_snake / 2 | SOURCE_FACT | GROUP · 방울뱀류 | VERIFIED / VERIFIED | [CDC / NIOSH · 2026-11-22](https://www.cdc.gov/niosh/outdoor-workers/about/venomous-snakes.html) |

## 분류별 기준 집계와 SQL 검증

아래 집계는 기존 DB 저장 상태 기준이다. 독립 검증 판정과 구분한다. 돌봄 시간에 직접 적용할 수 있는 검증값은 0건이다.

| 카테고리 | 상품 | 내용 등록 | PARTIAL 표시 | UNKNOWN | 출처 없는 최신 사실 | 새 사실 / 개정 |
|---|---:|---:|---:|---:|---:|---:|
| DOGS | 6 | 31 | 0 | 12 | 12 | 5 / 2 |
| CATS | 2 | 13 | 0 | 4 | 4 | 0 / 0 |
| FISH | 4 | 14 | 0 | 10 | 10 | 0 / 0 |
| BIRDS | 2 | 10 | 0 | 6 | 6 | 0 / 0 |
| REPTILES | 2 | 4 | 0 | 5 | 5 | 0 / 0 |

SQL은 신규 사실 5건, 기존 사실 개정 2건 및 돌봄 시간 미확인 사유 16건을 제안한다. 다른 동물군의 추가 사실은 위 상품별 계획에 조사 또는 보류로 남겼다. 이 단계에서 해당 동물군의 출처를 전수 재검증한 것은 아니다.

- 푸들 공통 범위는 AKC 품종 표준의 품종·모질 설명으로 확인했다. 손질은 PDSA의 모질별 지침, 운동과 놀이는 RSPCA의 반려견 공통 지침을 함께 연결했다. [AKC 푸들 표준](https://cdn.akc.org/Poodle.pdf) · [PDSA 털 관리](https://www.pdsa.org.uk/pet-help-and-advice/looking-after-your-pet/all-pets/grooming-pets) · [RSPCA 반려견 돌봄](https://www.rspca.org.uk/adviceandwelfare/pets/dogs)
- 치와와 운동과 두 리트리버의 빗질은 각 품종 PDSA 안내의 해당 절에 근거한다. 빗질 빈도는 돌봄 총시간과 별도다. [치와와](https://www.pdsa.org.uk/pet-help-and-advice/looking-after-your-pet/puppies-dogs/small-dogs/chihuahua) · [골든 리트리버](https://www.pdsa.org.uk/pet-help-and-advice/looking-after-your-pet/puppies-dogs/large-dogs/golden-retriever) · [래브라도 리트리버](https://www.pdsa.org.uk/pet-help-and-advice/looking-after-your-pet/puppies-dogs/large-dogs/labrador-retriever)

HSQLDB 2.7.4 복사본에 SQL을 한 트랜잭션으로 적용했다. 변경 38행, 상품 16개 유지, 사실 115→122, 출처 38→44, 연결 82→91을 확인했다. 재실행에서 변경 0건이며 DB 종료 후 재개방에서도 같은 집계를 확인했다. 새 데이터에 대한 JSP 렌더링과 Maven 빌드는 실행하지 않았다.
