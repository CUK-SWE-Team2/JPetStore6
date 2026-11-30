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

-- Catalog-wide data approval preview. Execute after the Bulldog and expansion previews.
-- UTF-8, one transaction. Existing profiles, facts and source revisions are preserved.

INSERT INTO pet_profile (product_id, animal_group, species_scientific_name, breed_name)
SELECT p.productid, p.category, TRIM(v.species), TRIM(v.breed)
FROM (VALUES
    ('AV-CB-01', 'BIRDS', 'Amazon Parrot', CAST(NULL AS VARCHAR(160)), CAST(NULL AS VARCHAR(160))),
    ('AV-SB-02', 'BIRDS', 'Finch', CAST(NULL AS VARCHAR(160)), CAST(NULL AS VARCHAR(160))),
    ('FL-DLH-02', 'CATS', 'Persian', 'Felis catus', 'Persian'),
    ('FL-DSH-01', 'CATS', 'Manx', 'Felis catus', 'Manx'),
    ('K9-BD-01', 'DOGS', 'Bulldog', 'Canis familiaris', 'Bulldog'),
    ('K9-CW-01', 'DOGS', 'Chihuahua', 'Canis familiaris', 'Chihuahua'),
    ('K9-DL-01', 'DOGS', 'Dalmation', 'Canis familiaris', CAST(NULL AS VARCHAR(160))),
    ('K9-PO-02', 'DOGS', 'Poodle', 'Canis familiaris', 'Poodle'),
    ('K9-RT-01', 'DOGS', 'Golden Retriever', 'Canis familiaris', 'Golden Retriever'),
    ('K9-RT-02', 'DOGS', 'Labrador Retriever', 'Canis familiaris', 'Labrador Retriever'),
    ('FI-FW-01', 'FISH', 'Koi', CAST(NULL AS VARCHAR(160)), CAST(NULL AS VARCHAR(160))),
    ('FI-FW-02', 'FISH', 'Goldfish', 'Carassius auratus', CAST(NULL AS VARCHAR(160))),
    ('FI-SW-01', 'FISH', 'Angelfish', CAST(NULL AS VARCHAR(160)), CAST(NULL AS VARCHAR(160))),
    ('FI-SW-02', 'FISH', 'Tiger Shark', 'Galeocerdo cuvier', CAST(NULL AS VARCHAR(160))),
    ('RP-LI-02', 'REPTILES', 'Iguana', CAST(NULL AS VARCHAR(160)), CAST(NULL AS VARCHAR(160))),
    ('RP-SN-01', 'REPTILES', 'Rattlesnake', CAST(NULL AS VARCHAR(160)), CAST(NULL AS VARCHAR(160)))
) AS v (product_id, animal_group, product_name, species, breed)
JOIN product p ON p.productid = v.product_id AND p.name = v.product_name AND p.category = v.animal_group
WHERE NOT EXISTS (SELECT 1 FROM pet_profile pr WHERE pr.product_id = p.productid);

INSERT INTO source_reference (original_url, revision_no, institution_name, document_title, checked_on, reuse_terms)
SELECT TRIM(v.url), 1, TRIM(v.institution), TRIM(v.title), DATE '2026-11-22', TRIM(v.terms)
FROM (VALUES
    ('https://www.cdc.gov/healthy-pets/about/dogs.html', 'CDC', 'Dogs', '사실 요약과 링크만 사용. 원문·사진·표 재사용 정책은 https://www.cdc.gov/other/agencymaterials.html 참고.'),
    ('https://www.cdc.gov/healthy-pets/about/birds.html', 'CDC', 'Birds', '사실 요약과 링크만 사용. 원문·사진·표 재사용 정책은 https://www.cdc.gov/other/agencymaterials.html 참고.'),
    ('https://www.cdc.gov/healthy-pets/about/fish.html', 'Centers for Disease Control and Prevention', 'Fish', '사실 요약과 링크만 사용. 원문·사진·표 재사용 정책은 https://www.cdc.gov/other/agencymaterials.html 참고.'),
    ('https://www.cdc.gov/healthy-pets/about/reptiles-and-amphibians.html', 'CDC', 'Reptiles and Amphibians', '사실 요약과 링크만 사용. 원문·사진·표 재사용 정책은 https://www.cdc.gov/other/agencymaterials.html 참고.'),
    ('https://www.cdc.gov/niosh/outdoor-workers/about/venomous-snakes.html', 'CDC / NIOSH', 'Venomous Snakes at Work', '사실 요약과 링크만 사용. 원문·사진·표 재사용 정책은 https://www.cdc.gov/other/agencymaterials.html 참고.'),
    ('https://www.rspca.org.uk/adviceandwelfare/pets/cats/environment', 'RSPCA', 'Creating a Good Home for Cats', '사실 요약과 링크만 사용. 원문·사진·표 재사용 정책은 https://www.rspca.org.uk/utilities/termsandconditions/copyrightandtrademarks 참고.'),
    ('https://www.akc.org/dog-breeds/poodle-standard/', 'American Kennel Club', 'Poodle Dog Breed Information', '사실 요약과 링크만 사용. 원문·사진·표 재사용 정책은 https://www.akc.org/terms-of-use/ 참고.'),
    ('https://www.merckvetmanual.com/exotic-and-laboratory-animals/aquarium-fish/overview-of-aquarium-fish', 'Merck Veterinary Manual', 'Overview of Aquarium Fish', '사실 요약과 링크만 사용. 원문·사진·표 재사용 정책은 https://www.merckvetmanual.com/resourcespages/permissions 참고.'),
    ('https://www.merckvetmanual.com/all-other-pets/fish/routine-health-care-of-fish', 'Merck Veterinary Manual', 'Routine Health Care of Fish', '사실 요약과 링크만 사용. 원문·사진·표 재사용 정책은 https://www.merckvetmanual.com/resourcespages/permissions 참고.'),
    ('https://biogeodb.stri.si.edu/sftep/en/thefishes/species/103', 'Smithsonian Tropical Research Institute', 'Shorefishes of the Eastern Pacific — Tiger Shark', '이용약관 페이지 접근 불가. 종 식별과 독립적인 사실 요약만 사용.')
) AS v (url, institution, title, terms)
WHERE NOT EXISTS (SELECT 1 FROM source_reference s WHERE s.original_url = TRIM(v.url) AND s.revision_no = 1);

INSERT INTO pet_fact (product_id, fact_key, fact_type, scope_level, scope_subject, revision_no, verification_status, status_note)
SELECT p.productid, 'catalog_identity', 'HUSBANDRY', 'GROUP', p.category, 1, 'UNKNOWN',
    '상품명만으로 종 또는 품종을 확정하지 못함'
FROM (VALUES
    ('AV-CB-01', 'BIRDS', 'Amazon Parrot'),
    ('AV-SB-02', 'BIRDS', 'Finch'),
    ('K9-DL-01', 'DOGS', 'Dalmation'),
    ('FI-FW-01', 'FISH', 'Koi'),
    ('FI-SW-01', 'FISH', 'Angelfish'),
    ('RP-LI-02', 'REPTILES', 'Iguana'),
    ('RP-SN-01', 'REPTILES', 'Rattlesnake')
) AS v (product_id, animal_group, product_name)
JOIN product p ON p.productid = v.product_id AND p.name = v.product_name AND p.category = v.animal_group
JOIN pet_profile pr ON pr.product_id = p.productid AND pr.animal_group = p.category
WHERE pr.breed_name IS NULL AND (pr.species_scientific_name IS NULL OR p.productid = 'K9-DL-01')
  AND NOT EXISTS (SELECT 1 FROM pet_fact f WHERE f.product_id = p.productid AND f.fact_key = 'catalog_identity');

INSERT INTO pet_fact (product_id, fact_key, fact_type, scope_level, scope_subject, revision_no, verification_status, summary_text)
SELECT p.productid, TRIM(v.fact_key), TRIM(v.fact_type), TRIM(v.scope_level), TRIM(v.scope_subject),
    1, 'VERIFIED', TRIM(v.summary_text)
FROM (VALUES
    ('AV-CB-01', 'BIRDS', 'Amazon Parrot', 'environment_bird', 'HUSBANDRY', 'GROUP', '반려 조류', '외풍이 들지 않고 조명이 충분한 위치에 사육장을 마련한다. 구체적인 먹이·공간은 새의 종류를 확인해 정한다.', 'https://www.cdc.gov/healthy-pets/about/birds.html'),
    ('AV-CB-01', 'BIRDS', 'Amazon Parrot', 'bird_hygiene', 'PRECAUTION', 'GROUP', '반려 조류', '새장과 용품을 주방 싱크대에서 세척하지 않고, 새나 용품을 만진 뒤 손을 씻는다.', 'https://www.cdc.gov/healthy-pets/about/birds.html'),
    ('AV-SB-02', 'BIRDS', 'Finch', 'environment_bird', 'HUSBANDRY', 'GROUP', '반려 조류', '외풍이 들지 않고 조명이 충분한 위치에 사육장을 마련한다. 구체적인 먹이·공간은 새의 종류를 확인해 정한다.', 'https://www.cdc.gov/healthy-pets/about/birds.html'),
    ('AV-SB-02', 'BIRDS', 'Finch', 'bird_hygiene', 'PRECAUTION', 'GROUP', '반려 조류', '새장과 용품을 주방 싱크대에서 세척하지 않고, 새나 용품을 만진 뒤 손을 씻는다.', 'https://www.cdc.gov/healthy-pets/about/birds.html'),
    ('FL-DLH-02', 'CATS', 'Persian', 'environment_vertical', 'HUSBANDRY', 'GROUP', '반려 고양이', '안전한 높은 쉼터와 숨을 곳을 제공하고 오르거나 놀 수 있는 공간을 마련한다.', 'https://www.rspca.org.uk/adviceandwelfare/pets/cats/environment'),
    ('FL-DSH-01', 'CATS', 'Manx', 'environment_vertical', 'HUSBANDRY', 'GROUP', '반려 고양이', '안전한 높은 쉼터와 숨을 곳을 제공하고 오르거나 놀 수 있는 공간을 마련한다.', 'https://www.rspca.org.uk/adviceandwelfare/pets/cats/environment'),
    ('K9-BD-01', 'DOGS', 'Bulldog', 'routine_vet_care', 'HEALTH_CARE', 'GROUP', '반려견', '정기적으로 수의 진료를 받아 건강 상태를 확인하고 질병 예방 관리를 한다.', 'https://www.cdc.gov/healthy-pets/about/dogs.html'),
    ('K9-CW-01', 'DOGS', 'Chihuahua', 'routine_vet_care', 'HEALTH_CARE', 'GROUP', '반려견', '정기적으로 수의 진료를 받아 건강 상태를 확인하고 질병 예방 관리를 한다.', 'https://www.cdc.gov/healthy-pets/about/dogs.html'),
    ('K9-DL-01', 'DOGS', 'Dalmation', 'routine_vet_care', 'HEALTH_CARE', 'GROUP', '반려견', '정기적으로 수의 진료를 받아 건강 상태를 확인하고 질병 예방 관리를 한다.', 'https://www.cdc.gov/healthy-pets/about/dogs.html'),
    ('K9-PO-02', 'DOGS', 'Poodle', 'routine_vet_care', 'HEALTH_CARE', 'GROUP', '반려견', '정기적으로 수의 진료를 받아 건강 상태를 확인하고 질병 예방 관리를 한다.', 'https://www.cdc.gov/healthy-pets/about/dogs.html'),
    ('K9-PO-02', 'DOGS', 'Poodle', 'breed_intro', 'HUSBANDRY', 'BREED', 'Poodle', '푸들은 곱슬 털을 가진 품종이며 스탠더드·미니어처·토이 크기 구분이 있다. 이 상품의 크기 구분은 미확인이다.', 'https://www.akc.org/dog-breeds/poodle-standard/'),
    ('K9-RT-01', 'DOGS', 'Golden Retriever', 'routine_vet_care', 'HEALTH_CARE', 'GROUP', '반려견', '정기적으로 수의 진료를 받아 건강 상태를 확인하고 질병 예방 관리를 한다.', 'https://www.cdc.gov/healthy-pets/about/dogs.html'),
    ('K9-RT-02', 'DOGS', 'Labrador Retriever', 'routine_vet_care', 'HEALTH_CARE', 'GROUP', '반려견', '정기적으로 수의 진료를 받아 건강 상태를 확인하고 질병 예방 관리를 한다.', 'https://www.cdc.gov/healthy-pets/about/dogs.html'),
    ('FI-FW-01', 'FISH', 'Koi', 'environment_pond', 'HUSBANDRY', 'GROUP', '관상용 코이', 'Merck는 코이를 관상용 연못에서 기르는 어류의 예로 든다. 이 상품의 구체적인 수온과 수조 조건은 확인 중이다.', 'https://www.merckvetmanual.com/exotic-and-laboratory-animals/aquarium-fish/overview-of-aquarium-fish'),
    ('FI-FW-01', 'FISH', 'Koi', 'environment_water', 'HUSBANDRY', 'GROUP', '관상어 관리', '수질을 검사하고 물갈이 및 여과기 관리를 정기적으로 한다.', 'https://www.merckvetmanual.com/all-other-pets/fish/routine-health-care-of-fish'),
    ('FI-FW-02', 'FISH', 'Goldfish', 'aquarium_hygiene', 'PRECAUTION', 'GROUP', '관상어 관리', '수조 물이나 용품을 다루거나 먹이를 준 뒤 비누와 흐르는 물로 손을 씻는다.', 'https://www.cdc.gov/healthy-pets/about/fish.html'),
    ('FI-SW-01', 'FISH', 'Angelfish', 'aquarium_hygiene', 'PRECAUTION', 'GROUP', '관상어 관리', '수조 물이나 용품을 다루거나 먹이를 준 뒤 비누와 흐르는 물로 손을 씻는다.', 'https://www.cdc.gov/healthy-pets/about/fish.html'),
    ('FI-SW-02', 'FISH', 'Tiger Shark', 'tiger_shark_caution', 'PRECAUTION', 'SPECIES', 'Galeocerdo cuvier', '큰 해양 상어로, 이 자료는 일반 가정 수조의 사육 적합성을 뒷받침하지 않는다. 일반 반려동물 추천에서 보류한다.', 'https://biogeodb.stri.si.edu/sftep/en/thefishes/species/103'),
    ('RP-LI-02', 'REPTILES', 'Iguana', 'environment_reptile', 'HUSBANDRY', 'GROUP', '반려 파충류', '온도·습도·조명을 동물의 종에 맞게 조절해야 한다. 이 상품의 종이 확인될 때까지 수치와 장비를 단정할 수 없다.', 'https://www.cdc.gov/healthy-pets/about/reptiles-and-amphibians.html'),
    ('RP-LI-02', 'REPTILES', 'Iguana', 'reptile_hygiene', 'PRECAUTION', 'GROUP', '반려 파충류', '파충류나 먹이, 사육장 물품을 접촉한 뒤 손을 씻는다.', 'https://www.cdc.gov/healthy-pets/about/reptiles-and-amphibians.html'),
    ('RP-SN-01', 'REPTILES', 'Rattlesnake', 'venomous_snake', 'PRECAUTION', 'GROUP', '방울뱀류', '방울뱀은 독이 있으며 물리면 심각하게 다칠 수 있다. 접근하거나 직접 취급하지 않는다.', 'https://www.cdc.gov/niosh/outdoor-workers/about/venomous-snakes.html')
) AS v (product_id, animal_group, product_name, fact_key, fact_type, scope_level, scope_subject, summary_text, url)
JOIN product p ON p.productid = v.product_id AND p.name = v.product_name AND p.category = v.animal_group
JOIN pet_profile pr ON pr.product_id = p.productid AND pr.animal_group = p.category
JOIN source_reference s ON s.original_url = TRIM(v.url) AND s.revision_no = 1 AND s.checked_on = DATE '2026-11-22'
WHERE (v.scope_level = 'GROUP' OR (v.scope_level = 'BREED' AND pr.breed_name = TRIM(v.scope_subject))
    OR (v.scope_level = 'SPECIES' AND pr.species_scientific_name = TRIM(v.scope_subject)))
  AND NOT EXISTS (SELECT 1 FROM pet_fact f WHERE f.product_id=p.productid AND f.fact_key=TRIM(v.fact_key));

INSERT INTO pet_fact_source (fact_id, source_id)
SELECT f.fact_id, s.source_id
FROM (VALUES
    ('AV-CB-01', 'BIRDS', 'Amazon Parrot', 'environment_bird', 'HUSBANDRY', 'GROUP', '반려 조류', '외풍이 들지 않고 조명이 충분한 위치에 사육장을 마련한다. 구체적인 먹이·공간은 새의 종류를 확인해 정한다.', 'https://www.cdc.gov/healthy-pets/about/birds.html'),
    ('AV-CB-01', 'BIRDS', 'Amazon Parrot', 'bird_hygiene', 'PRECAUTION', 'GROUP', '반려 조류', '새장과 용품을 주방 싱크대에서 세척하지 않고, 새나 용품을 만진 뒤 손을 씻는다.', 'https://www.cdc.gov/healthy-pets/about/birds.html'),
    ('AV-SB-02', 'BIRDS', 'Finch', 'environment_bird', 'HUSBANDRY', 'GROUP', '반려 조류', '외풍이 들지 않고 조명이 충분한 위치에 사육장을 마련한다. 구체적인 먹이·공간은 새의 종류를 확인해 정한다.', 'https://www.cdc.gov/healthy-pets/about/birds.html'),
    ('AV-SB-02', 'BIRDS', 'Finch', 'bird_hygiene', 'PRECAUTION', 'GROUP', '반려 조류', '새장과 용품을 주방 싱크대에서 세척하지 않고, 새나 용품을 만진 뒤 손을 씻는다.', 'https://www.cdc.gov/healthy-pets/about/birds.html'),
    ('FL-DLH-02', 'CATS', 'Persian', 'environment_vertical', 'HUSBANDRY', 'GROUP', '반려 고양이', '안전한 높은 쉼터와 숨을 곳을 제공하고 오르거나 놀 수 있는 공간을 마련한다.', 'https://www.rspca.org.uk/adviceandwelfare/pets/cats/environment'),
    ('FL-DSH-01', 'CATS', 'Manx', 'environment_vertical', 'HUSBANDRY', 'GROUP', '반려 고양이', '안전한 높은 쉼터와 숨을 곳을 제공하고 오르거나 놀 수 있는 공간을 마련한다.', 'https://www.rspca.org.uk/adviceandwelfare/pets/cats/environment'),
    ('K9-BD-01', 'DOGS', 'Bulldog', 'routine_vet_care', 'HEALTH_CARE', 'GROUP', '반려견', '정기적으로 수의 진료를 받아 건강 상태를 확인하고 질병 예방 관리를 한다.', 'https://www.cdc.gov/healthy-pets/about/dogs.html'),
    ('K9-CW-01', 'DOGS', 'Chihuahua', 'routine_vet_care', 'HEALTH_CARE', 'GROUP', '반려견', '정기적으로 수의 진료를 받아 건강 상태를 확인하고 질병 예방 관리를 한다.', 'https://www.cdc.gov/healthy-pets/about/dogs.html'),
    ('K9-DL-01', 'DOGS', 'Dalmation', 'routine_vet_care', 'HEALTH_CARE', 'GROUP', '반려견', '정기적으로 수의 진료를 받아 건강 상태를 확인하고 질병 예방 관리를 한다.', 'https://www.cdc.gov/healthy-pets/about/dogs.html'),
    ('K9-PO-02', 'DOGS', 'Poodle', 'routine_vet_care', 'HEALTH_CARE', 'GROUP', '반려견', '정기적으로 수의 진료를 받아 건강 상태를 확인하고 질병 예방 관리를 한다.', 'https://www.cdc.gov/healthy-pets/about/dogs.html'),
    ('K9-PO-02', 'DOGS', 'Poodle', 'breed_intro', 'HUSBANDRY', 'BREED', 'Poodle', '푸들은 곱슬 털을 가진 품종이며 스탠더드·미니어처·토이 크기 구분이 있다. 이 상품의 크기 구분은 미확인이다.', 'https://www.akc.org/dog-breeds/poodle-standard/'),
    ('K9-RT-01', 'DOGS', 'Golden Retriever', 'routine_vet_care', 'HEALTH_CARE', 'GROUP', '반려견', '정기적으로 수의 진료를 받아 건강 상태를 확인하고 질병 예방 관리를 한다.', 'https://www.cdc.gov/healthy-pets/about/dogs.html'),
    ('K9-RT-02', 'DOGS', 'Labrador Retriever', 'routine_vet_care', 'HEALTH_CARE', 'GROUP', '반려견', '정기적으로 수의 진료를 받아 건강 상태를 확인하고 질병 예방 관리를 한다.', 'https://www.cdc.gov/healthy-pets/about/dogs.html'),
    ('FI-FW-01', 'FISH', 'Koi', 'environment_pond', 'HUSBANDRY', 'GROUP', '관상용 코이', 'Merck는 코이를 관상용 연못에서 기르는 어류의 예로 든다. 이 상품의 구체적인 수온과 수조 조건은 확인 중이다.', 'https://www.merckvetmanual.com/exotic-and-laboratory-animals/aquarium-fish/overview-of-aquarium-fish'),
    ('FI-FW-01', 'FISH', 'Koi', 'environment_water', 'HUSBANDRY', 'GROUP', '관상어 관리', '수질을 검사하고 물갈이 및 여과기 관리를 정기적으로 한다.', 'https://www.merckvetmanual.com/all-other-pets/fish/routine-health-care-of-fish'),
    ('FI-FW-02', 'FISH', 'Goldfish', 'aquarium_hygiene', 'PRECAUTION', 'GROUP', '관상어 관리', '수조 물이나 용품을 다루거나 먹이를 준 뒤 비누와 흐르는 물로 손을 씻는다.', 'https://www.cdc.gov/healthy-pets/about/fish.html'),
    ('FI-SW-01', 'FISH', 'Angelfish', 'aquarium_hygiene', 'PRECAUTION', 'GROUP', '관상어 관리', '수조 물이나 용품을 다루거나 먹이를 준 뒤 비누와 흐르는 물로 손을 씻는다.', 'https://www.cdc.gov/healthy-pets/about/fish.html'),
    ('FI-SW-02', 'FISH', 'Tiger Shark', 'tiger_shark_caution', 'PRECAUTION', 'SPECIES', 'Galeocerdo cuvier', '큰 해양 상어로, 이 자료는 일반 가정 수조의 사육 적합성을 뒷받침하지 않는다. 일반 반려동물 추천에서 보류한다.', 'https://biogeodb.stri.si.edu/sftep/en/thefishes/species/103'),
    ('RP-LI-02', 'REPTILES', 'Iguana', 'environment_reptile', 'HUSBANDRY', 'GROUP', '반려 파충류', '온도·습도·조명을 동물의 종에 맞게 조절해야 한다. 이 상품의 종이 확인될 때까지 수치와 장비를 단정할 수 없다.', 'https://www.cdc.gov/healthy-pets/about/reptiles-and-amphibians.html'),
    ('RP-LI-02', 'REPTILES', 'Iguana', 'reptile_hygiene', 'PRECAUTION', 'GROUP', '반려 파충류', '파충류나 먹이, 사육장 물품을 접촉한 뒤 손을 씻는다.', 'https://www.cdc.gov/healthy-pets/about/reptiles-and-amphibians.html'),
    ('RP-SN-01', 'REPTILES', 'Rattlesnake', 'venomous_snake', 'PRECAUTION', 'GROUP', '방울뱀류', '방울뱀은 독이 있으며 물리면 심각하게 다칠 수 있다. 접근하거나 직접 취급하지 않는다.', 'https://www.cdc.gov/niosh/outdoor-workers/about/venomous-snakes.html')
) AS v (product_id, animal_group, product_name, fact_key, fact_type, scope_level, scope_subject, summary_text, url)
JOIN product p ON p.productid = v.product_id AND p.name = v.product_name AND p.category = v.animal_group
JOIN pet_profile pr ON pr.product_id = p.productid AND pr.animal_group = p.category
JOIN source_reference s ON s.original_url = TRIM(v.url) AND s.revision_no = 1 AND s.checked_on = DATE '2026-11-22'
JOIN pet_fact f ON f.product_id = p.productid AND f.fact_key = TRIM(v.fact_key) AND f.revision_no = 1
    AND f.verification_status = 'VERIFIED' AND f.summary_text = TRIM(v.summary_text)
    AND f.fact_type = TRIM(v.fact_type) AND f.scope_level = TRIM(v.scope_level) AND f.scope_subject = TRIM(v.scope_subject)
WHERE NOT EXISTS (SELECT 1 FROM pet_fact_source fs WHERE fs.fact_id = f.fact_id AND fs.source_id = s.source_id)
  AND NOT EXISTS (SELECT 1 FROM pet_fact newer
      WHERE newer.product_id = f.product_id AND newer.fact_key = f.fact_key AND newer.revision_no > f.revision_no);
