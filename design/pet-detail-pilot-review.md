# JPetStore6 동물 상세정보 시범 데이터 검토

확인일은 **2026-11-21(한국 시간)**이다. 기존 카탈로그의 상품 ID·상품명·카테고리를 대조하고, AKC와 CFA에서 같은 품종명을 확인한 개 품종 3개와 고양이 품종 2개를 선정했다. 아래 품종 정보는 카탈로그 분류이며, 개별 판매 품목의 혈통이나 건강을 증명하는 기록은 아니다. [기존 상품 목록](../src/main/resources/database/jpetstore-hsqldb-dataload.sql#L40-L55)

## 상품과 품종 매핑

| PRODUCT ID | 기존 상품명 | 동물군 | 학명 | 자료의 품종명 |
|---|---|---|---|---|
| `K9-BD-01` | Bulldog | 개 (`DOGS`) | *Canis familiaris* | [Bulldog](https://www.akc.org/expert-advice/dog-breeds/bulldog-right-for-you/) |
| `K9-RT-01` | Golden Retriever | 개 (`DOGS`) | *Canis familiaris* | [Golden Retriever](https://www.akc.org/expert-advice/dog-breeds/golden-retriever-right-for-you/) |
| `K9-RT-02` | Labrador Retriever | 개 (`DOGS`) | *Canis familiaris* | [Labrador Retriever](https://www.akc.org/expert-advice/dog-breeds/labrador-retriever-right-for-you/) |
| `FL-DSH-01` | Manx | 고양이 (`CATS`) | *Felis catus* | [Manx](https://cfa.org/breed/manx/) |
| `FL-DLH-02` | Persian | 고양이 (`CATS`) | *Felis catus* | [Persian](https://cfa.org/breed/persian/) |

개 학명은 ITIS의 종 수준 표기인 *Canis familiaris*를 사용했다. ITIS는 *Canis lupus familiaris*를 이명의 하나로 제시한다. 고양이의 학명은 *Felis catus*이다. [ITIS 개](https://www.itis.gov/servlet/SingleRpt/SingleRpt?print_version=PRT&search_topic=TSN&search_value=183815&source=to_print) · [NCBI PubChem 고양이](https://pubchem.ncbi.nlm.nih.gov/taxonomy/9685)

## 검증 완료 및 확인 필요

품종별 검증 사실 12건과 동물군 수준 위생 사실 5건을 적재한다. 확인 완료 행은 해당 사실과 연결한 출처 레코드의 URL 및 `checked_on`을 가진다. 관리 난이도 5건은 `UNKNOWN`으로 적재하며, 평가 요약과 출처 연결은 비워 둔다.

| PRODUCT ID | 사실 | 범위 | 상태 | 요약 및 근거 |
|---|---|---|---|---|
| `K9-BD-01` | 운동 | 품종 · Bulldog | 검증 완료 | 짧은 산책을 중심으로 무리하지 않는 운동을 한다. [American Kennel Club](https://www.akc.org/expert-advice/dog-breeds/bulldog-right-for-you/) |
| `K9-BD-01` | 호흡과 더위 | 품종 · Bulldog | 검증 완료 | 짧은 주둥이와 관련된 호흡 및 체온 조절 문제가 생길 수 있다. 더운 환경에서는 특히 주의가 필요하다. [American Kennel Club](https://www.akc.org/expert-advice/dog-breeds/bulldog-right-for-you/) · [RSPCA](https://www.rspca.org.uk/getinvolved/campaign/borntosuffer) |
| `K9-BD-01` | 손 위생 | 동물군 · 개 | 검증 완료 | 동물과 접촉하거나 먹이와 배설물을 처리한 뒤에는 흐르는 물과 비누로 손을 씻는다. [Centers for Disease Control and Prevention](https://www.cdc.gov/healthy-pets/about/) |
| `K9-BD-01` | 관리 난이도 | 품종 · Bulldog | 확인 필요 | 팀 분류 기준과 품종별 평가 미확정. |
| `K9-RT-01` | 운동 | 품종 · Golden Retriever | 검증 완료 | 매일 신체 활동과 놀이 시간을 마련한다. [American Kennel Club](https://www.akc.org/expert-advice/dog-breeds/golden-retriever-right-for-you/) |
| `K9-RT-01` | 털 관리 | 품종 · Golden Retriever | 검증 완료 | 정기적으로 빗질하고 털이 많이 빠지는 시기에는 빗질 횟수를 늘린다. [American Kennel Club](https://www.akc.org/expert-advice/dog-breeds/golden-retriever-right-for-you/) |
| `K9-RT-01` | 수명 | 품종 · Golden Retriever | 검증 완료 | AKC가 소개하는 일반적인 수명 범위는 10~12년이다. [American Kennel Club](https://www.akc.org/expert-advice/dog-breeds/golden-retriever-right-for-you/) |
| `K9-RT-01` | 손 위생 | 동물군 · 개 | 검증 완료 | 동물과 접촉하거나 먹이와 배설물을 처리한 뒤에는 흐르는 물과 비누로 손을 씻는다. [Centers for Disease Control and Prevention](https://www.cdc.gov/healthy-pets/about/) |
| `K9-RT-01` | 관리 난이도 | 품종 · Golden Retriever | 확인 필요 | 팀 분류 기준과 품종별 평가 미확정. |
| `K9-RT-02` | 운동 | 품종 · Labrador Retriever | 검증 완료 | 매일 운동할 기회를 마련한다. [American Kennel Club](https://www.akc.org/expert-advice/dog-breeds/labrador-retriever-right-for-you/) |
| `K9-RT-02` | 털 관리 | 품종 · Labrador Retriever | 검증 완료 | 촘촘한 이중모에서 털이 빠지므로 꾸준히 빗질한다. [American Kennel Club](https://www.akc.org/expert-advice/dog-breeds/labrador-retriever-right-for-you/) |
| `K9-RT-02` | 수명 | 품종 · Labrador Retriever | 검증 완료 | AKC가 제시한 기대 수명은 11~13년이다. [American Kennel Club](https://www.akc.org/expert-advice/dog-breeds/labrador-retriever-right-for-you/) |
| `K9-RT-02` | 손 위생 | 동물군 · 개 | 검증 완료 | 동물과 접촉하거나 먹이와 배설물을 처리한 뒤에는 흐르는 물과 비누로 손을 씻는다. [Centers for Disease Control and Prevention](https://www.cdc.gov/healthy-pets/about/) |
| `K9-RT-02` | 관리 난이도 | 품종 · Labrador Retriever | 확인 필요 | 팀 분류 기준과 품종별 평가 미확정. |
| `FL-DSH-01` | 성향 | 품종 · Manx | 검증 완료 | 사람과 함께 노는 데 관심을 보이는 품종으로, 물건을 가져오는 놀이 같은 상호작용을 즐기는 경향이 있다. [The Cat Fanciers’ Association](https://cfa.org/breed/manx/) |
| `FL-DSH-01` | 척추 건강 | 품종 · Manx | 검증 완료 | 맨크스에서 잠재성 척추 이분증이 보고된다. 이 질환이 있는 개체는 배뇨·배변 조절이나 뒷다리 기능에 문제가 생길 수 있다. [Merck Veterinary Manual](https://www.merckvetmanual.com/cat-owners/brain-spinal-cord-and-nerve-disorders-of-cats/congenital-and-inherited-disorders-of-the-nervous-system-in-cats) |
| `FL-DSH-01` | 손 위생 | 동물군 · 고양이 | 검증 완료 | 동물과 접촉하거나 먹이와 배설물을 처리한 뒤에는 흐르는 물과 비누로 손을 씻는다. [Centers for Disease Control and Prevention](https://www.cdc.gov/healthy-pets/about/) |
| `FL-DSH-01` | 관리 난이도 | 품종 · Manx | 확인 필요 | 팀 분류 기준과 품종별 평가 미확정. |
| `FL-DLH-02` | 성향 | 품종 · Persian | 검증 완료 | CFA는 비교적 차분하고 안정된 성향의 품종으로 소개한다. [The Cat Fanciers’ Association](https://cfa.org/breed/persian/) |
| `FL-DLH-02` | 털 관리 | 품종 · Persian | 검증 완료 | 털이 뭉치거나 엉키는 것을 줄이려면 정기적인 빗질이 필요하다. [The Cat Fanciers’ Association](https://cfa.org/breed/persian/) |
| `FL-DLH-02` | 손 위생 | 동물군 · 고양이 | 검증 완료 | 동물과 접촉하거나 먹이와 배설물을 처리한 뒤에는 흐르는 물과 비누로 손을 씻는다. [Centers for Disease Control and Prevention](https://www.cdc.gov/healthy-pets/about/) |
| `FL-DLH-02` | 관리 난이도 | 품종 · Persian | 확인 필요 | 팀 분류 기준과 품종별 평가 미확정. |

- 불도그·맨크스·페르시안의 수명과 전체 품종의 구체적인 사육공간 수치는 이번 적재에서 보류했다. 출처에 근거한 운동 설명은 정성적인 요약이며 공식 활동량 점수는 입력하지 않았다.
- `FI-SW-02` Tiger Shark와 `RP-SN-01` Rattlesnake는 일반 반려동물 추천 검토 대상에서 보류한다. FishBase 종 페이지 본문 접근은 403으로 제한되었으며, 이름 대응은 Smithsonian의 어종 자료로 교차 확인했다. 가정 사육 적합성은 확인 필요다. Rattlesnake는 종이 특정되지 않은 상품명이며, CDC의 야생동물 안내는 독사 가능성이 있을 때 전문가에게 연락하도록 안내한다. 두 상품은 이번 시범 SQL에 포함하지 않았다. [FishBase Tiger shark](https://www.fishbase.org/summary/Galeocerdo_cuvier.html) · [Smithsonian Tiger Shark](https://biogeodb.stri.si.edu/sftep/en/thefishes/species/103) · [CDC 야생동물 안전](https://www.cdc.gov/healthy-pets/about/wildlife.html)
- 나머지 상품은 5개 시범 범위 밖이다. 특히 Angelfish는 카탈로그의 통칭과 설명만으로 종을 지정하지 않았다.

## 자료 이용 제한

| 기관 | 검토 결과 |
|---|---|
| AKC | 원문, 사진, 로고의 복제·저장·배포에 제한이 있다. [AKC 이용약관](https://www.akc.org/terms-of-use/) |
| CFA | 본문과 사진 등은 CFA 또는 다른 권리자에게 귀속되며, 복제에는 서면 허가가 필요하다. [CFA 이용약관](https://cfa.org/terms-of-use/) |
| Merck Veterinary Manual | 사이트에서 원자료 재사용 허가 요청 절차를 제공한다. [Merck 재사용 허가](https://www.merckvetmanual.com/resourcespages/permissions) |
| RSPCA | 지정된 교육용 자료의 예외에도 조건이 있다. 일반적인 웹 게시나 자료 편입에는 권리자 허가 여부를 확인해야 한다. [RSPCA 저작권 및 상표](https://www.rspca.org.uk/utilities/termsandconditions/copyrightandtrademarks) |
| CDC | 공개영역 자료 이용 시 출처와 기관의 보증을 뜻하지 않는다는 표시가 필요하다. 제3자 자료와 사진은 개별 조건을 확인한다. [CDC 자료 이용 정책](https://www.cdc.gov/other/agencymaterials.html) |
| FishBase | 비상업적 데이터 이용에는 출처 표시와 원본 링크가 요구된다. 사진과 도판은 개별 권리 표시를 따르며, 이번 SQL에 FishBase 자료는 적재하지 않았다. [FishBase 저작권 정책](https://www.fishbase.org/Search.php) |

시범 데이터에는 독자적으로 작성한 한국어 사실 요약, 문서 제목과 링크만 포함했다. 원문 문단·사진·로고·PDF는 저장하지 않았다. CDC 자료 참조는 CDC나 미국 정부가 이 프로젝트를 보증한다는 의미가 아니다. 공개 화면이나 외부 AI 전송에 적용하기 전에는 링크, 출처 표시, 공개 범위와 각 기관 이용 조건을 팀에서 재검토한다.

## SQL 적용과 검토

[스키마 SQL](../src/main/resources/database/pet-detail-schema.sql)과 [시범 데이터 SQL](../src/main/resources/database/pet-detail-pilot-seed.sql)은 파일 DB의 동물 상세정보 마이그레이션에서 사용한다. 별도 검토 시에는 격리 DB에서 스키마 적용 후, 시범 데이터 SQL을 UTF-8로 읽어 단일 트랜잭션으로 실행한다. 기존 상품 ID·카테고리·상품명이 일치할 때만 프로필과 사실을 적재한다. 상품 ID, 출처 URL·개정, 사실 키·개정, 연결 키를 각각 확인하고 이미 존재하는 행은 갱신하지 않는다. 내용이나 출처를 바꾸는 후속 검토는 새 개정 번호로 관리한다. 상품별 최신 개정은 [검토용 SELECT](pet-detail-select.sql)에 상품 ID를 바인딩해 조회할 수 있다.
