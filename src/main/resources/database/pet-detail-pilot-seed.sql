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

-- Pilot seed for HSQLDB 2.7.4. Apply pet-detail-schema.sql first.
-- Run in one transaction using a single loader. Save/read this file as UTF-8.
-- Existing revisions remain intact. A content change requires a new revision.
-- Verification record and intended catalog mappings: design/pet-detail-pilot-review.md.

INSERT INTO pet_profile (product_id, animal_group, species_scientific_name, breed_name)
SELECT p.productid, TRIM(v.animal_group), TRIM(v.scientific_name), TRIM(v.breed)
FROM (VALUES
    ('K9-BD-01', 'DOGS', 'Canis familiaris', 'Bulldog'),
    ('K9-RT-01', 'DOGS', 'Canis familiaris', 'Golden Retriever'),
    ('K9-RT-02', 'DOGS', 'Canis familiaris', 'Labrador Retriever'),
    ('FL-DSH-01', 'CATS', 'Felis catus', 'Manx'),
    ('FL-DLH-02', 'CATS', 'Felis catus', 'Persian')
) AS v (product_id, animal_group, scientific_name, breed)
JOIN product p ON p.productid = v.product_id AND p.category = v.animal_group AND p.name = v.breed
WHERE NOT EXISTS (SELECT 1 FROM pet_profile pr WHERE pr.product_id = p.productid);

INSERT INTO source_reference (original_url, revision_no, institution_name, document_title, checked_on, reuse_terms)
SELECT TRIM(v.original_url), 1, TRIM(v.institution_name), TRIM(v.document_title),
    DATE '2026-11-21', TRIM(v.reuse_terms)
FROM (VALUES
    ('https://www.akc.org/expert-advice/dog-breeds/bulldog-right-for-you/', 'American Kennel Club', 'Is the Bulldog the Right Dog Breed for Your Lifestyle?', 'AKC 및 권리자의 콘텐츠 재사용이 제한됨. 원문·사진·로고 미수록. https://www.akc.org/terms-of-use/'),
    ('https://www.akc.org/expert-advice/dog-breeds/golden-retriever-right-for-you/', 'American Kennel Club', 'Is the Golden Retriever the Right Dog Breed for You?', 'AKC 및 권리자의 콘텐츠 재사용이 제한됨. 원문·사진·로고 미수록. https://www.akc.org/terms-of-use/'),
    ('https://www.akc.org/expert-advice/dog-breeds/labrador-retriever-right-for-you/', 'American Kennel Club', 'Is the Labrador Retriever the Right Dog Breed for You?', 'AKC 및 권리자의 콘텐츠 재사용이 제한됨. 원문·사진·로고 미수록. https://www.akc.org/terms-of-use/'),
    ('https://cfa.org/breed/persian/', 'The Cat Fanciers’ Association', 'Persian', 'CFA 또는 권리자의 서면 허가 없이 자료 복제 제한. 원문·사진·로고 미수록. https://cfa.org/terms-of-use/'),
    ('https://cfa.org/breed/manx/', 'The Cat Fanciers’ Association', 'Manx', 'CFA 또는 권리자의 서면 허가 없이 자료 복제 제한. 원문·사진·로고 미수록. https://cfa.org/terms-of-use/'),
    ('https://www.merckvetmanual.com/cat-owners/brain-spinal-cord-and-nerve-disorders-of-cats/congenital-and-inherited-disorders-of-the-nervous-system-in-cats', 'Merck Veterinary Manual', 'Congenital and Inherited Disorders of the Nervous System in Cats', '원문·사진 등 재사용은 권한 확인 필요. 원문·사진·로고 미수록. https://www.merckvetmanual.com/resourcespages/permissions'),
    ('https://www.rspca.org.uk/getinvolved/campaign/borntosuffer', 'RSPCA', 'Help End Breeding of Flat-Faced Animals', '개인 학습 및 지정 자료의 교육 예외에 조건이 있음. 원문·사진·로고 미수록. https://www.rspca.org.uk/utilities/termsandconditions/copyrightandtrademarks'),
    ('https://www.cdc.gov/healthy-pets/about/', 'Centers for Disease Control and Prevention', 'Ways to Stay Healthy Around Animals', '공개영역 자료에도 출처·비보증 표시 조건이 있으며 제3자 자료는 별도 권리 확인 필요. 사진·로고 미수록. https://www.cdc.gov/other/agencymaterials.html')
) AS v (original_url, institution_name, document_title, reuse_terms)
WHERE NOT EXISTS (
    SELECT 1 FROM source_reference s WHERE s.original_url = v.original_url AND s.revision_no = 1
);

INSERT INTO pet_fact (product_id, fact_key, fact_type, scope_level, scope_subject,
    revision_no, verification_status, summary_text, status_note)
SELECT p.productid, TRIM(v.fact_key), TRIM(v.fact_type), TRIM(v.scope_level), TRIM(v.scope_subject), 1,
    TRIM(CASE WHEN v.summary_text IS NULL THEN 'UNKNOWN' ELSE 'VERIFIED' END),
    TRIM(v.summary_text), CASE WHEN v.summary_text IS NULL THEN '팀 관리 난이도 기준 및 품종별 평가 확인 필요' ELSE NULL END
FROM (VALUES
    ('K9-BD-01', 'DOGS', 'Bulldog', 'exercise', 'ACTIVITY', 'BREED', 'Bulldog', '짧은 산책을 중심으로 무리하지 않는 운동을 한다.'),
    ('K9-BD-01', 'DOGS', 'Bulldog', 'breathing_heat', 'PRECAUTION', 'BREED', 'Bulldog', '짧은 주둥이와 관련된 호흡 및 체온 조절 문제가 생길 수 있다. 더운 환경에서는 특히 주의가 필요하다.'),
    ('K9-BD-01', 'DOGS', 'Bulldog', 'handwashing', 'PRECAUTION', 'GROUP', 'DOGS', '동물과 접촉하거나 먹이와 배설물을 처리한 뒤에는 흐르는 물과 비누로 손을 씻는다.'),
    ('K9-BD-01', 'DOGS', 'Bulldog', 'care_difficulty', 'CARE_DIFFICULTY', 'BREED', 'Bulldog', CAST(NULL AS VARCHAR(2000))),
    ('K9-RT-01', 'DOGS', 'Golden Retriever', 'exercise', 'ACTIVITY', 'BREED', 'Golden Retriever', '매일 신체 활동과 놀이 시간을 마련한다.'),
    ('K9-RT-01', 'DOGS', 'Golden Retriever', 'coat_care', 'HUSBANDRY', 'BREED', 'Golden Retriever', '정기적으로 빗질하고 털이 많이 빠지는 시기에는 빗질 횟수를 늘린다.'),
    ('K9-RT-01', 'DOGS', 'Golden Retriever', 'lifespan', 'LIFESPAN', 'BREED', 'Golden Retriever', 'AKC가 소개하는 일반적인 수명 범위는 10~12년이다.'),
    ('K9-RT-01', 'DOGS', 'Golden Retriever', 'handwashing', 'PRECAUTION', 'GROUP', 'DOGS', '동물과 접촉하거나 먹이와 배설물을 처리한 뒤에는 흐르는 물과 비누로 손을 씻는다.'),
    ('K9-RT-01', 'DOGS', 'Golden Retriever', 'care_difficulty', 'CARE_DIFFICULTY', 'BREED', 'Golden Retriever', CAST(NULL AS VARCHAR(2000))),
    ('K9-RT-02', 'DOGS', 'Labrador Retriever', 'exercise', 'ACTIVITY', 'BREED', 'Labrador Retriever', '매일 운동할 기회를 마련한다.'),
    ('K9-RT-02', 'DOGS', 'Labrador Retriever', 'coat_care', 'HUSBANDRY', 'BREED', 'Labrador Retriever', '촘촘한 이중모에서 털이 빠지므로 꾸준히 빗질한다.'),
    ('K9-RT-02', 'DOGS', 'Labrador Retriever', 'lifespan', 'LIFESPAN', 'BREED', 'Labrador Retriever', 'AKC가 제시한 기대 수명은 11~13년이다.'),
    ('K9-RT-02', 'DOGS', 'Labrador Retriever', 'handwashing', 'PRECAUTION', 'GROUP', 'DOGS', '동물과 접촉하거나 먹이와 배설물을 처리한 뒤에는 흐르는 물과 비누로 손을 씻는다.'),
    ('K9-RT-02', 'DOGS', 'Labrador Retriever', 'care_difficulty', 'CARE_DIFFICULTY', 'BREED', 'Labrador Retriever', CAST(NULL AS VARCHAR(2000))),
    ('FL-DSH-01', 'CATS', 'Manx', 'temperament', 'TEMPERAMENT', 'BREED', 'Manx', '사람과 함께 노는 데 관심을 보이는 품종으로, 물건을 가져오는 놀이 같은 상호작용을 즐기는 경향이 있다.'),
    ('FL-DSH-01', 'CATS', 'Manx', 'spinal_risk', 'HEALTH_CARE', 'BREED', 'Manx', '맨크스에서 잠재성 척추 이분증이 보고된다. 이 질환이 있는 개체는 배뇨·배변 조절이나 뒷다리 기능에 문제가 생길 수 있다.'),
    ('FL-DSH-01', 'CATS', 'Manx', 'handwashing', 'PRECAUTION', 'GROUP', 'CATS', '동물과 접촉하거나 먹이와 배설물을 처리한 뒤에는 흐르는 물과 비누로 손을 씻는다.'),
    ('FL-DSH-01', 'CATS', 'Manx', 'care_difficulty', 'CARE_DIFFICULTY', 'BREED', 'Manx', CAST(NULL AS VARCHAR(2000))),
    ('FL-DLH-02', 'CATS', 'Persian', 'temperament', 'TEMPERAMENT', 'BREED', 'Persian', 'CFA는 비교적 차분하고 안정된 성향의 품종으로 소개한다.'),
    ('FL-DLH-02', 'CATS', 'Persian', 'coat_care', 'HUSBANDRY', 'BREED', 'Persian', '털이 뭉치거나 엉키는 것을 줄이려면 정기적인 빗질이 필요하다.'),
    ('FL-DLH-02', 'CATS', 'Persian', 'handwashing', 'PRECAUTION', 'GROUP', 'CATS', '동물과 접촉하거나 먹이와 배설물을 처리한 뒤에는 흐르는 물과 비누로 손을 씻는다.'),
    ('FL-DLH-02', 'CATS', 'Persian', 'care_difficulty', 'CARE_DIFFICULTY', 'BREED', 'Persian', CAST(NULL AS VARCHAR(2000)))
) AS v (product_id, animal_group, breed, fact_key, fact_type, scope_level, scope_subject, summary_text)
JOIN product p ON p.productid = v.product_id AND p.category = v.animal_group AND p.name = v.breed
JOIN pet_profile pr ON pr.product_id = p.productid AND pr.animal_group = v.animal_group AND pr.breed_name = v.breed
WHERE NOT EXISTS (
    SELECT 1 FROM pet_fact f WHERE f.product_id = v.product_id AND f.fact_key = v.fact_key AND f.revision_no = 1
);

INSERT INTO pet_fact_source (fact_id, source_id)
SELECT f.fact_id, s.source_id
FROM (VALUES
    ('K9-BD-01', 'exercise', 'https://www.akc.org/expert-advice/dog-breeds/bulldog-right-for-you/', '짧은 산책을 중심으로 무리하지 않는 운동을 한다.'),
    ('K9-BD-01', 'breathing_heat', 'https://www.akc.org/expert-advice/dog-breeds/bulldog-right-for-you/', '짧은 주둥이와 관련된 호흡 및 체온 조절 문제가 생길 수 있다. 더운 환경에서는 특히 주의가 필요하다.'),
    ('K9-BD-01', 'breathing_heat', 'https://www.rspca.org.uk/getinvolved/campaign/borntosuffer', '짧은 주둥이와 관련된 호흡 및 체온 조절 문제가 생길 수 있다. 더운 환경에서는 특히 주의가 필요하다.'),
    ('K9-BD-01', 'handwashing', 'https://www.cdc.gov/healthy-pets/about/', '동물과 접촉하거나 먹이와 배설물을 처리한 뒤에는 흐르는 물과 비누로 손을 씻는다.'),
    ('K9-RT-01', 'exercise', 'https://www.akc.org/expert-advice/dog-breeds/golden-retriever-right-for-you/', '매일 신체 활동과 놀이 시간을 마련한다.'),
    ('K9-RT-01', 'coat_care', 'https://www.akc.org/expert-advice/dog-breeds/golden-retriever-right-for-you/', '정기적으로 빗질하고 털이 많이 빠지는 시기에는 빗질 횟수를 늘린다.'),
    ('K9-RT-01', 'lifespan', 'https://www.akc.org/expert-advice/dog-breeds/golden-retriever-right-for-you/', 'AKC가 소개하는 일반적인 수명 범위는 10~12년이다.'),
    ('K9-RT-01', 'handwashing', 'https://www.cdc.gov/healthy-pets/about/', '동물과 접촉하거나 먹이와 배설물을 처리한 뒤에는 흐르는 물과 비누로 손을 씻는다.'),
    ('K9-RT-02', 'exercise', 'https://www.akc.org/expert-advice/dog-breeds/labrador-retriever-right-for-you/', '매일 운동할 기회를 마련한다.'),
    ('K9-RT-02', 'coat_care', 'https://www.akc.org/expert-advice/dog-breeds/labrador-retriever-right-for-you/', '촘촘한 이중모에서 털이 빠지므로 꾸준히 빗질한다.'),
    ('K9-RT-02', 'lifespan', 'https://www.akc.org/expert-advice/dog-breeds/labrador-retriever-right-for-you/', 'AKC가 제시한 기대 수명은 11~13년이다.'),
    ('K9-RT-02', 'handwashing', 'https://www.cdc.gov/healthy-pets/about/', '동물과 접촉하거나 먹이와 배설물을 처리한 뒤에는 흐르는 물과 비누로 손을 씻는다.'),
    ('FL-DSH-01', 'temperament', 'https://cfa.org/breed/manx/', '사람과 함께 노는 데 관심을 보이는 품종으로, 물건을 가져오는 놀이 같은 상호작용을 즐기는 경향이 있다.'),
    ('FL-DSH-01', 'spinal_risk', 'https://www.merckvetmanual.com/cat-owners/brain-spinal-cord-and-nerve-disorders-of-cats/congenital-and-inherited-disorders-of-the-nervous-system-in-cats', '맨크스에서 잠재성 척추 이분증이 보고된다. 이 질환이 있는 개체는 배뇨·배변 조절이나 뒷다리 기능에 문제가 생길 수 있다.'),
    ('FL-DSH-01', 'handwashing', 'https://www.cdc.gov/healthy-pets/about/', '동물과 접촉하거나 먹이와 배설물을 처리한 뒤에는 흐르는 물과 비누로 손을 씻는다.'),
    ('FL-DLH-02', 'temperament', 'https://cfa.org/breed/persian/', 'CFA는 비교적 차분하고 안정된 성향의 품종으로 소개한다.'),
    ('FL-DLH-02', 'coat_care', 'https://cfa.org/breed/persian/', '털이 뭉치거나 엉키는 것을 줄이려면 정기적인 빗질이 필요하다.'),
    ('FL-DLH-02', 'handwashing', 'https://www.cdc.gov/healthy-pets/about/', '동물과 접촉하거나 먹이와 배설물을 처리한 뒤에는 흐르는 물과 비누로 손을 씻는다.')
) AS v (product_id, fact_key, original_url, expected_summary)
JOIN pet_fact f ON f.product_id = v.product_id AND f.fact_key = v.fact_key AND f.revision_no = 1
    AND f.verification_status = 'VERIFIED' AND f.summary_text = TRIM(v.expected_summary)
JOIN source_reference s ON s.original_url = TRIM(v.original_url) AND s.revision_no = 1
WHERE NOT EXISTS (
    SELECT 1 FROM pet_fact_source fs WHERE fs.fact_id = f.fact_id AND fs.source_id = s.source_id
);
