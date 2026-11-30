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

-- Bulldog data preview. Execute with auto-commit disabled on a separate file DB.
-- Requires the existing Bulldog profile from bootstrapping. No schema changes.
-- On a live DB, take an offline backup and review conflicts before approval.

INSERT INTO source_reference (original_url, revision_no, institution_name, document_title, checked_on, reuse_terms)
SELECT TRIM(v.url), 1, TRIM(v.institution), TRIM(v.title), DATE '2026-11-22', TRIM(v.terms)
FROM (VALUES
    ('https://www.akc.org/dog-breeds/bulldog/', 'American Kennel Club', 'Bulldog Dog Breed Information', '사실 요약과 링크만 포함. 원문·사진·표의 재사용 조건은 권리자 정책 참고. https://www.akc.org/terms-of-use/'),
    ('https://www.pdsa.org.uk/pet-help-and-advice/looking-after-your-pet/puppies-dogs/medium-dogs/bulldog', 'PDSA', 'Bulldog', '사실 요약과 링크만 포함. 원문·사진·표의 재사용 조건은 권리자 정책 참고. https://www.pdsa.org.uk/terms-conditions/pdsa-terms-conditions'),
    ('https://www.rspca.org.uk/adviceandwelfare/pets/genetics/caring/dogs', 'RSPCA', 'How to Care for Dogs with Brachycephaly', '사실 요약과 링크만 포함. 원문·사진·표의 재사용 조건은 권리자 정책 참고. https://www.rspca.org.uk/utilities/termsandconditions/copyrightandtrademarks'),
    ('https://www.merckvetmanual.com/multimedia/table/what-is-a-brachycephalic-dog-breed', 'Merck Veterinary Manual', 'What Is a Brachycephalic Dog Breed?', '사실 요약과 링크만 포함. 원문·사진·표의 재사용 조건은 권리자 정책 참고. https://www.merckvetmanual.com/resourcespages/permissions')
) AS v (url, institution, title, terms)
WHERE NOT EXISTS (SELECT 1 FROM source_reference s WHERE s.original_url = TRIM(v.url) AND s.revision_no = 1);

INSERT INTO pet_fact (product_id, fact_key, fact_type, scope_level, scope_subject, revision_no, verification_status, summary_text)
SELECT p.productid, TRIM(v.fact_key), TRIM(v.fact_type), 'BREED', pr.breed_name, 1, 'VERIFIED', TRIM(v.summary)
FROM (VALUES
    ('breed_intro', 'HUSBANDRY', '몸이 낮고 다부지며 주둥이가 짧은 개 품종이다.', 'https://www.akc.org/dog-breeds/bulldog/'),
    ('temperament', 'TEMPERAMENT', '다정하고 온순한 성향으로 소개된다. 행동은 개체마다 다를 수 있다.', 'https://www.pdsa.org.uk/pet-help-and-advice/looking-after-your-pet/puppies-dogs/medium-dogs/bulldog'),
    ('lifespan', 'LIFESPAN', 'PDSA 자료에서는 평균 수명을 10년 미만으로 제시한다.', 'https://www.pdsa.org.uk/pet-help-and-advice/looking-after-your-pet/puppies-dogs/medium-dogs/bulldog'),
    ('coat_and_folds', 'HUSBANDRY', '짧은 털은 주기적으로 빗질하고 얼굴 주름은 매일 청결하게 관리한다.', 'https://www.pdsa.org.uk/pet-help-and-advice/looking-after-your-pet/puppies-dogs/medium-dogs/bulldog'),
    ('indoor_climate', 'HUSBANDRY', '더운 날에는 서늘한 실내에 머물 수 있게 하고 신선한 물을 충분히 제공한다. 한낮의 더위에는 산책을 피한다.', 'https://www.rspca.org.uk/adviceandwelfare/pets/genetics/caring/dogs'),
    ('steady_exercise', 'ACTIVITY', '규칙적이고 무리 없는 운동으로 체력을 유지하되 과열이나 호흡 부담에 주의한다.', 'https://www.rspca.org.uk/adviceandwelfare/pets/genetics/caring/dogs'),
    ('short_muzzle_health', 'HEALTH_CARE', '짧은 주둥이와 관련해 호흡기·치아·눈 문제가 생길 가능성이 있다.', 'https://www.merckvetmanual.com/multimedia/table/what-is-a-brachycephalic-dog-breed'),
    ('before_adopting', 'PRECAUTION', '입양이나 분양 전 동물의 건강과 돌봄 이력을 확인할 수 있는 책임 있는 출처인지 살펴본다.', 'https://www.pdsa.org.uk/pet-help-and-advice/looking-after-your-pet/puppies-dogs/medium-dogs/bulldog')
) AS v (fact_key, fact_type, summary, url)
JOIN pet_profile pr ON pr.product_id = 'K9-BD-01' AND pr.breed_name = 'Bulldog' AND pr.animal_group = 'DOGS'
JOIN product p ON p.productid = pr.product_id AND p.name = 'Bulldog' AND p.category = 'DOGS'
JOIN source_reference s ON s.original_url = TRIM(v.url) AND s.revision_no = 1 AND s.checked_on = DATE '2026-11-22'
WHERE NOT EXISTS (SELECT 1 FROM pet_fact f WHERE f.product_id = p.productid AND f.fact_key = TRIM(v.fact_key));

INSERT INTO pet_fact_source (fact_id, source_id)
SELECT f.fact_id, s.source_id
FROM (VALUES
    ('breed_intro', 'HUSBANDRY', '몸이 낮고 다부지며 주둥이가 짧은 개 품종이다.', 'https://www.akc.org/dog-breeds/bulldog/'),
    ('temperament', 'TEMPERAMENT', '다정하고 온순한 성향으로 소개된다. 행동은 개체마다 다를 수 있다.', 'https://www.pdsa.org.uk/pet-help-and-advice/looking-after-your-pet/puppies-dogs/medium-dogs/bulldog'),
    ('lifespan', 'LIFESPAN', 'PDSA 자료에서는 평균 수명을 10년 미만으로 제시한다.', 'https://www.pdsa.org.uk/pet-help-and-advice/looking-after-your-pet/puppies-dogs/medium-dogs/bulldog'),
    ('coat_and_folds', 'HUSBANDRY', '짧은 털은 주기적으로 빗질하고 얼굴 주름은 매일 청결하게 관리한다.', 'https://www.pdsa.org.uk/pet-help-and-advice/looking-after-your-pet/puppies-dogs/medium-dogs/bulldog'),
    ('indoor_climate', 'HUSBANDRY', '더운 날에는 서늘한 실내에 머물 수 있게 하고 신선한 물을 충분히 제공한다. 한낮의 더위에는 산책을 피한다.', 'https://www.rspca.org.uk/adviceandwelfare/pets/genetics/caring/dogs'),
    ('steady_exercise', 'ACTIVITY', '규칙적이고 무리 없는 운동으로 체력을 유지하되 과열이나 호흡 부담에 주의한다.', 'https://www.rspca.org.uk/adviceandwelfare/pets/genetics/caring/dogs'),
    ('short_muzzle_health', 'HEALTH_CARE', '짧은 주둥이와 관련해 호흡기·치아·눈 문제가 생길 가능성이 있다.', 'https://www.merckvetmanual.com/multimedia/table/what-is-a-brachycephalic-dog-breed'),
    ('before_adopting', 'PRECAUTION', '입양이나 분양 전 동물의 건강과 돌봄 이력을 확인할 수 있는 책임 있는 출처인지 살펴본다.', 'https://www.pdsa.org.uk/pet-help-and-advice/looking-after-your-pet/puppies-dogs/medium-dogs/bulldog')
) AS v (fact_key, fact_type, summary, url)
JOIN pet_profile pr ON pr.product_id = 'K9-BD-01' AND pr.breed_name = 'Bulldog' AND pr.animal_group = 'DOGS'
JOIN product p ON p.productid = pr.product_id AND p.name = 'Bulldog' AND p.category = 'DOGS'
JOIN source_reference s ON s.original_url = TRIM(v.url) AND s.revision_no = 1 AND s.checked_on = DATE '2026-11-22'
JOIN pet_fact f ON f.product_id = p.productid AND f.fact_key = TRIM(v.fact_key) AND f.revision_no = 1
    AND f.fact_type = TRIM(v.fact_type) AND f.scope_level = 'BREED' AND f.scope_subject = pr.breed_name
    AND f.verification_status = 'VERIFIED' AND f.summary_text = TRIM(v.summary)
WHERE NOT EXISTS (SELECT 1 FROM pet_fact_source fs WHERE fs.fact_id = f.fact_id AND fs.source_id = s.source_id)
  AND NOT EXISTS (SELECT 1 FROM pet_fact newer
      WHERE newer.product_id = f.product_id AND newer.fact_key = f.fact_key AND newer.revision_no > f.revision_no);
