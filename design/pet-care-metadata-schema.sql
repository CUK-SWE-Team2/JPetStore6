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

-- Approval required. Back up the database before running this additive DDL.
-- HSQLDB commits DDL independently of the data transaction.
ALTER TABLE source_reference ADD COLUMN IF NOT EXISTS source_type VARCHAR(12)
    CHECK (source_type IN ('OFFICIAL', 'SECONDARY', 'WEB_SEARCH'));
ALTER TABLE pet_fact ADD COLUMN IF NOT EXISTS evidence_status VARCHAR(12)
    CHECK (evidence_status IN ('VERIFIED', 'PARTIAL', 'UNVERIFIED', 'MISSING'));
ALTER TABLE pet_fact ADD COLUMN IF NOT EXISTS value_origin VARCHAR(12)
    CHECK (value_origin IN ('SOURCE_FACT', 'TEAM_DERIVED', 'ESTIMATED'));
ALTER TABLE pet_fact ADD COLUMN IF NOT EXISTS care_min_minutes INTEGER CHECK (care_min_minutes >= 0);
ALTER TABLE pet_fact ADD COLUMN IF NOT EXISTS care_max_minutes INTEGER
    CHECK (care_max_minutes >= 0 AND (care_min_minutes IS NULL OR care_max_minutes >= care_min_minutes));
ALTER TABLE pet_fact ADD COLUMN IF NOT EXISTS care_period VARCHAR(4) CHECK (care_period IN ('DAY', 'WEEK'));
