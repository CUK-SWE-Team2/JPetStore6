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

-- Approval preview. Execute the entire UTF-8 script in a single JDBC transaction.
-- Requires the existing pet-detail schema. No DDL, deletes, or updates.
-- Additive only: leave an existing fact key (any revision) and existing profile untouched.

INSERT INTO pet_profile (product_id, animal_group, species_scientific_name, breed_name)
SELECT p.productid, TRIM(v.animal_group), TRIM(v.species_name), TRIM(v.breed_name)
FROM (VALUES
    ('K9-CW-01', 'DOGS', 'Chihuahua', 'Canis familiaris', 'Chihuahua'),
    ('FI-FW-02', 'FISH', 'Goldfish', 'Carassius auratus', CAST(NULL AS VARCHAR(120))),
    ('K9-BD-01', 'DOGS', 'Bulldog', 'Canis familiaris', 'Bulldog'),
    ('FL-DSH-01', 'CATS', 'Manx', 'Felis catus', 'Manx'),
    ('FL-DLH-02', 'CATS', 'Persian', 'Felis catus', 'Persian')
) AS v (product_id, animal_group, product_name, species_name, breed_name)
JOIN product p ON p.productid = v.product_id AND p.category = v.animal_group AND p.name = v.product_name
WHERE NOT EXISTS (SELECT 1 FROM pet_profile pr WHERE pr.product_id = p.productid);

INSERT INTO source_reference (original_url, revision_no, institution_name, document_title, checked_on, reuse_terms)
SELECT TRIM(v.original_url), v.revision_no, TRIM(v.institution_name), TRIM(v.document_title),
    DATE '2026-11-22', TRIM(v.reuse_terms)
FROM (VALUES
    ('https://www.akc.org/expert-advice/dog-breeds/chihuahua-right-for-you/', 1, 'American Kennel Club', 'Is the Chihuahua the Right Breed for Your Lifestyle?', '사실 요약·출처 링크만 포함. 원문·이미지·표 재사용 조건은 권리자 정책 확인. https://www.akc.org/terms-of-use/'),
    ('https://www.akc.org/expert-advice/dog-breeds/bulldog-right-for-you/', 2, 'American Kennel Club', 'Is the Bulldog the Right Dog Breed for Your Lifestyle?', '사실 요약·출처 링크만 포함. 원문·이미지·표 재사용 조건은 권리자 정책 확인. https://www.akc.org/terms-of-use/'),
    ('https://cfa.org/breed/manx/', 2, 'The Cat Fanciers’ Association', 'Manx', '사실 요약·출처 링크만 포함. 원문·이미지·표 재사용 조건은 권리자 정책 확인. https://cfa.org/terms-of-use/'),
    ('https://cfa.org/breed/persian/', 2, 'The Cat Fanciers’ Association', 'Persian', '사실 요약·출처 링크만 포함. 원문·이미지·표 재사용 조건은 권리자 정책 확인. https://cfa.org/terms-of-use/'),
    ('https://education.rspca.org.uk/en/web/rspca/adviceandwelfare/pets/fish/environment', 1, 'RSPCA', 'Choosing an Aquarium for Pet Fish', '사실 요약·출처 링크만 포함. 원문·이미지·표 재사용 조건은 권리자 정책 확인. https://www.rspca.org.uk/utilities/termsandconditions/copyrightandtrademarks'),
    ('https://www.merckvetmanual.com/all-other-pets/fish/routine-health-care-of-fish', 1, 'Merck Veterinary Manual', 'Routine Health Care of Fish', '사실 요약·출처 링크만 포함. 원문·이미지·표 재사용 조건은 권리자 정책 확인. https://www.merckvetmanual.com/resourcespages/permissions'),
    ('https://www.cdc.gov/healthy-pets/about/fish.html', 1, 'Centers for Disease Control and Prevention', 'Fish', '사실 요약·출처 링크만 포함. 원문·이미지·표 재사용 조건은 권리자 정책 확인. https://www.cdc.gov/other/agencymaterials.html')
) AS v (original_url, revision_no, institution_name, document_title, reuse_terms)
WHERE NOT EXISTS (
    SELECT 1 FROM source_reference s WHERE s.original_url = TRIM(v.original_url) AND s.revision_no = v.revision_no
);

INSERT INTO pet_fact (product_id, fact_key, fact_type, scope_level, scope_subject, revision_no,
    verification_status, summary_text)
SELECT p.productid, TRIM(v.fact_key), TRIM(v.fact_type), TRIM(v.scope_level), TRIM(v.scope_subject),
    1, 'VERIFIED', TRIM(v.summary_text)
FROM (VALUES
    ('K9-CW-01', 'DOGS', 'Chihuahua', 'Canis familiaris', 'Chihuahua', 'coat_care', 'HUSBANDRY', 'BREED', 'Chihuahua', '단모형과 장모형의 관리가 다르다. 장모형은 털이 엉키지 않도록 매주 빗질한다.', 'https://www.akc.org/expert-advice/dog-breeds/chihuahua-right-for-you/', 1),
    ('K9-CW-01', 'DOGS', 'Chihuahua', 'Canis familiaris', 'Chihuahua', 'training_positive', 'HUSBANDRY', 'BREED', 'Chihuahua', '보상을 활용하는 훈련에 잘 반응하는 경향이 있다.', 'https://www.akc.org/expert-advice/dog-breeds/chihuahua-right-for-you/', 1),
    ('K9-CW-01', 'DOGS', 'Chihuahua', 'Canis familiaris', 'Chihuahua', 'rough_play', 'PRECAUTION', 'BREED', 'Chihuahua', '체구가 작아 거친 놀이 중 다칠 수 있다는 점을 고려한다.', 'https://www.akc.org/expert-advice/dog-breeds/chihuahua-right-for-you/', 1),
    ('FI-FW-02', 'FISH', 'Goldfish', 'Carassius auratus', CAST(NULL AS VARCHAR(120)), 'aquarium_space', 'HUSBANDRY', 'SPECIES', 'Carassius auratus', '작은 장식용 어항은 금붕어의 성장 공간과 안정적인 수질을 확보하기 어렵다.', 'https://education.rspca.org.uk/en/web/rspca/adviceandwelfare/pets/fish/environment', 1),
    ('FI-FW-02', 'FISH', 'Goldfish', 'Carassius auratus', CAST(NULL AS VARCHAR(120)), 'water_tests', 'HEALTH_CARE', 'GROUP', 'FISH', '관상어의 예방 관리에는 수질 검사와 정기적인 물갈이 및 여과기 관리가 포함된다.', 'https://www.merckvetmanual.com/all-other-pets/fish/routine-health-care-of-fish', 1),
    ('FI-FW-02', 'FISH', 'Goldfish', 'Carassius auratus', CAST(NULL AS VARCHAR(120)), 'tank_hygiene', 'PRECAUTION', 'GROUP', 'FISH', '먹이를 주거나 수조와 그 안의 용품을 만진 뒤 손을 씻는다.', 'https://www.cdc.gov/healthy-pets/about/fish.html', 1),
    ('K9-BD-01', 'DOGS', 'Bulldog', 'Canis familiaris', 'Bulldog', 'early_socialization', 'HUSBANDRY', 'BREED', 'Bulldog', '어릴 때부터 사회화와 기본 훈련을 시작한다.', 'https://www.akc.org/expert-advice/dog-breeds/bulldog-right-for-you/', 2),
    ('FL-DSH-01', 'CATS', 'Manx', 'Felis catus', 'Manx', 'settling_with_new_people', 'TEMPERAMENT', 'BREED', 'Manx', '가족과 강한 유대를 형성하는 경향이 있고 낯선 사람에게 적응하는 데 시간이 걸릴 수 있다.', 'https://cfa.org/breed/manx/', 2),
    ('FL-DLH-02', 'CATS', 'Persian', 'Felis catus', 'Persian', 'face_conformation', 'PRECAUTION', 'BREED', 'Persian', 'CFA는 콧구멍이 유난히 좁았던 페르시안에서 호흡 문제가 발생한 사례를 설명한다.', 'https://cfa.org/breed/persian/', 2)
) AS v (product_id, animal_group, product_name, species_name, breed_name, fact_key, fact_type, scope_level, scope_subject, summary_text, original_url, source_revision)
JOIN product p ON p.productid = v.product_id AND p.category = v.animal_group AND p.name = v.product_name
JOIN pet_profile pr ON pr.product_id = p.productid
    AND pr.animal_group = v.animal_group AND pr.species_scientific_name = v.species_name
    AND pr.breed_name IS NOT DISTINCT FROM TRIM(v.breed_name)
JOIN source_reference s ON s.original_url = TRIM(v.original_url) AND s.revision_no = v.source_revision
    AND s.checked_on = DATE '2026-11-22'
WHERE NOT EXISTS (
    SELECT 1 FROM pet_fact f WHERE f.product_id = p.productid AND f.fact_key = TRIM(v.fact_key)
);

INSERT INTO pet_fact_source (fact_id, source_id)
SELECT f.fact_id, s.source_id
FROM (VALUES
    ('K9-CW-01', 'DOGS', 'Chihuahua', 'Canis familiaris', 'Chihuahua', 'coat_care', 'HUSBANDRY', 'BREED', 'Chihuahua', '단모형과 장모형의 관리가 다르다. 장모형은 털이 엉키지 않도록 매주 빗질한다.', 'https://www.akc.org/expert-advice/dog-breeds/chihuahua-right-for-you/', 1),
    ('K9-CW-01', 'DOGS', 'Chihuahua', 'Canis familiaris', 'Chihuahua', 'training_positive', 'HUSBANDRY', 'BREED', 'Chihuahua', '보상을 활용하는 훈련에 잘 반응하는 경향이 있다.', 'https://www.akc.org/expert-advice/dog-breeds/chihuahua-right-for-you/', 1),
    ('K9-CW-01', 'DOGS', 'Chihuahua', 'Canis familiaris', 'Chihuahua', 'rough_play', 'PRECAUTION', 'BREED', 'Chihuahua', '체구가 작아 거친 놀이 중 다칠 수 있다는 점을 고려한다.', 'https://www.akc.org/expert-advice/dog-breeds/chihuahua-right-for-you/', 1),
    ('FI-FW-02', 'FISH', 'Goldfish', 'Carassius auratus', CAST(NULL AS VARCHAR(120)), 'aquarium_space', 'HUSBANDRY', 'SPECIES', 'Carassius auratus', '작은 장식용 어항은 금붕어의 성장 공간과 안정적인 수질을 확보하기 어렵다.', 'https://education.rspca.org.uk/en/web/rspca/adviceandwelfare/pets/fish/environment', 1),
    ('FI-FW-02', 'FISH', 'Goldfish', 'Carassius auratus', CAST(NULL AS VARCHAR(120)), 'water_tests', 'HEALTH_CARE', 'GROUP', 'FISH', '관상어의 예방 관리에는 수질 검사와 정기적인 물갈이 및 여과기 관리가 포함된다.', 'https://www.merckvetmanual.com/all-other-pets/fish/routine-health-care-of-fish', 1),
    ('FI-FW-02', 'FISH', 'Goldfish', 'Carassius auratus', CAST(NULL AS VARCHAR(120)), 'tank_hygiene', 'PRECAUTION', 'GROUP', 'FISH', '먹이를 주거나 수조와 그 안의 용품을 만진 뒤 손을 씻는다.', 'https://www.cdc.gov/healthy-pets/about/fish.html', 1),
    ('K9-BD-01', 'DOGS', 'Bulldog', 'Canis familiaris', 'Bulldog', 'early_socialization', 'HUSBANDRY', 'BREED', 'Bulldog', '어릴 때부터 사회화와 기본 훈련을 시작한다.', 'https://www.akc.org/expert-advice/dog-breeds/bulldog-right-for-you/', 2),
    ('FL-DSH-01', 'CATS', 'Manx', 'Felis catus', 'Manx', 'settling_with_new_people', 'TEMPERAMENT', 'BREED', 'Manx', '가족과 강한 유대를 형성하는 경향이 있고 낯선 사람에게 적응하는 데 시간이 걸릴 수 있다.', 'https://cfa.org/breed/manx/', 2),
    ('FL-DLH-02', 'CATS', 'Persian', 'Felis catus', 'Persian', 'face_conformation', 'PRECAUTION', 'BREED', 'Persian', 'CFA는 콧구멍이 유난히 좁았던 페르시안에서 호흡 문제가 발생한 사례를 설명한다.', 'https://cfa.org/breed/persian/', 2)
) AS v (product_id, animal_group, product_name, species_name, breed_name, fact_key, fact_type, scope_level, scope_subject, summary_text, original_url, source_revision)
JOIN product p ON p.productid = v.product_id AND p.category = v.animal_group AND p.name = v.product_name
JOIN pet_profile pr ON pr.product_id = p.productid
    AND pr.animal_group = v.animal_group AND pr.species_scientific_name = v.species_name
    AND pr.breed_name IS NOT DISTINCT FROM TRIM(v.breed_name)
JOIN pet_fact f ON f.product_id = p.productid AND f.fact_key = TRIM(v.fact_key) AND f.revision_no = 1
    AND f.verification_status = 'VERIFIED' AND f.summary_text = TRIM(v.summary_text)
    AND f.fact_type = TRIM(v.fact_type) AND f.scope_level = TRIM(v.scope_level) AND f.scope_subject = TRIM(v.scope_subject)
JOIN source_reference s ON s.original_url = TRIM(v.original_url) AND s.revision_no = v.source_revision
    AND s.checked_on = DATE '2026-11-22'
WHERE NOT EXISTS (SELECT 1 FROM pet_fact_source fs WHERE fs.fact_id = f.fact_id AND fs.source_id = s.source_id)
  AND NOT EXISTS (SELECT 1 FROM pet_fact newer
      WHERE newer.product_id = f.product_id AND newer.fact_key = f.fact_key AND newer.revision_no > f.revision_no);
