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

-- Extend the catalog with the eleven products outside the pilot seed.

INSERT INTO pet_profile (product_id, animal_group, species_scientific_name, breed_name)
SELECT p.productid, p.category, TRIM(v.scientific_name), TRIM(v.breed_name)
FROM (VALUES
    ('FI-SW-01', 'FISH', CAST(NULL AS VARCHAR(160)), CAST(NULL AS VARCHAR(160))),
    ('FI-SW-02', 'FISH', 'Galeocerdo cuvier', CAST(NULL AS VARCHAR(160))),
    ('FI-FW-01', 'FISH', 'Cyprinus carpio', CAST(NULL AS VARCHAR(160))),
    ('FI-FW-02', 'FISH', 'Carassius auratus', CAST(NULL AS VARCHAR(160))),
    ('K9-PO-02', 'DOGS', 'Canis familiaris', 'Poodle'),
    ('K9-DL-01', 'DOGS', 'Canis familiaris', 'Dalmatian'),
    ('K9-CW-01', 'DOGS', 'Canis familiaris', 'Chihuahua'),
    ('RP-SN-01', 'REPTILES', CAST(NULL AS VARCHAR(160)), CAST(NULL AS VARCHAR(160))),
    ('RP-LI-02', 'REPTILES', CAST(NULL AS VARCHAR(160)), CAST(NULL AS VARCHAR(160))),
    ('AV-CB-01', 'BIRDS', CAST(NULL AS VARCHAR(160)), CAST(NULL AS VARCHAR(160))),
    ('AV-SB-02', 'BIRDS', CAST(NULL AS VARCHAR(160)), CAST(NULL AS VARCHAR(160)))
) AS v (product_id, animal_group, scientific_name, breed_name)
JOIN product p ON p.productid = v.product_id AND p.category = v.animal_group
WHERE NOT EXISTS (SELECT 1 FROM pet_profile pr WHERE pr.product_id = p.productid);

INSERT INTO source_reference (original_url, revision_no, institution_name, document_title, checked_on, reuse_terms,
    source_type)
SELECT TRIM(v.original_url), 1, TRIM(v.institution_name), TRIM(v.document_title), DATE '2026-12-03',
    '원문은 링크에서 확인할 수 있습니다. 본문은 요약했으며 원문·사진·로고는 수록하지 않았습니다.', TRIM(v.source_type)
FROM (VALUES
    ('https://ornamentalfish.org/what-we-do/advice-information/care-sheets/caresheets-marine-fish/how-to-look-after-angelfish/', 'Ornamental Aquatic Trade Association', 'How to look after angelfish', 'SECONDARY'),
    ('https://www.floridamuseum.ufl.edu/discover-fish/species-profiles/tiger-shark/', 'Florida Museum of Natural History', 'Tiger Shark', 'OFFICIAL'),
    ('https://animaldiversity.org/accounts/Cyprinus_carpio/', 'University of Michigan Museum of Zoology', 'Cyprinus carpio', 'OFFICIAL'),
    ('https://ornamentalfish.org/what-we-do/advice-information/care-sheets/caresheets-coldwater-fish/how-to-look-after-pond-fish/', 'Ornamental Aquatic Trade Association', 'How to look after pond fish', 'SECONDARY'),
    ('https://www.merckvetmanual.com/all-other-pets/fish/providing-a-home-for-fish', 'Merck Veterinary Manual', 'Providing a Home for Fish', 'SECONDARY'),
    ('https://www.akc.org/expert-advice/dog-breeds/poodle-right-for-you/', 'American Kennel Club', 'Is the Poodle the Right Dog Breed for You?', 'OFFICIAL'),
    ('https://www.akc.org/expert-advice/dog-breeds/dalmatian-right-for-you/', 'American Kennel Club', 'Is the Dalmatian the Right Breed for Your Lifestyle?', 'OFFICIAL'),
    ('https://www.akc.org/expert-advice/health/deafness-in-dogs/', 'American Kennel Club', 'Deafness in Dogs: Signs, Symptoms, and Treatment', 'OFFICIAL'),
    ('https://www.akc.org/expert-advice/dog-breeds/chihuahua-right-for-you/', 'American Kennel Club', 'Is the Chihuahua the Right Dog Breed for You?', 'OFFICIAL'),
    ('https://animals.sandiegozoo.org/animals/rattlesnake', 'San Diego Zoo Wildlife Alliance', 'Rattlesnake', 'OFFICIAL'),
    ('https://www.cdc.gov/niosh/outdoor-workers/about/venomous-snakes.html', 'CDC / NIOSH', 'Venomous Snakes', 'OFFICIAL'),
    ('https://vcahospitals.com/know-your-pet/iguanas-housing', 'VCA Animal Hospitals', 'Iguanas: Housing', 'SECONDARY'),
    ('https://www.merckvetmanual.com/bird-owners/choosing-and-taking-care-of-a-pet-bird/choosing-a-pet-bird', 'Merck Veterinary Manual', 'Choosing a Pet Bird', 'SECONDARY'),
    ('https://www.merckvetmanual.com/exotic-and-laboratory-animals/pet-birds/overview-of-pet-birds', 'Merck Veterinary Manual', 'Overview of Pet Birds', 'SECONDARY'),
    ('https://www.cdc.gov/healthy-pets/about/birds.html', 'Centers for Disease Control and Prevention', 'Birds', 'OFFICIAL'),
    ('https://vcahospitals.com/know-your-pet/finches', 'VCA Animal Hospitals', 'Finches: General', 'SECONDARY')
) AS v (original_url, institution_name, document_title, source_type)
WHERE NOT EXISTS (
    SELECT 1 FROM source_reference s WHERE s.original_url = TRIM(v.original_url) AND s.revision_no = 1
);

INSERT INTO pet_fact (product_id, fact_key, fact_type, scope_level, scope_subject, revision_no, verification_status,
    evidence_status, value_origin, summary_text)
SELECT pr.product_id, TRIM(v.fact_key), TRIM(v.fact_type), TRIM(v.scope_level), TRIM(v.scope_subject),
    1, 'VERIFIED', 'VERIFIED', 'SOURCE_FACT', TRIM(v.summary_text)
FROM (VALUES
    ('FI-SW-01', 'catalog_characteristics', 'HUSBANDRY', 'GROUP', '해수 엔젤피시류', '해수 엔젤피시류는 주로 열대 바다에 사는 물고기입니다. 종에 따라 다 자랐을 때의 크기가 다르고, 일부 종은 어릴 때와 자랐을 때의 무늬가 달라집니다.'),
    ('FI-SW-01', 'catalog_aquarium_care', 'PRECAUTION', 'GROUP', '해수 엔젤피시류', '종마다 필요한 수조 크기와 다른 물고기와의 합사 조건이 다릅니다. 들이기 전에 정확한 종을 확인하고, 그 종에 맞는 수질과 사육 공간을 준비하세요.'),
    ('FI-SW-02', 'catalog_characteristics', 'HUSBANDRY', 'SPECIES', '뱀상어', '뱀상어는 대형 해양 포식자입니다. 몸의 세로 줄무늬는 어린 개체에서 뚜렷하고 성장하면서 옅어집니다.'),
    ('FI-SW-02', 'catalog_observation', 'PRECAUTION', 'SPECIES', '뱀상어', '일반 가정 수조에서 돌보는 관상어와 사육 환경이 크게 다릅니다. 야생에서 관찰할 때는 현장의 안전 안내를 따르세요.'),
    ('FI-FW-01', 'catalog_characteristics', 'HUSBANDRY', 'SPECIES', '잉어(관상용 비단잉어)', '비단잉어는 잉어를 관상용으로 개량한 물고기입니다. 몸의 색과 무늬가 다양하며, 성장하면 넓은 유영 공간이 필요합니다.'),
    ('FI-FW-01', 'catalog_pond_care', 'PRECAUTION', 'SPECIES', '잉어(관상용 비단잉어)', '현재 개체 크기와 함께 성장 후 크기를 고려해 연못을 준비하세요. 여과 장치를 관리하고 수질을 정기적으로 확인하세요.'),
    ('FI-FW-02', 'catalog_characteristics', 'HUSBANDRY', 'SPECIES', '금붕어', '금붕어는 비교적 서늘한 물에 적응한 관상어입니다. 품종에 따라 체형과 지느러미 모양이 다르며, 자랐을 때의 크기도 달라질 수 있습니다.'),
    ('FI-FW-02', 'catalog_aquarium_care', 'PRECAUTION', 'SPECIES', '금붕어', '성장 후 크기를 고려해 수조를 고르세요. 물이 맑아 보여도 수질을 정기적으로 확인하고, 환수할 때는 수돗물의 잔류 염소를 제거한 물을 사용하세요.'),
    ('K9-PO-02', 'catalog_characteristics', 'ACTIVITY', 'BREED', '푸들', '푸들은 스탠더드, 미니어처, 토이 등 크기 유형이 있는 품종입니다. 곱슬한 털이 특징이며, 몸을 움직이는 활동과 훈련을 즐기는 편입니다. 이 상품의 크기 유형은 확인 중입니다.'),
    ('K9-PO-02', 'catalog_coat_and_exercise', 'HEALTH_CARE', 'BREED', '푸들', '털이 엉키기 쉬우므로 정기적으로 빗질하고 손질해 주세요. 산책과 함께 짧은 훈련이나 놀이처럼 머리를 쓰는 활동도 마련해 주세요.'),
    ('K9-DL-01', 'catalog_characteristics', 'ACTIVITY', 'BREED', '달마시안', '흰 몸에 검은색이나 짙은 갈색 반점이 있는 품종입니다. 운동량이 많은 편이라 규칙적으로 몸을 움직이고 놀 수 있는 환경이 잘 맞습니다.'),
    ('K9-DL-01', 'catalog_exercise', 'PRECAUTION', 'BREED', '달마시안', '산책과 놀이를 일과에 꾸준히 포함해 주세요.'),
    ('K9-DL-01', 'catalog_hearing', 'HEALTH_CARE', 'BREED', '달마시안', '품종에서 선천성 청각 이상이 보고되므로, 개체의 청력 검사 기록이 있는지 확인할 수 있습니다.'),
    ('K9-CW-01', 'catalog_characteristics', 'ACTIVITY', 'BREED', '치와와', '몸집이 작고 귀가 큰 품종입니다. 털이 짧은 유형과 긴 유형이 있으며, 짧은 산책이나 실내 놀이로도 활동할 수 있습니다.'),
    ('K9-CW-01', 'catalog_safe_play', 'PRECAUTION', 'BREED', '치와와', '몸집이 작아 거친 놀이 중 다칠 수 있습니다. 어린아이가 함께 놀 때는 어른이 지켜보고, 산책은 개체가 무리 없이 따라오는 정도로 조절하세요.'),
    ('RP-SN-01', 'catalog_characteristics', 'HUSBANDRY', 'GROUP', '방울뱀류', '방울뱀은 여러 종을 포함하는 독사류의 이름입니다. 많은 종이 위협을 느끼면 꼬리 끝의 방울을 흔들어 소리를 냅니다.'),
    ('RP-SN-01', 'catalog_observation', 'PRECAUTION', 'GROUP', '방울뱀류', '방울 소리가 들리지 않아도 가까이 가지 마세요. 야외에서 발견하면 거리를 두고, 만지거나 직접 포획하지 마세요.'),
    ('RP-LI-02', 'catalog_characteristics', 'HUSBANDRY', 'GROUP', '나무를 타는 이구아나류', '이구아나는 여러 종을 가리키는 이름입니다. 사육 자료에서 다루는 나무를 타는 이구아나의 경우, 가지를 오르거나 높은 자리를 이용합니다.'),
    ('RP-LI-02', 'catalog_enclosure_care', 'PRECAUTION', 'GROUP', '나무를 타는 이구아나류', '먼저 종을 확인한 뒤 성장 후 필요한 공간과 조명·온도 조건을 확인하세요. 나무를 타는 종이라면 바닥 면적과 함께 올라갈 수 있는 높이도 고려해야 합니다.'),
    ('AV-CB-01', 'catalog_characteristics', 'TEMPERAMENT', 'GROUP', '아마존앵무류', '아마존앵무류에는 여러 종이 있으며, 대체로 몸에 녹색 깃털이 많고 머리 주변의 색은 종마다 다릅니다. 큰 소리로 울 수 있어 생활 공간의 소음 여건도 고려해야 합니다.'),
    ('AV-CB-01', 'catalog_bird_care', 'PRECAUTION', 'GROUP', '반려조', '몸을 움직일 공간과 먹이를 찾아보거나 장난감을 탐색할 기회를 마련해 주세요.'),
    ('AV-CB-01', 'catalog_bird_hygiene', 'HEALTH_CARE', 'GROUP', '반려조', '배설물이나 새장 용품을 처리한 뒤에는 손을 씻으세요.'),
    ('AV-SB-02', 'catalog_characteristics', 'TEMPERAMENT', 'GROUP', '핀치류', '핀치는 여러 종류의 작은 새를 가리키는 이름입니다. 반려조로 길러지는 핀치 중에는 손으로 잡거나 만지는 것을 선호하지 않는 종류가 많습니다.'),
    ('AV-SB-02', 'catalog_enclosure_care', 'PRECAUTION', 'GROUP', '핀치류', '새장 안에서 횃대 사이를 오가고 날 수 있는 공간을 확보해 주세요. 여러 마리를 함께 기를 계획이라면 먼저 종과 개체 간의 궁합을 확인하세요.')
) AS v (product_id, fact_key, fact_type, scope_level, scope_subject, summary_text)
JOIN pet_profile pr ON pr.product_id = v.product_id
WHERE NOT EXISTS (
    SELECT 1 FROM pet_fact f WHERE f.product_id = pr.product_id AND f.fact_key = v.fact_key AND f.revision_no = 1
);

-- Supplemental questions are stored as unverified notes without a fact summary or institutional citation.
INSERT INTO pet_fact (product_id, fact_key, fact_type, scope_level, scope_subject, revision_no, verification_status,
    evidence_status, status_note)
SELECT pr.product_id, TRIM(v.fact_key), 'HUSBANDRY', 'GROUP', TRIM(v.scope_subject),
    1, 'UNKNOWN', TRIM(v.evidence_status), TRIM(v.status_note)
FROM (VALUES
    ('FI-SW-01', 'catalog_identity', '해수 엔젤피시류', 'MISSING', '상품의 정확한 종은 확인 중입니다.'),
    ('RP-SN-01', 'catalog_identity', '방울뱀류', 'MISSING', '상품의 정확한 종은 확인 중입니다.'),
    ('RP-LI-02', 'catalog_identity', '이구아나류', 'MISSING', '상품의 정확한 종은 확인 중입니다.'),
    ('AV-CB-01', 'catalog_identity', '아마존앵무류', 'MISSING', '상품의 정확한 종은 확인 중입니다.'),
    ('AV-SB-02', 'catalog_identity', '핀치류', 'MISSING', '상품의 정확한 종은 확인 중입니다.'),
    ('FI-SW-01', 'ai_purchase_questions', '해수 엔젤피시류', 'UNVERIFIED', '판매처에 “정확한 종 이름이 무엇인가요?”와 “현재 수조에서 함께 기르는 생물이 있나요?”를 물어보세요.'),
    ('AV-CB-01', 'ai_purchase_questions', '아마존앵무류', 'UNVERIFIED', '판매처에 “이 개체는 평소 어떤 상황에서 크게 우나요?”와 “어떤 장난감이나 먹이 찾기 활동에 익숙한가요?”를 물어보세요.')
) AS v (product_id, fact_key, scope_subject, evidence_status, status_note)
JOIN pet_profile pr ON pr.product_id = v.product_id
WHERE NOT EXISTS (
    SELECT 1 FROM pet_fact f WHERE f.product_id = pr.product_id AND f.fact_key = v.fact_key AND f.revision_no = 1
);

INSERT INTO pet_fact_source (fact_id, source_id)
SELECT f.fact_id, s.source_id
FROM (VALUES
    ('FI-SW-01', 'catalog_characteristics', 'https://ornamentalfish.org/what-we-do/advice-information/care-sheets/caresheets-marine-fish/how-to-look-after-angelfish/'),
    ('FI-SW-01', 'catalog_aquarium_care', 'https://ornamentalfish.org/what-we-do/advice-information/care-sheets/caresheets-marine-fish/how-to-look-after-angelfish/'),
    ('FI-SW-02', 'catalog_characteristics', 'https://www.floridamuseum.ufl.edu/discover-fish/species-profiles/tiger-shark/'),
    ('FI-SW-02', 'catalog_observation', 'https://www.floridamuseum.ufl.edu/discover-fish/species-profiles/tiger-shark/'),
    ('FI-FW-01', 'catalog_characteristics', 'https://animaldiversity.org/accounts/Cyprinus_carpio/'),
    ('FI-FW-01', 'catalog_characteristics', 'https://ornamentalfish.org/what-we-do/advice-information/care-sheets/caresheets-coldwater-fish/how-to-look-after-pond-fish/'),
    ('FI-FW-01', 'catalog_pond_care', 'https://ornamentalfish.org/what-we-do/advice-information/care-sheets/caresheets-coldwater-fish/how-to-look-after-pond-fish/'),
    ('FI-FW-02', 'catalog_characteristics', 'https://ornamentalfish.org/what-we-do/advice-information/care-sheets/caresheets-coldwater-fish/how-to-look-after-pond-fish/'),
    ('FI-FW-02', 'catalog_characteristics', 'https://www.merckvetmanual.com/all-other-pets/fish/providing-a-home-for-fish'),
    ('FI-FW-02', 'catalog_aquarium_care', 'https://ornamentalfish.org/what-we-do/advice-information/care-sheets/caresheets-coldwater-fish/how-to-look-after-pond-fish/'),
    ('FI-FW-02', 'catalog_aquarium_care', 'https://www.merckvetmanual.com/all-other-pets/fish/providing-a-home-for-fish'),
    ('K9-PO-02', 'catalog_characteristics', 'https://www.akc.org/expert-advice/dog-breeds/poodle-right-for-you/'),
    ('K9-PO-02', 'catalog_coat_and_exercise', 'https://www.akc.org/expert-advice/dog-breeds/poodle-right-for-you/'),
    ('K9-DL-01', 'catalog_characteristics', 'https://www.akc.org/expert-advice/dog-breeds/dalmatian-right-for-you/'),
    ('K9-DL-01', 'catalog_exercise', 'https://www.akc.org/expert-advice/dog-breeds/dalmatian-right-for-you/'),
    ('K9-DL-01', 'catalog_hearing', 'https://www.akc.org/expert-advice/health/deafness-in-dogs/'),
    ('K9-CW-01', 'catalog_characteristics', 'https://www.akc.org/expert-advice/dog-breeds/chihuahua-right-for-you/'),
    ('K9-CW-01', 'catalog_safe_play', 'https://www.akc.org/expert-advice/dog-breeds/chihuahua-right-for-you/'),
    ('RP-SN-01', 'catalog_characteristics', 'https://animals.sandiegozoo.org/animals/rattlesnake'),
    ('RP-SN-01', 'catalog_observation', 'https://animals.sandiegozoo.org/animals/rattlesnake'),
    ('RP-SN-01', 'catalog_observation', 'https://www.cdc.gov/niosh/outdoor-workers/about/venomous-snakes.html'),
    ('RP-LI-02', 'catalog_characteristics', 'https://vcahospitals.com/know-your-pet/iguanas-housing'),
    ('RP-LI-02', 'catalog_enclosure_care', 'https://vcahospitals.com/know-your-pet/iguanas-housing'),
    ('AV-CB-01', 'catalog_characteristics', 'https://www.merckvetmanual.com/bird-owners/choosing-and-taking-care-of-a-pet-bird/choosing-a-pet-bird'),
    ('AV-CB-01', 'catalog_bird_care', 'https://www.merckvetmanual.com/exotic-and-laboratory-animals/pet-birds/overview-of-pet-birds'),
    ('AV-CB-01', 'catalog_bird_hygiene', 'https://www.cdc.gov/healthy-pets/about/birds.html'),
    ('AV-SB-02', 'catalog_characteristics', 'https://vcahospitals.com/know-your-pet/finches'),
    ('AV-SB-02', 'catalog_characteristics', 'https://www.merckvetmanual.com/bird-owners/choosing-and-taking-care-of-a-pet-bird/choosing-a-pet-bird'),
    ('AV-SB-02', 'catalog_enclosure_care', 'https://vcahospitals.com/know-your-pet/finches'),
    ('AV-SB-02', 'catalog_enclosure_care', 'https://www.merckvetmanual.com/exotic-and-laboratory-animals/pet-birds/overview-of-pet-birds')
) AS v (product_id, fact_key, original_url)
JOIN pet_fact f ON f.product_id = v.product_id AND f.fact_key = v.fact_key AND f.revision_no = 1
    AND f.verification_status = 'VERIFIED' AND f.value_origin = 'SOURCE_FACT'
JOIN source_reference s ON s.original_url = TRIM(v.original_url) AND s.revision_no = 1
WHERE NOT EXISTS (
    SELECT 1 FROM pet_fact_source fs WHERE fs.fact_id = f.fact_id AND fs.source_id = s.source_id
);
