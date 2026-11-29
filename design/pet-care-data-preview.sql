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

-- Approval required. Apply the metadata schema first, then run as one UTF-8 data transaction.
-- Requires the previously approved 16-product catalog seed and fact-source links.

UPDATE source_reference SET source_type = 'OFFICIAL'
WHERE source_type IS NULL AND (
    original_url LIKE 'https://www.akc.org/%' OR original_url LIKE 'https://cfa.org/%'
    OR original_url LIKE 'https://www.merckvetmanual.com/%' OR original_url LIKE 'https://www.cdc.gov/%'
    OR original_url LIKE 'https://www.rspca.org.uk/%' OR original_url LIKE 'https://education.rspca.org.uk/%'
    OR original_url LIKE 'https://biogeodb.stri.si.edu/%'
);

UPDATE source_reference SET source_type = 'SECONDARY'
WHERE source_type IS NULL AND original_url LIKE 'https://www.pdsa.org.uk/%';

UPDATE pet_fact SET value_origin = 'SOURCE_FACT'
WHERE value_origin IS NULL AND verification_status = 'VERIFIED' AND fact_type <> 'CARE_DIFFICULTY'
    AND fact_key <> 'tiger_shark_caution'
    AND EXISTS (SELECT 1 FROM pet_fact_source x JOIN source_reference s ON s.source_id = x.source_id
                WHERE x.fact_id = pet_fact.fact_id AND s.source_type IN ('OFFICIAL', 'SECONDARY'));

INSERT INTO pet_difficulty_rubric (rubric_code, rubric_version, criteria_text)
SELECT 'CARE_SAFETY', 1,
    '팀 기준 v1. 직접 돌봄 시간, 환경 복잡성, 설비, 활동, 위생과 건강, 전문 지식, 안전을 평가한다. 확인된 중대한 안전 위험 또는 일상적인 환경·위생 조절이 필요한 복합 건강 부담은 어려움으로 분류한다. 쉬움과 보통은 일곱 항목의 근거가 확보된 경우만 구분하며 부족하면 확인 필요로 둔다.'
FROM (VALUES (1)) AS v(n)
WHERE NOT EXISTS (SELECT 1 FROM pet_difficulty_rubric WHERE rubric_code = 'CARE_SAFETY' AND rubric_version = 1);

INSERT INTO pet_fact (product_id, fact_key, fact_type, scope_level, scope_subject, revision_no,
    verification_status, evidence_status, value_origin, rubric_code, rubric_version, summary_text)
SELECT p.product_id, 'care_difficulty', 'CARE_DIFFICULTY', TRIM(v.scope_level), TRIM(v.scope_subject), 2,
    'VERIFIED', 'VERIFIED', 'TEAM_DERIVED', 'CARE_SAFETY', 1, TRIM(v.reason)
FROM (VALUES
    ('K9-BD-01', 'BREED', 'Bulldog', '어려움 · 호흡·과열 위험으로 환경 조절이 필요하고, 얼굴 주름을 매일 관리해야 한다.', 3),
    ('RP-SN-01', 'GROUP', '방울뱀류', '어려움 · 독사로서 심각한 물림 위험이 있다. 일반 가정 사육 추천 대상에서 보류한다.', 1)
) AS v(product_id, scope_level, scope_subject, reason, evidence_count)
JOIN pet_profile p ON p.product_id = v.product_id
WHERE (SELECT COUNT(DISTINCT e.fact_key) FROM pet_fact e JOIN pet_fact_source x ON x.fact_id = e.fact_id
          JOIN source_reference s ON s.source_id = x.source_id
       WHERE e.product_id = p.product_id AND e.verification_status = 'VERIFIED'
         AND s.source_type IN ('OFFICIAL', 'SECONDARY')
         AND NOT EXISTS (SELECT 1 FROM pet_fact newer WHERE newer.product_id = e.product_id
             AND newer.fact_key = e.fact_key AND newer.revision_no > e.revision_no)
         AND ((p.product_id = 'K9-BD-01' AND e.fact_key IN ('indoor_climate','coat_and_folds','short_muzzle_health'))
           OR (p.product_id = 'RP-SN-01' AND e.fact_key = 'venomous_snake'))) = v.evidence_count
  AND NOT EXISTS (SELECT 1 FROM pet_fact f WHERE f.product_id = p.product_id AND f.fact_key = 'care_difficulty'
                  AND (f.revision_no >= 2 OR f.verification_status <> 'UNKNOWN'));

INSERT INTO pet_fact_source (fact_id, source_id)
SELECT DISTINCT f.fact_id, x.source_id
FROM pet_fact f JOIN pet_fact evidence ON evidence.product_id = f.product_id
JOIN pet_fact_source x ON x.fact_id = evidence.fact_id
JOIN source_reference s ON s.source_id = x.source_id
WHERE f.fact_key = 'care_difficulty' AND f.revision_no = 2 AND f.rubric_code = 'CARE_SAFETY'
  AND evidence.verification_status = 'VERIFIED' AND s.source_type IN ('OFFICIAL', 'SECONDARY')
  AND NOT EXISTS (SELECT 1 FROM pet_fact newer WHERE newer.product_id = evidence.product_id
      AND newer.fact_key = evidence.fact_key AND newer.revision_no > evidence.revision_no)
  AND ((f.product_id = 'K9-BD-01' AND evidence.fact_key IN ('indoor_climate','coat_and_folds','short_muzzle_health'))
    OR (f.product_id = 'RP-SN-01' AND evidence.fact_key = 'venomous_snake'))
  AND NOT EXISTS (SELECT 1 FROM pet_fact_source present WHERE present.fact_id = f.fact_id AND present.source_id = x.source_id);

INSERT INTO pet_fact (product_id, fact_key, fact_type, scope_level, scope_subject, revision_no,
    verification_status, evidence_status, status_note)
SELECT p.product_id, TRIM(v.fact_key), TRIM(v.fact_type), 'GROUP', p.animal_group, 1, 'UNKNOWN', 'MISSING', '정보 확인 중'
FROM pet_profile p
CROSS JOIN (VALUES ('care_time', 'HUSBANDRY'), ('care_difficulty', 'CARE_DIFFICULTY')) AS v(fact_key, fact_type)
WHERE NOT EXISTS (SELECT 1 FROM pet_fact f WHERE f.product_id = p.product_id AND f.fact_key = TRIM(v.fact_key));
