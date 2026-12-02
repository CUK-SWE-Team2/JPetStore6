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

-- PREVIEW ONLY. Apply after approval and backup. HSQLDB 2.7.4, JDBC transaction.
-- Reviewed 2026-12-01. Existing constraints and column names retained.
-- Preserve earlier fact revisions and original PRODUCT/ITEM rows.

INSERT INTO source_reference (original_url,revision_no,institution_name,document_title,checked_on,reuse_terms,source_type)
SELECT 'https://www.rspca.org.uk/adviceandwelfare/pets/dogs',1,'RSPCA','Dog care advice',DATE '2026-12-01','한국어 사실 요약과 링크만 사용. 원문과 이미지 재배포 조건은 별도 확인.','SECONDARY'
FROM (VALUES (1)) AS seed(n)
WHERE NOT EXISTS (SELECT 1 FROM source_reference WHERE original_url='https://www.rspca.org.uk/adviceandwelfare/pets/dogs');

INSERT INTO source_reference (original_url,revision_no,institution_name,document_title,checked_on,reuse_terms,source_type)
SELECT 'https://cdn.akc.org/Poodle.pdf',1,'American Kennel Club','Official Standard of the Poodle',DATE '2026-12-01','한국어 사실 요약과 링크만 사용. 원문과 이미지 재배포 조건은 별도 확인.','SECONDARY'
FROM (VALUES (1)) AS seed(n)
WHERE NOT EXISTS (SELECT 1 FROM source_reference WHERE original_url='https://cdn.akc.org/Poodle.pdf');

INSERT INTO source_reference (original_url,revision_no,institution_name,document_title,checked_on,reuse_terms,source_type)
SELECT 'https://www.pdsa.org.uk/pet-help-and-advice/looking-after-your-pet/all-pets/grooming-pets',1,'PDSA','How often should you groom your pet?',DATE '2026-12-01','한국어 사실 요약과 링크만 사용. 원문과 이미지 재배포 조건은 별도 확인.','SECONDARY'
FROM (VALUES (1)) AS seed(n)
WHERE NOT EXISTS (SELECT 1 FROM source_reference WHERE original_url='https://www.pdsa.org.uk/pet-help-and-advice/looking-after-your-pet/all-pets/grooming-pets');

INSERT INTO source_reference (original_url,revision_no,institution_name,document_title,checked_on,reuse_terms,source_type)
SELECT 'https://www.pdsa.org.uk/pet-help-and-advice/looking-after-your-pet/puppies-dogs/small-dogs/chihuahua',1,'PDSA','Chihuahua',DATE '2026-12-01','한국어 사실 요약과 링크만 사용. 원문과 이미지 재배포 조건은 별도 확인.','SECONDARY'
FROM (VALUES (1)) AS seed(n)
WHERE NOT EXISTS (SELECT 1 FROM source_reference WHERE original_url='https://www.pdsa.org.uk/pet-help-and-advice/looking-after-your-pet/puppies-dogs/small-dogs/chihuahua');

INSERT INTO source_reference (original_url,revision_no,institution_name,document_title,checked_on,reuse_terms,source_type)
SELECT 'https://www.pdsa.org.uk/pet-help-and-advice/looking-after-your-pet/puppies-dogs/large-dogs/golden-retriever',1,'PDSA','Golden Retriever',DATE '2026-12-01','한국어 사실 요약과 링크만 사용. 원문과 이미지 재배포 조건은 별도 확인.','SECONDARY'
FROM (VALUES (1)) AS seed(n)
WHERE NOT EXISTS (SELECT 1 FROM source_reference WHERE original_url='https://www.pdsa.org.uk/pet-help-and-advice/looking-after-your-pet/puppies-dogs/large-dogs/golden-retriever');

INSERT INTO source_reference (original_url,revision_no,institution_name,document_title,checked_on,reuse_terms,source_type)
SELECT 'https://www.pdsa.org.uk/pet-help-and-advice/looking-after-your-pet/puppies-dogs/large-dogs/labrador-retriever',1,'PDSA','Labrador Retriever',DATE '2026-12-01','한국어 사실 요약과 링크만 사용. 원문과 이미지 재배포 조건은 별도 확인.','SECONDARY'
FROM (VALUES (1)) AS seed(n)
WHERE NOT EXISTS (SELECT 1 FROM source_reference WHERE original_url='https://www.pdsa.org.uk/pet-help-and-advice/looking-after-your-pet/puppies-dogs/large-dogs/labrador-retriever');

INSERT INTO pet_fact (product_id,fact_key,revision_no,fact_type,scope_level,scope_subject,verification_status,evidence_status,value_origin,summary_text)
SELECT p.productid,'dog_home_enrichment',1,'HUSBANDRY','GROUP','반려견 공통','VERIFIED','VERIFIED','SOURCE_FACT','안전한 생활공간과 장난감, 먹이 퍼즐 등으로 탐색과 놀이 기회를 제공한다.'
FROM product p JOIN pet_profile pr ON pr.product_id=p.productid
WHERE p.productid='K9-DL-01' AND p.category='DOGS'
  AND COALESCE((SELECT MAX(f.revision_no) FROM pet_fact f WHERE f.product_id='K9-DL-01' AND f.fact_key='dog_home_enrichment'),0)=0;
INSERT INTO pet_fact_source (fact_id,source_id)
SELECT f.fact_id,s.source_id FROM pet_fact f CROSS JOIN source_reference s
WHERE f.product_id='K9-DL-01' AND f.fact_key='dog_home_enrichment' AND f.revision_no=1 AND f.summary_text='안전한 생활공간과 장난감, 먹이 퍼즐 등으로 탐색과 놀이 기회를 제공한다.'
  AND s.original_url='https://www.rspca.org.uk/adviceandwelfare/pets/dogs' AND s.revision_no=(SELECT MAX(sr.revision_no) FROM source_reference sr WHERE sr.original_url=s.original_url)
  AND NOT EXISTS (SELECT 1 FROM pet_fact_source x WHERE x.fact_id=f.fact_id AND x.source_id=s.source_id);

INSERT INTO pet_fact (product_id,fact_key,revision_no,fact_type,scope_level,scope_subject,verification_status,evidence_status,value_origin,summary_text)
SELECT p.productid,'dog_home_enrichment',1,'HUSBANDRY','GROUP','반려견 공통','VERIFIED','VERIFIED','SOURCE_FACT','안전한 생활공간과 장난감, 먹이 퍼즐 등으로 탐색과 놀이 기회를 제공한다.'
FROM product p JOIN pet_profile pr ON pr.product_id=p.productid
WHERE p.productid='K9-PO-02' AND p.category='DOGS'
  AND COALESCE((SELECT MAX(f.revision_no) FROM pet_fact f WHERE f.product_id='K9-PO-02' AND f.fact_key='dog_home_enrichment'),0)=0;
INSERT INTO pet_fact_source (fact_id,source_id)
SELECT f.fact_id,s.source_id FROM pet_fact f CROSS JOIN source_reference s
WHERE f.product_id='K9-PO-02' AND f.fact_key='dog_home_enrichment' AND f.revision_no=1 AND f.summary_text='안전한 생활공간과 장난감, 먹이 퍼즐 등으로 탐색과 놀이 기회를 제공한다.'
  AND s.original_url='https://www.rspca.org.uk/adviceandwelfare/pets/dogs' AND s.revision_no=(SELECT MAX(sr.revision_no) FROM source_reference sr WHERE sr.original_url=s.original_url)
  AND NOT EXISTS (SELECT 1 FROM pet_fact_source x WHERE x.fact_id=f.fact_id AND x.source_id=s.source_id);

INSERT INTO pet_fact (product_id,fact_key,revision_no,fact_type,scope_level,scope_subject,verification_status,evidence_status,value_origin,summary_text)
SELECT p.productid,'coat_care',1,'HUSBANDRY','BREED','푸들 공통','VERIFIED','VERIFIED','SOURCE_FACT','푸들의 털은 곱슬모 또는 코드형일 수 있다. 털 형태와 길이에 맞춰 손질하고, 곱슬모는 엉킴을 줄이도록 정기적으로 빗질한다.'
FROM product p JOIN pet_profile pr ON pr.product_id=p.productid
WHERE p.productid='K9-PO-02' AND p.category='DOGS'
  AND COALESCE((SELECT MAX(f.revision_no) FROM pet_fact f WHERE f.product_id='K9-PO-02' AND f.fact_key='coat_care'),0)=0;
INSERT INTO pet_fact_source (fact_id,source_id)
SELECT f.fact_id,s.source_id FROM pet_fact f CROSS JOIN source_reference s
WHERE f.product_id='K9-PO-02' AND f.fact_key='coat_care' AND f.revision_no=1 AND f.summary_text='푸들의 털은 곱슬모 또는 코드형일 수 있다. 털 형태와 길이에 맞춰 손질하고, 곱슬모는 엉킴을 줄이도록 정기적으로 빗질한다.'
  AND s.original_url='https://cdn.akc.org/Poodle.pdf' AND s.revision_no=(SELECT MAX(sr.revision_no) FROM source_reference sr WHERE sr.original_url=s.original_url)
  AND NOT EXISTS (SELECT 1 FROM pet_fact_source x WHERE x.fact_id=f.fact_id AND x.source_id=s.source_id);
INSERT INTO pet_fact_source (fact_id,source_id)
SELECT f.fact_id,s.source_id FROM pet_fact f CROSS JOIN source_reference s
WHERE f.product_id='K9-PO-02' AND f.fact_key='coat_care' AND f.revision_no=1 AND f.summary_text='푸들의 털은 곱슬모 또는 코드형일 수 있다. 털 형태와 길이에 맞춰 손질하고, 곱슬모는 엉킴을 줄이도록 정기적으로 빗질한다.'
  AND s.original_url='https://www.pdsa.org.uk/pet-help-and-advice/looking-after-your-pet/all-pets/grooming-pets' AND s.revision_no=(SELECT MAX(sr.revision_no) FROM source_reference sr WHERE sr.original_url=s.original_url)
  AND NOT EXISTS (SELECT 1 FROM pet_fact_source x WHERE x.fact_id=f.fact_id AND x.source_id=s.source_id);

INSERT INTO pet_fact (product_id,fact_key,revision_no,fact_type,scope_level,scope_subject,verification_status,evidence_status,value_origin,summary_text)
SELECT p.productid,'exercise',1,'ACTIVITY','BREED','푸들 공통','VERIFIED','VERIFIED','SOURCE_FACT','푸들은 활동적인 품종이다. 매일 산책과 놀이 기회를 제공하고, 운동량은 개체의 나이와 건강 상태에 맞춘다.'
FROM product p JOIN pet_profile pr ON pr.product_id=p.productid
WHERE p.productid='K9-PO-02' AND p.category='DOGS'
  AND COALESCE((SELECT MAX(f.revision_no) FROM pet_fact f WHERE f.product_id='K9-PO-02' AND f.fact_key='exercise'),0)=0;
INSERT INTO pet_fact_source (fact_id,source_id)
SELECT f.fact_id,s.source_id FROM pet_fact f CROSS JOIN source_reference s
WHERE f.product_id='K9-PO-02' AND f.fact_key='exercise' AND f.revision_no=1 AND f.summary_text='푸들은 활동적인 품종이다. 매일 산책과 놀이 기회를 제공하고, 운동량은 개체의 나이와 건강 상태에 맞춘다.'
  AND s.original_url='https://cdn.akc.org/Poodle.pdf' AND s.revision_no=(SELECT MAX(sr.revision_no) FROM source_reference sr WHERE sr.original_url=s.original_url)
  AND NOT EXISTS (SELECT 1 FROM pet_fact_source x WHERE x.fact_id=f.fact_id AND x.source_id=s.source_id);
INSERT INTO pet_fact_source (fact_id,source_id)
SELECT f.fact_id,s.source_id FROM pet_fact f CROSS JOIN source_reference s
WHERE f.product_id='K9-PO-02' AND f.fact_key='exercise' AND f.revision_no=1 AND f.summary_text='푸들은 활동적인 품종이다. 매일 산책과 놀이 기회를 제공하고, 운동량은 개체의 나이와 건강 상태에 맞춘다.'
  AND s.original_url='https://www.rspca.org.uk/adviceandwelfare/pets/dogs' AND s.revision_no=(SELECT MAX(sr.revision_no) FROM source_reference sr WHERE sr.original_url=s.original_url)
  AND NOT EXISTS (SELECT 1 FROM pet_fact_source x WHERE x.fact_id=f.fact_id AND x.source_id=s.source_id);

INSERT INTO pet_fact (product_id,fact_key,revision_no,fact_type,scope_level,scope_subject,verification_status,evidence_status,value_origin,summary_text)
SELECT p.productid,'exercise',1,'ACTIVITY','BREED','Chihuahua','VERIFIED','VERIFIED','SOURCE_FACT','치와와가 활동성을 유지하도록 규칙적인 산책과 놀이 기회를 제공한다.'
FROM product p JOIN pet_profile pr ON pr.product_id=p.productid
WHERE p.productid='K9-CW-01' AND p.category='DOGS'
  AND COALESCE((SELECT MAX(f.revision_no) FROM pet_fact f WHERE f.product_id='K9-CW-01' AND f.fact_key='exercise'),0)=0;
INSERT INTO pet_fact_source (fact_id,source_id)
SELECT f.fact_id,s.source_id FROM pet_fact f CROSS JOIN source_reference s
WHERE f.product_id='K9-CW-01' AND f.fact_key='exercise' AND f.revision_no=1 AND f.summary_text='치와와가 활동성을 유지하도록 규칙적인 산책과 놀이 기회를 제공한다.'
  AND s.original_url='https://www.pdsa.org.uk/pet-help-and-advice/looking-after-your-pet/puppies-dogs/small-dogs/chihuahua' AND s.revision_no=(SELECT MAX(sr.revision_no) FROM source_reference sr WHERE sr.original_url=s.original_url)
  AND NOT EXISTS (SELECT 1 FROM pet_fact_source x WHERE x.fact_id=f.fact_id AND x.source_id=s.source_id);

INSERT INTO pet_fact (product_id,fact_key,revision_no,fact_type,scope_level,scope_subject,verification_status,evidence_status,value_origin,summary_text)
SELECT p.productid,'coat_care',2,'HUSBANDRY','BREED','Golden Retriever','VERIFIED','VERIFIED','SOURCE_FACT','PDSA는 주 3회 이상 빗질을 권장하며, 털갈이 시기에는 매일 빗질이 필요할 수 있다고 안내한다.'
FROM product p JOIN pet_profile pr ON pr.product_id=p.productid
WHERE p.productid='K9-RT-01' AND p.category='DOGS'
  AND COALESCE((SELECT MAX(f.revision_no) FROM pet_fact f WHERE f.product_id='K9-RT-01' AND f.fact_key='coat_care'),0)=1;
INSERT INTO pet_fact_source (fact_id,source_id)
SELECT f.fact_id,s.source_id FROM pet_fact f CROSS JOIN source_reference s
WHERE f.product_id='K9-RT-01' AND f.fact_key='coat_care' AND f.revision_no=2 AND f.summary_text='PDSA는 주 3회 이상 빗질을 권장하며, 털갈이 시기에는 매일 빗질이 필요할 수 있다고 안내한다.'
  AND s.original_url='https://www.pdsa.org.uk/pet-help-and-advice/looking-after-your-pet/puppies-dogs/large-dogs/golden-retriever' AND s.revision_no=(SELECT MAX(sr.revision_no) FROM source_reference sr WHERE sr.original_url=s.original_url)
  AND NOT EXISTS (SELECT 1 FROM pet_fact_source x WHERE x.fact_id=f.fact_id AND x.source_id=s.source_id);

INSERT INTO pet_fact (product_id,fact_key,revision_no,fact_type,scope_level,scope_subject,verification_status,evidence_status,value_origin,summary_text)
SELECT p.productid,'coat_care',2,'HUSBANDRY','BREED','Labrador Retriever','VERIFIED','VERIFIED','SOURCE_FACT','털을 꾸준히 빗질한다. PDSA는 보통 주 1회 빗질을 권장한다.'
FROM product p JOIN pet_profile pr ON pr.product_id=p.productid
WHERE p.productid='K9-RT-02' AND p.category='DOGS'
  AND COALESCE((SELECT MAX(f.revision_no) FROM pet_fact f WHERE f.product_id='K9-RT-02' AND f.fact_key='coat_care'),0)=1;
INSERT INTO pet_fact_source (fact_id,source_id)
SELECT f.fact_id,s.source_id FROM pet_fact f CROSS JOIN source_reference s
WHERE f.product_id='K9-RT-02' AND f.fact_key='coat_care' AND f.revision_no=2 AND f.summary_text='털을 꾸준히 빗질한다. PDSA는 보통 주 1회 빗질을 권장한다.'
  AND s.original_url='https://www.pdsa.org.uk/pet-help-and-advice/looking-after-your-pet/puppies-dogs/large-dogs/labrador-retriever' AND s.revision_no=(SELECT MAX(sr.revision_no) FROM source_reference sr WHERE sr.original_url=s.original_url)
  AND NOT EXISTS (SELECT 1 FROM pet_fact_source x WHERE x.fact_id=f.fact_id AND x.source_id=s.source_id);
