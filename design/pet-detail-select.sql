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

-- Bind the single parameter to PRODUCT.PRODUCTID. One row per current fact/source link.
-- A product which has no profile still returns a row with null profile columns.
SELECT p.productid AS product_id,
       pr.product_id AS profile_product_id,
       pr.animal_group, pr.species_scientific_name, pr.breed_name, pr.updated_at,
       f.fact_id, f.fact_key, f.fact_type, f.scope_level, f.scope_subject,
       f.revision_no AS fact_revision, f.verification_status, f.summary_text,
       f.status_note, f.recorded_at,
       r.rubric_code, r.rubric_version, r.criteria_text,
       s.source_id, s.original_url, s.revision_no AS source_revision,
       s.institution_name, s.document_title, s.checked_on, s.reuse_terms
FROM product p
LEFT JOIN pet_profile pr ON pr.product_id = p.productid
LEFT JOIN pet_fact f ON f.product_id = pr.product_id
    AND NOT EXISTS (
        SELECT 1 FROM pet_fact newer
        WHERE newer.product_id = f.product_id
          AND newer.fact_key = f.fact_key
          AND newer.revision_no > f.revision_no
    )
LEFT JOIN pet_difficulty_rubric r
    ON r.rubric_code = f.rubric_code AND r.rubric_version = f.rubric_version
LEFT JOIN pet_fact_source fs ON fs.fact_id = f.fact_id
LEFT JOIN source_reference s ON s.source_id = fs.source_id
WHERE p.productid = ?
ORDER BY f.fact_type, f.fact_key, f.fact_id, s.source_id;
