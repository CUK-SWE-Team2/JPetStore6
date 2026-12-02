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
