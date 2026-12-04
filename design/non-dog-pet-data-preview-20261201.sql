--
--    Copyright 2010-2026 the original author or authors.
--
--    Licensed under the Apache License, Version 2.0 (the "License");
--    you may not use this file except in compliance with the License.
--    You may obtain a copy of the License at
--
--       https://www.apache.org/licenses/LICENSE-2.0
--
--    Unless required by applicable law or agreed to in writing, software
--    distributed under the License is distributed on an "AS IS" BASIS,
--    WITHOUT WARRANTIES OR CONDITIONS OF ANY KIND, either express or implied.
--    See the License for the specific language governing permissions and
--    limitations under the License.
--

-- JPetStore6 HSQLDB 2.7.4 non-DOGS preview, 2026-12-01.
-- Run as one JDBC transaction with autoCommit=false. On error, roll back.
-- Requires existing pet-care metadata migration. No DDL or DELETE.
-- Stable fact keys and unique URL/revision pairs make this version idempotent.
-- Apply to development DB only after preview approval and a fresh backup.

-- cp: PROFESSIONAL, stored as SECONDARY for existing UI and DB compatibility.
INSERT INTO source_reference (original_url, revision_no, institution_name, document_title, checked_on, reuse_terms, source_type)
SELECT 'https://www.cats.org.uk/help-and-advice/caring-for-your-cat/home-and-environment/indoor-cats', 1, 'Cats Protection', 'Our guide to indoor cats', DATE '2026-12-01',
       '한국어 사실 요약과 출처 링크만 사용. 원문·표·이미지 재배포 권리는 별도 확인.', 'SECONDARY'
FROM (VALUES (1)) AS seed(n)
WHERE NOT EXISTS (SELECT 1 FROM source_reference WHERE original_url = 'https://www.cats.org.uk/help-and-advice/caring-for-your-cat/home-and-environment/indoor-cats');

-- feed: PROFESSIONAL, stored as SECONDARY for existing UI and DB compatibility.
INSERT INTO source_reference (original_url, revision_no, institution_name, document_title, checked_on, reuse_terms, source_type)
SELECT 'https://www.cats.org.uk/help-and-advice/caring-for-your-cat/diet/feeding', 1, 'Cats Protection', 'Feeding your cat', DATE '2026-12-01',
       '한국어 사실 요약과 출처 링크만 사용. 원문·표·이미지 재배포 권리는 별도 확인.', 'SECONDARY'
FROM (VALUES (1)) AS seed(n)
WHERE NOT EXISTS (SELECT 1 FROM source_reference WHERE original_url = 'https://www.cats.org.uk/help-and-advice/caring-for-your-cat/diet/feeding');

-- manx: PROFESSIONAL, stored as SECONDARY for existing UI and DB compatibility.
INSERT INTO source_reference (original_url, revision_no, institution_name, document_title, checked_on, reuse_terms, source_type)
SELECT 'https://cfa.org/breed/manx/', 1, 'The Cat Fanciers'' Association', 'Manx', DATE '2026-12-01',
       '한국어 사실 요약과 출처 링크만 사용. 원문·표·이미지 재배포 권리는 별도 확인.', 'SECONDARY'
FROM (VALUES (1)) AS seed(n)
WHERE NOT EXISTS (SELECT 1 FROM source_reference WHERE original_url = 'https://cfa.org/breed/manx/');

-- persian: PROFESSIONAL, stored as SECONDARY for existing UI and DB compatibility.
INSERT INTO source_reference (original_url, revision_no, institution_name, document_title, checked_on, reuse_terms, source_type)
SELECT 'https://cfa.org/breeds/page/3/', 1, 'The Cat Fanciers'' Association', 'CFA Recognized Breeds', DATE '2026-12-01',
       '한국어 사실 요약과 출처 링크만 사용. 원문·표·이미지 재배포 권리는 별도 확인.', 'SECONDARY'
FROM (VALUES (1)) AS seed(n)
WHERE NOT EXISTS (SELECT 1 FROM source_reference WHERE original_url = 'https://cfa.org/breeds/page/3/');

-- pond: SPECIALIST_GUIDE, stored as SECONDARY for existing UI and DB compatibility.
INSERT INTO source_reference (original_url, revision_no, institution_name, document_title, checked_on, reuse_terms, source_type)
SELECT 'https://ornamentalfish.org/what-we-do/advice-information/care-sheets/caresheets-coldwater-fish/how-to-look-after-pond-fish/', 1, 'OATA', 'How to look after pond fish', DATE '2026-12-01',
       '한국어 사실 요약과 출처 링크만 사용. 원문·표·이미지 재배포 권리는 별도 확인.', 'SECONDARY'
FROM (VALUES (1)) AS seed(n)
WHERE NOT EXISTS (SELECT 1 FROM source_reference WHERE original_url = 'https://ornamentalfish.org/what-we-do/advice-information/care-sheets/caresheets-coldwater-fish/how-to-look-after-pond-fish/');

-- gold: SPECIALIST_GUIDE, stored as SECONDARY for existing UI and DB compatibility.
INSERT INTO source_reference (original_url, revision_no, institution_name, document_title, checked_on, reuse_terms, source_type)
SELECT 'https://ornamentalfish.org/what-we-do/advice-information/care-sheets/caresheets-coldwater-fish/how-to-look-after-goldfish-in-an-aquarium-fishtank/', 1, 'OATA', 'How to look after goldfish in an aquarium', DATE '2026-12-01',
       '한국어 사실 요약과 출처 링크만 사용. 원문·표·이미지 재배포 권리는 별도 확인.', 'SECONDARY'
FROM (VALUES (1)) AS seed(n)
WHERE NOT EXISTS (SELECT 1 FROM source_reference WHERE original_url = 'https://ornamentalfish.org/what-we-do/advice-information/care-sheets/caresheets-coldwater-fish/how-to-look-after-goldfish-in-an-aquarium-fishtank/');

-- fishbase: OFFICIAL, stored as OFFICIAL for existing UI and DB compatibility.
INSERT INTO source_reference (original_url, revision_no, institution_name, document_title, checked_on, reuse_terms, source_type)
SELECT 'https://www.fishbase.se/FieldGuide/FieldGuideSummary.php?c_code=036&genusname=Carassius&speciesname=auratus', 1, 'FishBase', 'Carassius auratus', DATE '2026-12-01',
       '한국어 사실 요약과 출처 링크만 사용. 원문·표·이미지 재배포 권리는 별도 확인.', 'OFFICIAL'
FROM (VALUES (1)) AS seed(n)
WHERE NOT EXISTS (SELECT 1 FROM source_reference WHERE original_url = 'https://www.fishbase.se/FieldGuide/FieldGuideSummary.php?c_code=036&genusname=Carassius&speciesname=auratus');

-- angel: SPECIALIST_GUIDE, stored as SECONDARY for existing UI and DB compatibility.
INSERT INTO source_reference (original_url, revision_no, institution_name, document_title, checked_on, reuse_terms, source_type)
SELECT 'https://ornamentalfish.org/what-we-do/advice-information/care-sheets/caresheets-marine-fish/how-to-look-after-angelfish/', 1, 'OATA', 'How to look after angelfish', DATE '2026-12-01',
       '한국어 사실 요약과 출처 링크만 사용. 원문·표·이미지 재배포 권리는 별도 확인.', 'SECONDARY'
FROM (VALUES (1)) AS seed(n)
WHERE NOT EXISTS (SELECT 1 FROM source_reference WHERE original_url = 'https://ornamentalfish.org/what-we-do/advice-information/care-sheets/caresheets-marine-fish/how-to-look-after-angelfish/');

-- shark: OFFICIAL, stored as OFFICIAL for existing UI and DB compatibility.
INSERT INTO source_reference (original_url, revision_no, institution_name, document_title, checked_on, reuse_terms, source_type)
SELECT 'https://biogeodb.stri.si.edu/sftep/en/thefishes/species/103', 1, 'Smithsonian Tropical Research Institute', 'Shorefishes of the Eastern Pacific – Galeocerdo cuvier', DATE '2026-12-01',
       '한국어 사실 요약과 출처 링크만 사용. 원문·표·이미지 재배포 권리는 별도 확인.', 'OFFICIAL'
FROM (VALUES (1)) AS seed(n)
WHERE NOT EXISTS (SELECT 1 FROM source_reference WHERE original_url = 'https://biogeodb.stri.si.edu/sftep/en/thefishes/species/103');

-- aav: PROFESSIONAL, stored as SECONDARY for existing UI and DB compatibility.
INSERT INTO source_reference (original_url, revision_no, institution_name, document_title, checked_on, reuse_terms, source_type)
SELECT 'https://www.aav.org/resource/resmgr/pdf_2019/AAV_Basic-Care-for-Companion.pdf', 1, 'Association of Avian Veterinarians', 'Basic Care for Companion Birds', DATE '2026-12-01',
       '한국어 사실 요약과 출처 링크만 사용. 원문·표·이미지 재배포 권리는 별도 확인.', 'SECONDARY'
FROM (VALUES (1)) AS seed(n)
WHERE NOT EXISTS (SELECT 1 FROM source_reference WHERE original_url = 'https://www.aav.org/resource/resmgr/pdf_2019/AAV_Basic-Care-for-Companion.pdf');

-- bird: PROFESSIONAL, stored as SECONDARY for existing UI and DB compatibility.
INSERT INTO source_reference (original_url, revision_no, institution_name, document_title, checked_on, reuse_terms, source_type)
SELECT 'https://www.merckvetmanual.com/exotic-and-laboratory-animals/pet-birds/overview-of-pet-birds', 1, 'Merck Veterinary Manual', 'Overview of Pet Birds', DATE '2026-12-01',
       '한국어 사실 요약과 출처 링크만 사용. 원문·표·이미지 재배포 권리는 별도 확인.', 'SECONDARY'
FROM (VALUES (1)) AS seed(n)
WHERE NOT EXISTS (SELECT 1 FROM source_reference WHERE original_url = 'https://www.merckvetmanual.com/exotic-and-laboratory-animals/pet-birds/overview-of-pet-birds');

-- amazon: PROFESSIONAL, stored as SECONDARY for existing UI and DB compatibility.
INSERT INTO source_reference (original_url, revision_no, institution_name, document_title, checked_on, reuse_terms, source_type)
SELECT 'https://www.merckvetmanual.com/bird-owners/choosing-and-taking-care-of-a-pet-bird/choosing-a-pet-bird', 1, 'Merck Veterinary Manual', 'Choosing a Pet Bird', DATE '2026-12-01',
       '한국어 사실 요약과 출처 링크만 사용. 원문·표·이미지 재배포 권리는 별도 확인.', 'SECONDARY'
FROM (VALUES (1)) AS seed(n)
WHERE NOT EXISTS (SELECT 1 FROM source_reference WHERE original_url = 'https://www.merckvetmanual.com/bird-owners/choosing-and-taking-care-of-a-pet-bird/choosing-a-pet-bird');

-- reptile: PROFESSIONAL, stored as SECONDARY for existing UI and DB compatibility.
INSERT INTO source_reference (original_url, revision_no, institution_name, document_title, checked_on, reuse_terms, source_type)
SELECT 'https://www.merckvetmanual.com/management-and-nutrition/nutrition-exotic-and-zoo-animals/nutrition-in-reptiles', 1, 'Merck Veterinary Manual', 'Nutrition in Reptiles', DATE '2026-12-01',
       '한국어 사실 요약과 출처 링크만 사용. 원문·표·이미지 재배포 권리는 별도 확인.', 'SECONDARY'
FROM (VALUES (1)) AS seed(n)
WHERE NOT EXISTS (SELECT 1 FROM source_reference WHERE original_url = 'https://www.merckvetmanual.com/management-and-nutrition/nutrition-exotic-and-zoo-animals/nutrition-in-reptiles');

-- snake: OFFICIAL, stored as OFFICIAL for existing UI and DB compatibility.
INSERT INTO source_reference (original_url, revision_no, institution_name, document_title, checked_on, reuse_terms, source_type)
SELECT 'https://www.cdc.gov/niosh/outdoor-workers/about/venomous-snakes.html', 1, 'CDC / NIOSH', 'Venomous Snakes at Work', DATE '2026-12-01',
       '한국어 사실 요약과 출처 링크만 사용. 원문·표·이미지 재배포 권리는 별도 확인.', 'OFFICIAL'
FROM (VALUES (1)) AS seed(n)
WHERE NOT EXISTS (SELECT 1 FROM source_reference WHERE original_url = 'https://www.cdc.gov/niosh/outdoor-workers/about/venomous-snakes.html');

INSERT INTO pet_fact (product_id, fact_key, revision_no, fact_type, scope_level, scope_subject,
                      verification_status, evidence_status, value_origin, summary_text)
SELECT p.productid, 'environment_vertical', 2, 'HUSBANDRY', 'GROUP', 'CATS', 'VERIFIED', 'VERIFIED', 'SOURCE_FACT', '실내에서는 높은 쉼터, 숨을 자리, 스크래처를 마련하고 놀이와 먹이 퍼즐을 제공한다.'
FROM product p JOIN pet_profile profile ON profile.product_id = p.productid
WHERE p.productid = 'FL-DLH-02' AND p.category IN ('CATS', 'FISH', 'BIRDS', 'REPTILES')
  AND (SELECT MAX(pf.revision_no) FROM pet_fact pf WHERE pf.product_id = p.productid AND pf.fact_key = 'environment_vertical') = 1;
INSERT INTO pet_fact_source (fact_id, source_id)
SELECT f.fact_id, s.source_id FROM pet_fact f CROSS JOIN source_reference s
WHERE f.product_id = 'FL-DLH-02' AND fact_key = 'environment_vertical' AND revision_no = 2 AND f.summary_text = '실내에서는 높은 쉼터, 숨을 자리, 스크래처를 마련하고 놀이와 먹이 퍼즐을 제공한다.'
  AND s.original_url = 'https://www.cats.org.uk/help-and-advice/caring-for-your-cat/home-and-environment/indoor-cats'
  AND s.revision_no = (SELECT MAX(sr.revision_no) FROM source_reference sr WHERE sr.original_url = s.original_url)
  AND NOT EXISTS (SELECT 1 FROM pet_fact_source x WHERE x.fact_id = f.fact_id AND x.source_id = s.source_id);

INSERT INTO pet_fact (product_id, fact_key, revision_no, fact_type, scope_level, scope_subject,
                      verification_status, evidence_status, value_origin, summary_text)
SELECT p.productid, 'cat_feeding_setup', 1, 'HUSBANDRY', 'GROUP', 'CATS', 'VERIFIED', 'VERIFIED', 'SOURCE_FACT', '먹이그릇과 물그릇은 떨어뜨려 놓고, 먹이 보상을 줄 때에는 놀이와 관심도 활용할 수 있다.'
FROM product p JOIN pet_profile profile ON profile.product_id = p.productid
WHERE p.productid = 'FL-DLH-02' AND p.category IN ('CATS', 'FISH', 'BIRDS', 'REPTILES')
  AND NOT EXISTS (SELECT 1 FROM pet_fact WHERE product_id = 'FL-DLH-02' AND fact_key = 'cat_feeding_setup' AND revision_no = 1);
INSERT INTO pet_fact_source (fact_id, source_id)
SELECT f.fact_id, s.source_id FROM pet_fact f CROSS JOIN source_reference s
WHERE f.product_id = 'FL-DLH-02' AND fact_key = 'cat_feeding_setup' AND revision_no = 1 AND f.summary_text = '먹이그릇과 물그릇은 떨어뜨려 놓고, 먹이 보상을 줄 때에는 놀이와 관심도 활용할 수 있다.'
  AND s.original_url = 'https://www.cats.org.uk/help-and-advice/caring-for-your-cat/diet/feeding'
  AND s.revision_no = (SELECT MAX(sr.revision_no) FROM source_reference sr WHERE sr.original_url = s.original_url)
  AND NOT EXISTS (SELECT 1 FROM pet_fact_source x WHERE x.fact_id = f.fact_id AND x.source_id = s.source_id);

INSERT INTO pet_fact (product_id, fact_key, revision_no, fact_type, scope_level, scope_subject,
                      verification_status, evidence_status, value_origin, summary_text)
SELECT p.productid, 'environment_vertical', 2, 'HUSBANDRY', 'GROUP', 'CATS', 'VERIFIED', 'VERIFIED', 'SOURCE_FACT', '실내에서는 높은 쉼터, 숨을 자리, 스크래처를 마련하고 놀이와 먹이 퍼즐을 제공한다.'
FROM product p JOIN pet_profile profile ON profile.product_id = p.productid
WHERE p.productid = 'FL-DSH-01' AND p.category IN ('CATS', 'FISH', 'BIRDS', 'REPTILES')
  AND (SELECT MAX(pf.revision_no) FROM pet_fact pf WHERE pf.product_id = p.productid AND pf.fact_key = 'environment_vertical') = 1;
INSERT INTO pet_fact_source (fact_id, source_id)
SELECT f.fact_id, s.source_id FROM pet_fact f CROSS JOIN source_reference s
WHERE f.product_id = 'FL-DSH-01' AND fact_key = 'environment_vertical' AND revision_no = 2 AND f.summary_text = '실내에서는 높은 쉼터, 숨을 자리, 스크래처를 마련하고 놀이와 먹이 퍼즐을 제공한다.'
  AND s.original_url = 'https://www.cats.org.uk/help-and-advice/caring-for-your-cat/home-and-environment/indoor-cats'
  AND s.revision_no = (SELECT MAX(sr.revision_no) FROM source_reference sr WHERE sr.original_url = s.original_url)
  AND NOT EXISTS (SELECT 1 FROM pet_fact_source x WHERE x.fact_id = f.fact_id AND x.source_id = s.source_id);

INSERT INTO pet_fact (product_id, fact_key, revision_no, fact_type, scope_level, scope_subject,
                      verification_status, evidence_status, value_origin, summary_text)
SELECT p.productid, 'cat_feeding_setup', 1, 'HUSBANDRY', 'GROUP', 'CATS', 'VERIFIED', 'VERIFIED', 'SOURCE_FACT', '먹이그릇과 물그릇은 떨어뜨려 놓고, 먹이 보상을 줄 때에는 놀이와 관심도 활용할 수 있다.'
FROM product p JOIN pet_profile profile ON profile.product_id = p.productid
WHERE p.productid = 'FL-DSH-01' AND p.category IN ('CATS', 'FISH', 'BIRDS', 'REPTILES')
  AND NOT EXISTS (SELECT 1 FROM pet_fact WHERE product_id = 'FL-DSH-01' AND fact_key = 'cat_feeding_setup' AND revision_no = 1);
INSERT INTO pet_fact_source (fact_id, source_id)
SELECT f.fact_id, s.source_id FROM pet_fact f CROSS JOIN source_reference s
WHERE f.product_id = 'FL-DSH-01' AND fact_key = 'cat_feeding_setup' AND revision_no = 1 AND f.summary_text = '먹이그릇과 물그릇은 떨어뜨려 놓고, 먹이 보상을 줄 때에는 놀이와 관심도 활용할 수 있다.'
  AND s.original_url = 'https://www.cats.org.uk/help-and-advice/caring-for-your-cat/diet/feeding'
  AND s.revision_no = (SELECT MAX(sr.revision_no) FROM source_reference sr WHERE sr.original_url = s.original_url)
  AND NOT EXISTS (SELECT 1 FROM pet_fact_source x WHERE x.fact_id = f.fact_id AND x.source_id = s.source_id);

INSERT INTO pet_fact (product_id, fact_key, revision_no, fact_type, scope_level, scope_subject,
                      verification_status, evidence_status, value_origin, summary_text)
SELECT p.productid, 'settling_with_new_people', 2, 'TEMPERAMENT', 'BREED', 'Manx', 'VERIFIED', 'VERIFIED', 'SOURCE_FACT', 'CFA는 맹크스가 가족 중 한두 사람과 특히 강한 유대를 맺고 낯선 사람에게 적응하는 데 시간이 걸릴 수 있다고 설명한다.'
FROM product p JOIN pet_profile profile ON profile.product_id = p.productid
WHERE p.productid = 'FL-DSH-01' AND p.category IN ('CATS', 'FISH', 'BIRDS', 'REPTILES')
  AND (SELECT MAX(pf.revision_no) FROM pet_fact pf WHERE pf.product_id = p.productid AND pf.fact_key = 'settling_with_new_people') = 1;
INSERT INTO pet_fact_source (fact_id, source_id)
SELECT f.fact_id, s.source_id FROM pet_fact f CROSS JOIN source_reference s
WHERE f.product_id = 'FL-DSH-01' AND fact_key = 'settling_with_new_people' AND revision_no = 2 AND f.summary_text = 'CFA는 맹크스가 가족 중 한두 사람과 특히 강한 유대를 맺고 낯선 사람에게 적응하는 데 시간이 걸릴 수 있다고 설명한다.'
  AND s.original_url = 'https://cfa.org/breed/manx/'
  AND s.revision_no = (SELECT MAX(sr.revision_no) FROM source_reference sr WHERE sr.original_url = s.original_url)
  AND NOT EXISTS (SELECT 1 FROM pet_fact_source x WHERE x.fact_id = f.fact_id AND x.source_id = s.source_id);

INSERT INTO pet_fact (product_id, fact_key, revision_no, fact_type, scope_level, scope_subject,
                      verification_status, evidence_status, value_origin, summary_text)
SELECT p.productid, 'persian_coat', 1, 'HUSBANDRY', 'BREED', 'Persian', 'VERIFIED', 'VERIFIED', 'SOURCE_FACT', 'CFA가 분류하는 페르시안은 길고 풍성한 털을 가진다.'
FROM product p JOIN pet_profile profile ON profile.product_id = p.productid
WHERE p.productid = 'FL-DLH-02' AND p.category IN ('CATS', 'FISH', 'BIRDS', 'REPTILES')
  AND NOT EXISTS (SELECT 1 FROM pet_fact WHERE product_id = 'FL-DLH-02' AND fact_key = 'persian_coat' AND revision_no = 1);
INSERT INTO pet_fact_source (fact_id, source_id)
SELECT f.fact_id, s.source_id FROM pet_fact f CROSS JOIN source_reference s
WHERE f.product_id = 'FL-DLH-02' AND fact_key = 'persian_coat' AND revision_no = 1 AND f.summary_text = 'CFA가 분류하는 페르시안은 길고 풍성한 털을 가진다.'
  AND s.original_url = 'https://cfa.org/breeds/page/3/'
  AND s.revision_no = (SELECT MAX(sr.revision_no) FROM source_reference sr WHERE sr.original_url = s.original_url)
  AND NOT EXISTS (SELECT 1 FROM pet_fact_source x WHERE x.fact_id = f.fact_id AND x.source_id = s.source_id);

INSERT INTO pet_fact (product_id, fact_key, revision_no, fact_type, scope_level, scope_subject,
                      verification_status, evidence_status, value_origin, summary_text)
SELECT p.productid, 'koi_pond_equipment', 1, 'HUSBANDRY', 'GROUP', '관상용 코이', 'VERIFIED', 'VERIFIED', 'SOURCE_FACT', 'OATA는 코이를 위해 수질 변동을 줄이고 여과기와 순환 장비를 갖춘 전문 연못을 준비하라고 안내한다.'
FROM product p JOIN pet_profile profile ON profile.product_id = p.productid
WHERE p.productid = 'FI-FW-01' AND p.category IN ('CATS', 'FISH', 'BIRDS', 'REPTILES')
  AND NOT EXISTS (SELECT 1 FROM pet_fact WHERE product_id = 'FI-FW-01' AND fact_key = 'koi_pond_equipment' AND revision_no = 1);
INSERT INTO pet_fact_source (fact_id, source_id)
SELECT f.fact_id, s.source_id FROM pet_fact f CROSS JOIN source_reference s
WHERE f.product_id = 'FI-FW-01' AND fact_key = 'koi_pond_equipment' AND revision_no = 1 AND f.summary_text = 'OATA는 코이를 위해 수질 변동을 줄이고 여과기와 순환 장비를 갖춘 전문 연못을 준비하라고 안내한다.'
  AND s.original_url = 'https://ornamentalfish.org/what-we-do/advice-information/care-sheets/caresheets-coldwater-fish/how-to-look-after-pond-fish/'
  AND s.revision_no = (SELECT MAX(sr.revision_no) FROM source_reference sr WHERE sr.original_url = s.original_url)
  AND NOT EXISTS (SELECT 1 FROM pet_fact_source x WHERE x.fact_id = f.fact_id AND x.source_id = s.source_id);

INSERT INTO pet_fact (product_id, fact_key, revision_no, fact_type, scope_level, scope_subject,
                      verification_status, evidence_status, value_origin, summary_text)
SELECT p.productid, 'koi_pond_space', 1, 'HUSBANDRY', 'GROUP', '관상용 코이', 'VERIFIED', 'VERIFIED', 'SOURCE_FACT', 'OATA는 성장하는 코이를 기르는 연못에 4,500L 이상을 권장한다. 가정용 실내 수조의 기준과 구분한다.'
FROM product p JOIN pet_profile profile ON profile.product_id = p.productid
WHERE p.productid = 'FI-FW-01' AND p.category IN ('CATS', 'FISH', 'BIRDS', 'REPTILES')
  AND NOT EXISTS (SELECT 1 FROM pet_fact WHERE product_id = 'FI-FW-01' AND fact_key = 'koi_pond_space' AND revision_no = 1);
INSERT INTO pet_fact_source (fact_id, source_id)
SELECT f.fact_id, s.source_id FROM pet_fact f CROSS JOIN source_reference s
WHERE f.product_id = 'FI-FW-01' AND fact_key = 'koi_pond_space' AND revision_no = 1 AND f.summary_text = 'OATA는 성장하는 코이를 기르는 연못에 4,500L 이상을 권장한다. 가정용 실내 수조의 기준과 구분한다.'
  AND s.original_url = 'https://ornamentalfish.org/what-we-do/advice-information/care-sheets/caresheets-coldwater-fish/how-to-look-after-pond-fish/'
  AND s.revision_no = (SELECT MAX(sr.revision_no) FROM source_reference sr WHERE sr.original_url = s.original_url)
  AND NOT EXISTS (SELECT 1 FROM pet_fact_source x WHERE x.fact_id = f.fact_id AND x.source_id = s.source_id);

INSERT INTO pet_fact (product_id, fact_key, revision_no, fact_type, scope_level, scope_subject,
                      verification_status, evidence_status, value_origin, summary_text)
SELECT p.productid, 'goldfish_taxonomy', 1, 'HUSBANDRY', 'SPECIES', 'Carassius auratus', 'VERIFIED', 'VERIFIED', 'SOURCE_FACT', 'FishBase의 금붕어 학명은 Carassius auratus이다.'
FROM product p JOIN pet_profile profile ON profile.product_id = p.productid
WHERE p.productid = 'FI-FW-02' AND p.category IN ('CATS', 'FISH', 'BIRDS', 'REPTILES')
  AND NOT EXISTS (SELECT 1 FROM pet_fact WHERE product_id = 'FI-FW-02' AND fact_key = 'goldfish_taxonomy' AND revision_no = 1);
INSERT INTO pet_fact_source (fact_id, source_id)
SELECT f.fact_id, s.source_id FROM pet_fact f CROSS JOIN source_reference s
WHERE f.product_id = 'FI-FW-02' AND fact_key = 'goldfish_taxonomy' AND revision_no = 1 AND f.summary_text = 'FishBase의 금붕어 학명은 Carassius auratus이다.'
  AND s.original_url = 'https://www.fishbase.se/FieldGuide/FieldGuideSummary.php?c_code=036&genusname=Carassius&speciesname=auratus'
  AND s.revision_no = (SELECT MAX(sr.revision_no) FROM source_reference sr WHERE sr.original_url = s.original_url)
  AND NOT EXISTS (SELECT 1 FROM pet_fact_source x WHERE x.fact_id = f.fact_id AND x.source_id = s.source_id);

INSERT INTO pet_fact (product_id, fact_key, revision_no, fact_type, scope_level, scope_subject,
                      verification_status, evidence_status, value_origin, summary_text)
SELECT p.productid, 'goldfish_comet_compatibility', 1, 'PRECAUTION', 'SPECIES', 'Carassius auratus', 'VERIFIED', 'VERIFIED', 'SOURCE_FACT', 'OATA는 빠르게 헤엄치는 코멧이 팬시 금붕어보다 먹이를 먼저 차지할 수 있어 두 유형의 합사를 권하지 않는다.'
FROM product p JOIN pet_profile profile ON profile.product_id = p.productid
WHERE p.productid = 'FI-FW-02' AND p.category IN ('CATS', 'FISH', 'BIRDS', 'REPTILES')
  AND NOT EXISTS (SELECT 1 FROM pet_fact WHERE product_id = 'FI-FW-02' AND fact_key = 'goldfish_comet_compatibility' AND revision_no = 1);
INSERT INTO pet_fact_source (fact_id, source_id)
SELECT f.fact_id, s.source_id FROM pet_fact f CROSS JOIN source_reference s
WHERE f.product_id = 'FI-FW-02' AND fact_key = 'goldfish_comet_compatibility' AND revision_no = 1 AND f.summary_text = 'OATA는 빠르게 헤엄치는 코멧이 팬시 금붕어보다 먹이를 먼저 차지할 수 있어 두 유형의 합사를 권하지 않는다.'
  AND s.original_url = 'https://ornamentalfish.org/what-we-do/advice-information/care-sheets/caresheets-coldwater-fish/how-to-look-after-goldfish-in-an-aquarium-fishtank/'
  AND s.revision_no = (SELECT MAX(sr.revision_no) FROM source_reference sr WHERE sr.original_url = s.original_url)
  AND NOT EXISTS (SELECT 1 FROM pet_fact_source x WHERE x.fact_id = f.fact_id AND x.source_id = s.source_id);

INSERT INTO pet_fact (product_id, fact_key, revision_no, fact_type, scope_level, scope_subject,
                      verification_status, evidence_status, value_origin, summary_text)
SELECT p.productid, 'marine_angelfish_species_check', 1, 'PRECAUTION', 'GROUP', '해수 엔젤피시(Pomacanthidae) 지침', 'VERIFIED', 'VERIFIED', 'SOURCE_FACT', '해수 엔젤피시로 확인되면 입수 전에 실제 종의 수질 조건과 기존 수조 생물과의 합사 가능성을 확인한다.'
FROM product p JOIN pet_profile profile ON profile.product_id = p.productid
WHERE p.productid = 'FI-SW-01' AND p.category IN ('CATS', 'FISH', 'BIRDS', 'REPTILES')
  AND NOT EXISTS (SELECT 1 FROM pet_fact WHERE product_id = 'FI-SW-01' AND fact_key = 'marine_angelfish_species_check' AND revision_no = 1);
INSERT INTO pet_fact_source (fact_id, source_id)
SELECT f.fact_id, s.source_id FROM pet_fact f CROSS JOIN source_reference s
WHERE f.product_id = 'FI-SW-01' AND fact_key = 'marine_angelfish_species_check' AND revision_no = 1 AND f.summary_text = '해수 엔젤피시로 확인되면 입수 전에 실제 종의 수질 조건과 기존 수조 생물과의 합사 가능성을 확인한다.'
  AND s.original_url = 'https://ornamentalfish.org/what-we-do/advice-information/care-sheets/caresheets-marine-fish/how-to-look-after-angelfish/'
  AND s.revision_no = (SELECT MAX(sr.revision_no) FROM source_reference sr WHERE sr.original_url = s.original_url)
  AND NOT EXISTS (SELECT 1 FROM pet_fact_source x WHERE x.fact_id = f.fact_id AND x.source_id = s.source_id);

INSERT INTO pet_fact (product_id, fact_key, revision_no, fact_type, scope_level, scope_subject,
                      verification_status, evidence_status, value_origin, summary_text)
SELECT p.productid, 'tiger_shark_marine_identity', 1, 'HUSBANDRY', 'SPECIES', 'Galeocerdo cuvier', 'VERIFIED', 'VERIFIED', 'SOURCE_FACT', '타이거상어(Galeocerdo cuvier)는 대형 해양 상어다. Smithsonian 자료는 자연 분포를 설명한다.'
FROM product p JOIN pet_profile profile ON profile.product_id = p.productid
WHERE p.productid = 'FI-SW-02' AND p.category IN ('CATS', 'FISH', 'BIRDS', 'REPTILES')
  AND NOT EXISTS (SELECT 1 FROM pet_fact WHERE product_id = 'FI-SW-02' AND fact_key = 'tiger_shark_marine_identity' AND revision_no = 1);
INSERT INTO pet_fact_source (fact_id, source_id)
SELECT f.fact_id, s.source_id FROM pet_fact f CROSS JOIN source_reference s
WHERE f.product_id = 'FI-SW-02' AND fact_key = 'tiger_shark_marine_identity' AND revision_no = 1 AND f.summary_text = '타이거상어(Galeocerdo cuvier)는 대형 해양 상어다. Smithsonian 자료는 자연 분포를 설명한다.'
  AND s.original_url = 'https://biogeodb.stri.si.edu/sftep/en/thefishes/species/103'
  AND s.revision_no = (SELECT MAX(sr.revision_no) FROM source_reference sr WHERE sr.original_url = s.original_url)
  AND NOT EXISTS (SELECT 1 FROM pet_fact_source x WHERE x.fact_id = f.fact_id AND x.source_id = s.source_id);

INSERT INTO pet_fact (product_id, fact_key, revision_no, fact_type, scope_level, scope_subject,
                      verification_status, evidence_status, value_origin, summary_text)
SELECT p.productid, 'bird_daily_hygiene', 1, 'HEALTH_CARE', 'GROUP', '반려조', 'VERIFIED', 'VERIFIED', 'SOURCE_FACT', '케이지 바닥 종이는 매일 교체해 위생을 유지하고 배설물 변화를 관찰한다.'
FROM product p JOIN pet_profile profile ON profile.product_id = p.productid
WHERE p.productid = 'AV-CB-01' AND p.category IN ('CATS', 'FISH', 'BIRDS', 'REPTILES')
  AND NOT EXISTS (SELECT 1 FROM pet_fact WHERE product_id = 'AV-CB-01' AND fact_key = 'bird_daily_hygiene' AND revision_no = 1);
INSERT INTO pet_fact_source (fact_id, source_id)
SELECT f.fact_id, s.source_id FROM pet_fact f CROSS JOIN source_reference s
WHERE f.product_id = 'AV-CB-01' AND fact_key = 'bird_daily_hygiene' AND revision_no = 1 AND f.summary_text = '케이지 바닥 종이는 매일 교체해 위생을 유지하고 배설물 변화를 관찰한다.'
  AND s.original_url = 'https://www.aav.org/resource/resmgr/pdf_2019/AAV_Basic-Care-for-Companion.pdf'
  AND s.revision_no = (SELECT MAX(sr.revision_no) FROM source_reference sr WHERE sr.original_url = s.original_url)
  AND NOT EXISTS (SELECT 1 FROM pet_fact_source x WHERE x.fact_id = f.fact_id AND x.source_id = s.source_id);

INSERT INTO pet_fact (product_id, fact_key, revision_no, fact_type, scope_level, scope_subject,
                      verification_status, evidence_status, value_origin, summary_text)
SELECT p.productid, 'bird_space_enrichment', 1, 'HUSBANDRY', 'GROUP', '반려조', 'VERIFIED', 'VERIFIED', 'SOURCE_FACT', '케이지에는 자연스러운 움직임과 운동을 위한 공간, 횃대, 안전한 장난감과 먹이 탐색 기회를 마련한다.'
FROM product p JOIN pet_profile profile ON profile.product_id = p.productid
WHERE p.productid = 'AV-CB-01' AND p.category IN ('CATS', 'FISH', 'BIRDS', 'REPTILES')
  AND NOT EXISTS (SELECT 1 FROM pet_fact WHERE product_id = 'AV-CB-01' AND fact_key = 'bird_space_enrichment' AND revision_no = 1);
INSERT INTO pet_fact_source (fact_id, source_id)
SELECT f.fact_id, s.source_id FROM pet_fact f CROSS JOIN source_reference s
WHERE f.product_id = 'AV-CB-01' AND fact_key = 'bird_space_enrichment' AND revision_no = 1 AND f.summary_text = '케이지에는 자연스러운 움직임과 운동을 위한 공간, 횃대, 안전한 장난감과 먹이 탐색 기회를 마련한다.'
  AND s.original_url = 'https://www.merckvetmanual.com/exotic-and-laboratory-animals/pet-birds/overview-of-pet-birds'
  AND s.revision_no = (SELECT MAX(sr.revision_no) FROM source_reference sr WHERE sr.original_url = s.original_url)
  AND NOT EXISTS (SELECT 1 FROM pet_fact_source x WHERE x.fact_id = f.fact_id AND x.source_id = s.source_id);
INSERT INTO pet_fact_source (fact_id, source_id)
SELECT f.fact_id, s.source_id FROM pet_fact f CROSS JOIN source_reference s
WHERE f.product_id = 'AV-CB-01' AND fact_key = 'bird_space_enrichment' AND revision_no = 1 AND f.summary_text = '케이지에는 자연스러운 움직임과 운동을 위한 공간, 횃대, 안전한 장난감과 먹이 탐색 기회를 마련한다.'
  AND s.original_url = 'https://www.aav.org/resource/resmgr/pdf_2019/AAV_Basic-Care-for-Companion.pdf'
  AND s.revision_no = (SELECT MAX(sr.revision_no) FROM source_reference sr WHERE sr.original_url = s.original_url)
  AND NOT EXISTS (SELECT 1 FROM pet_fact_source x WHERE x.fact_id = f.fact_id AND x.source_id = s.source_id);

INSERT INTO pet_fact (product_id, fact_key, revision_no, fact_type, scope_level, scope_subject,
                      verification_status, evidence_status, value_origin, summary_text)
SELECT p.productid, 'bird_daily_hygiene', 1, 'HEALTH_CARE', 'GROUP', '반려조', 'VERIFIED', 'VERIFIED', 'SOURCE_FACT', '케이지 바닥 종이는 매일 교체해 위생을 유지하고 배설물 변화를 관찰한다.'
FROM product p JOIN pet_profile profile ON profile.product_id = p.productid
WHERE p.productid = 'AV-SB-02' AND p.category IN ('CATS', 'FISH', 'BIRDS', 'REPTILES')
  AND NOT EXISTS (SELECT 1 FROM pet_fact WHERE product_id = 'AV-SB-02' AND fact_key = 'bird_daily_hygiene' AND revision_no = 1);
INSERT INTO pet_fact_source (fact_id, source_id)
SELECT f.fact_id, s.source_id FROM pet_fact f CROSS JOIN source_reference s
WHERE f.product_id = 'AV-SB-02' AND fact_key = 'bird_daily_hygiene' AND revision_no = 1 AND f.summary_text = '케이지 바닥 종이는 매일 교체해 위생을 유지하고 배설물 변화를 관찰한다.'
  AND s.original_url = 'https://www.aav.org/resource/resmgr/pdf_2019/AAV_Basic-Care-for-Companion.pdf'
  AND s.revision_no = (SELECT MAX(sr.revision_no) FROM source_reference sr WHERE sr.original_url = s.original_url)
  AND NOT EXISTS (SELECT 1 FROM pet_fact_source x WHERE x.fact_id = f.fact_id AND x.source_id = s.source_id);

INSERT INTO pet_fact (product_id, fact_key, revision_no, fact_type, scope_level, scope_subject,
                      verification_status, evidence_status, value_origin, summary_text)
SELECT p.productid, 'bird_space_enrichment', 1, 'HUSBANDRY', 'GROUP', '반려조', 'VERIFIED', 'VERIFIED', 'SOURCE_FACT', '케이지에는 자연스러운 움직임과 운동을 위한 공간, 횃대, 안전한 장난감과 먹이 탐색 기회를 마련한다.'
FROM product p JOIN pet_profile profile ON profile.product_id = p.productid
WHERE p.productid = 'AV-SB-02' AND p.category IN ('CATS', 'FISH', 'BIRDS', 'REPTILES')
  AND NOT EXISTS (SELECT 1 FROM pet_fact WHERE product_id = 'AV-SB-02' AND fact_key = 'bird_space_enrichment' AND revision_no = 1);
INSERT INTO pet_fact_source (fact_id, source_id)
SELECT f.fact_id, s.source_id FROM pet_fact f CROSS JOIN source_reference s
WHERE f.product_id = 'AV-SB-02' AND fact_key = 'bird_space_enrichment' AND revision_no = 1 AND f.summary_text = '케이지에는 자연스러운 움직임과 운동을 위한 공간, 횃대, 안전한 장난감과 먹이 탐색 기회를 마련한다.'
  AND s.original_url = 'https://www.merckvetmanual.com/exotic-and-laboratory-animals/pet-birds/overview-of-pet-birds'
  AND s.revision_no = (SELECT MAX(sr.revision_no) FROM source_reference sr WHERE sr.original_url = s.original_url)
  AND NOT EXISTS (SELECT 1 FROM pet_fact_source x WHERE x.fact_id = f.fact_id AND x.source_id = s.source_id);
INSERT INTO pet_fact_source (fact_id, source_id)
SELECT f.fact_id, s.source_id FROM pet_fact f CROSS JOIN source_reference s
WHERE f.product_id = 'AV-SB-02' AND fact_key = 'bird_space_enrichment' AND revision_no = 1 AND f.summary_text = '케이지에는 자연스러운 움직임과 운동을 위한 공간, 횃대, 안전한 장난감과 먹이 탐색 기회를 마련한다.'
  AND s.original_url = 'https://www.aav.org/resource/resmgr/pdf_2019/AAV_Basic-Care-for-Companion.pdf'
  AND s.revision_no = (SELECT MAX(sr.revision_no) FROM source_reference sr WHERE sr.original_url = s.original_url)
  AND NOT EXISTS (SELECT 1 FROM pet_fact_source x WHERE x.fact_id = f.fact_id AND x.source_id = s.source_id);

INSERT INTO pet_fact (product_id, fact_key, revision_no, fact_type, scope_level, scope_subject,
                      verification_status, evidence_status, value_origin, summary_text)
SELECT p.productid, 'finch_perch_space', 1, 'ACTIVITY', 'GROUP', '핀치류', 'VERIFIED', 'VERIFIED', 'SOURCE_FACT', '핀치류가 날거나 뛰어 이동할 수 있도록 횃대를 케이지 양쪽에 충분히 떨어뜨려 배치한다.'
FROM product p JOIN pet_profile profile ON profile.product_id = p.productid
WHERE p.productid = 'AV-SB-02' AND p.category IN ('CATS', 'FISH', 'BIRDS', 'REPTILES')
  AND NOT EXISTS (SELECT 1 FROM pet_fact WHERE product_id = 'AV-SB-02' AND fact_key = 'finch_perch_space' AND revision_no = 1);
INSERT INTO pet_fact_source (fact_id, source_id)
SELECT f.fact_id, s.source_id FROM pet_fact f CROSS JOIN source_reference s
WHERE f.product_id = 'AV-SB-02' AND fact_key = 'finch_perch_space' AND revision_no = 1 AND f.summary_text = '핀치류가 날거나 뛰어 이동할 수 있도록 횃대를 케이지 양쪽에 충분히 떨어뜨려 배치한다.'
  AND s.original_url = 'https://www.aav.org/resource/resmgr/pdf_2019/AAV_Basic-Care-for-Companion.pdf'
  AND s.revision_no = (SELECT MAX(sr.revision_no) FROM source_reference sr WHERE sr.original_url = s.original_url)
  AND NOT EXISTS (SELECT 1 FROM pet_fact_source x WHERE x.fact_id = f.fact_id AND x.source_id = s.source_id);

INSERT INTO pet_fact (product_id, fact_key, revision_no, fact_type, scope_level, scope_subject,
                      verification_status, evidence_status, value_origin, summary_text)
SELECT p.productid, 'amazon_group_lifespan', 1, 'LIFESPAN', 'GROUP', '아마존앵무류', 'VERIFIED', 'VERIFIED', 'SOURCE_FACT', 'Merck의 아마존앵무류 소개표에는 수명이 40~50년으로 제시된다. 상품의 종과 개체 수명은 확인되지 않았다.'
FROM product p JOIN pet_profile profile ON profile.product_id = p.productid
WHERE p.productid = 'AV-CB-01' AND p.category IN ('CATS', 'FISH', 'BIRDS', 'REPTILES')
  AND NOT EXISTS (SELECT 1 FROM pet_fact WHERE product_id = 'AV-CB-01' AND fact_key = 'amazon_group_lifespan' AND revision_no = 1);
INSERT INTO pet_fact_source (fact_id, source_id)
SELECT f.fact_id, s.source_id FROM pet_fact f CROSS JOIN source_reference s
WHERE f.product_id = 'AV-CB-01' AND fact_key = 'amazon_group_lifespan' AND revision_no = 1 AND f.summary_text = 'Merck의 아마존앵무류 소개표에는 수명이 40~50년으로 제시된다. 상품의 종과 개체 수명은 확인되지 않았다.'
  AND s.original_url = 'https://www.merckvetmanual.com/bird-owners/choosing-and-taking-care-of-a-pet-bird/choosing-a-pet-bird'
  AND s.revision_no = (SELECT MAX(sr.revision_no) FROM source_reference sr WHERE sr.original_url = s.original_url)
  AND NOT EXISTS (SELECT 1 FROM pet_fact_source x WHERE x.fact_id = f.fact_id AND x.source_id = s.source_id);

INSERT INTO pet_fact (product_id, fact_key, revision_no, fact_type, scope_level, scope_subject,
                      verification_status, evidence_status, value_origin, summary_text)
SELECT p.productid, 'environment_reptile', 2, 'HUSBANDRY', 'GROUP', '파충류 공통 원칙', 'VERIFIED', 'VERIFIED', 'SOURCE_FACT', '정확한 종을 먼저 확인하고 적합한 조명, 온도 및 습도 구배를 마련한다. 온도·습도 및 광주기 조건은 먹이 섭취와 관련된다.'
FROM product p JOIN pet_profile profile ON profile.product_id = p.productid
WHERE p.productid = 'RP-LI-02' AND p.category IN ('CATS', 'FISH', 'BIRDS', 'REPTILES')
  AND (SELECT MAX(pf.revision_no) FROM pet_fact pf WHERE pf.product_id = p.productid AND pf.fact_key = 'environment_reptile') = 1;
INSERT INTO pet_fact_source (fact_id, source_id)
SELECT f.fact_id, s.source_id FROM pet_fact f CROSS JOIN source_reference s
WHERE f.product_id = 'RP-LI-02' AND fact_key = 'environment_reptile' AND revision_no = 2 AND f.summary_text = '정확한 종을 먼저 확인하고 적합한 조명, 온도 및 습도 구배를 마련한다. 온도·습도 및 광주기 조건은 먹이 섭취와 관련된다.'
  AND s.original_url = 'https://www.merckvetmanual.com/management-and-nutrition/nutrition-exotic-and-zoo-animals/nutrition-in-reptiles'
  AND s.revision_no = (SELECT MAX(sr.revision_no) FROM source_reference sr WHERE sr.original_url = s.original_url)
  AND NOT EXISTS (SELECT 1 FROM pet_fact_source x WHERE x.fact_id = f.fact_id AND x.source_id = s.source_id);

INSERT INTO pet_fact (product_id, fact_key, revision_no, fact_type, scope_level, scope_subject,
                      verification_status, evidence_status, value_origin, summary_text)
SELECT p.productid, 'venomous_snake', 2, 'PRECAUTION', 'GROUP', '방울뱀류', 'VERIFIED', 'VERIFIED', 'SOURCE_FACT', '방울뱀의 독으로 물린 사람은 심각하게 다칠 수 있다. CDC·NIOSH는 야외에서 독사를 발견하면 접근하거나 건드리지 말라고 안내한다.'
FROM product p JOIN pet_profile profile ON profile.product_id = p.productid
WHERE p.productid = 'RP-SN-01' AND p.category IN ('CATS', 'FISH', 'BIRDS', 'REPTILES')
  AND (SELECT MAX(pf.revision_no) FROM pet_fact pf WHERE pf.product_id = p.productid AND pf.fact_key = 'venomous_snake') = 1;
INSERT INTO pet_fact_source (fact_id, source_id)
SELECT f.fact_id, s.source_id FROM pet_fact f CROSS JOIN source_reference s
WHERE f.product_id = 'RP-SN-01' AND fact_key = 'venomous_snake' AND revision_no = 2 AND f.summary_text = '방울뱀의 독으로 물린 사람은 심각하게 다칠 수 있다. CDC·NIOSH는 야외에서 독사를 발견하면 접근하거나 건드리지 말라고 안내한다.'
  AND s.original_url = 'https://www.cdc.gov/niosh/outdoor-workers/about/venomous-snakes.html'
  AND s.revision_no = (SELECT MAX(sr.revision_no) FROM source_reference sr WHERE sr.original_url = s.original_url)
  AND NOT EXISTS (SELECT 1 FROM pet_fact_source x WHERE x.fact_id = f.fact_id AND x.source_id = s.source_id);
