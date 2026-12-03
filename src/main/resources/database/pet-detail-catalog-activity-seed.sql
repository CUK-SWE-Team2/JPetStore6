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

-- Revise the catalog traits into activity summaries, retaining the original data and evidence scope.
INSERT INTO pet_fact (product_id, fact_key, fact_type, scope_level, scope_subject, revision_no, verification_status,
    evidence_status, value_origin, summary_text)
SELECT previous.product_id, previous.fact_key, 'ACTIVITY', previous.scope_level, previous.scope_subject, 2,
    'VERIFIED', 'VERIFIED', 'SOURCE_FACT', TRIM(v.summary_text)
FROM (VALUES
    ('FI-SW-01', '야생에서는 산호초 주변을 헤엄치며 먹이를 찾습니다. 몸집과 유영에 필요한 공간은 종에 따라 다릅니다.'),
    ('FI-SW-02', '얕은 연안과 먼바다를 오가며, 계절에 따라 장거리를 이동하기도 합니다.'),
    ('FI-FW-01', '자라면서 헤엄칠 공간이 더 필요합니다. 성체가 여유 있게 움직일 수 있는 넓은 연못이 적합합니다.'),
    ('FI-FW-02', '성체가 자유롭게 헤엄칠 수 있도록 자랐을 때의 크기에 맞춰 수조 공간을 확보해 주세요.'),
    ('K9-PO-02', '몸을 움직이는 활동을 즐깁니다. 산책과 놀이를 하고, 짧은 훈련처럼 머리를 쓰는 활동도 곁들여 주세요.'),
    ('K9-DL-01', '활동량이 많은 품종입니다. 규칙적인 산책과 몸을 충분히 움직이는 놀이가 잘 맞습니다.'),
    ('K9-CW-01', '짧은 산책과 실내 놀이로 활동할 수 있습니다. 산책은 개체가 무리 없이 따라오는 정도로 조절해 주세요.'),
    ('RP-SN-01', '먹이를 찾아 이동한 뒤 한곳에서 기다리는 행동을 보입니다. 더운 시기에는 밤에 더 활발해지는 경우도 있습니다.'),
    ('RP-LI-02', '나무를 타는 종류는 가지를 오르내리고 높은 자리를 이용합니다.'),
    ('AV-CB-01', '횃대 사이를 오가거나 기어오를 공간을 마련해 주세요. 장난감을 탐색하거나 먹이를 찾아보는 활동도 할 수 있습니다.'),
    ('AV-SB-02', '횃대 사이를 오가며 날 수 있도록 가로로 충분한 공간을 마련해 주세요.')
) AS v (product_id, summary_text)
JOIN pet_fact previous ON previous.product_id = v.product_id
    AND previous.fact_key = 'catalog_characteristics' AND previous.revision_no = 1
    AND previous.verification_status = 'VERIFIED'
WHERE NOT EXISTS (
    SELECT 1 FROM pet_fact current_fact WHERE current_fact.product_id = previous.product_id
        AND current_fact.fact_key = previous.fact_key AND current_fact.revision_no = 2
);

-- Carry forward the trait citations and the bird housing references used for the new activity text.
INSERT INTO pet_fact_source (fact_id, source_id)
SELECT DISTINCT activity.fact_id, reference.source_id
FROM pet_fact activity
JOIN pet_fact previous ON previous.product_id = activity.product_id AND previous.revision_no = 1
    AND (previous.fact_key = activity.fact_key
        OR (activity.product_id = 'AV-CB-01' AND previous.fact_key = 'catalog_bird_care')
        OR (activity.product_id = 'AV-SB-02' AND previous.fact_key = 'catalog_enclosure_care'))
JOIN pet_fact_source reference ON reference.fact_id = previous.fact_id
WHERE activity.fact_key = 'catalog_characteristics' AND activity.revision_no = 2
    AND NOT EXISTS (
        SELECT 1 FROM pet_fact_source existing
        WHERE existing.fact_id = activity.fact_id AND existing.source_id = reference.source_id
    );

INSERT INTO source_reference (original_url, revision_no, institution_name, document_title, checked_on, reuse_terms,
    source_type)
SELECT TRIM(v.original_url), 1, 'RSPCA Australia', TRIM(v.document_title), DATE '2026-12-03',
    '원문은 링크에서 확인할 수 있습니다. 본문은 요약했으며 원문·사진·로고는 수록하지 않았습니다.', 'OFFICIAL'
FROM (VALUES
    ('https://kb.rspca.org.au/categories/companion-animals/fish/how-should-i-care-for-my-goldfish', 'How should I care for my goldfish?'),
    ('https://kb.rspca.org.au/categories/companion-animals/other-pets/birds/what-kind-of-enclosure-does-my-bird-need', 'What kind of enclosure does my bird need?')
) AS v (original_url, document_title)
WHERE NOT EXISTS (
    SELECT 1 FROM source_reference s WHERE s.original_url = TRIM(v.original_url) AND s.revision_no = 1
);

INSERT INTO pet_fact_source (fact_id, source_id)
SELECT f.fact_id, s.source_id
FROM (VALUES
    ('FI-FW-02', 'https://kb.rspca.org.au/categories/companion-animals/fish/how-should-i-care-for-my-goldfish'),
    ('AV-SB-02', 'https://kb.rspca.org.au/categories/companion-animals/other-pets/birds/what-kind-of-enclosure-does-my-bird-need')
) AS v (product_id, original_url)
JOIN pet_fact f ON f.product_id = v.product_id AND f.fact_key = 'catalog_characteristics' AND f.revision_no = 2
JOIN source_reference s ON s.original_url = TRIM(v.original_url) AND s.revision_no = 1
WHERE NOT EXISTS (
    SELECT 1 FROM pet_fact_source existing WHERE existing.fact_id = f.fact_id AND existing.source_id = s.source_id
);
