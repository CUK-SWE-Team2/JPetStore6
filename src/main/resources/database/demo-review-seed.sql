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

-- Fictional review scenarios informed by animal profiles and care references.
-- Dogs: AKC breed profiles at https://www.akc.org/dog-breeds/
-- Cats: https://cfa.org/breed/manx/ and https://cfa.org/breed/persian/
-- Fish: https://www.fishbase.se/summary/FamilySummary.php?Family=Pomacanthidae
--       https://www.merckvetmanual.com/all-other-pets/fish/providing-a-home-for-fish
--       https://fisheries.tamu.edu/pond-management/water-gardens/
--       https://www.floridamuseum.ufl.edu/discover-fish/species-profiles/tiger-shark/
-- Reptiles: https://animals.sandiegozoo.org/animals/iguana
--           https://animals.sandiegozoo.org/animals/rattlesnake
-- Birds: https://lafeber.com/pet-birds/species/amazon-parrot/
--        https://vcahospitals.com/know-your-pet/finches

-- These two authors have no login or order records.
MERGE INTO account a
USING (VALUES
    ('demo-review-author-sample-01', 'review1@example.invalid', 'Reviewer 1'),
    ('demo-review-author-sample-02', 'review2@example.invalid', 'Reviewer 2')
) AS v (author_id, email, last_name)
ON a.userid = v.author_id
WHEN NOT MATCHED THEN
    INSERT (userid, email, firstname, lastname, addr1, city, state, zip, country, phone)
    VALUES (v.author_id, v.email, 'Demo', v.last_name, '-', '-', '-', '-', '-', '-');

-- Update only the reserved demo authors' rows, including any earlier seed.
MERGE INTO product_review r
USING (VALUES
    ('FI-SW-01', 'demo-review-author-sample-01', 4, '해수 엔젤피시를 들이고 나서 보충수와 염도를 챙기는 일이 일상이 됐어요. 암석 사이에서 몸을 돌릴 때 옆구리 색이 잘 보여서 한참 보게 됩니다.'),
    ('FI-SW-01', 'demo-review-author-sample-02', 3, '처음에는 다른 물고기가 먹이를 먼저 먹어버려서 급여할 때 옆에서 지켜봤어요. 같은 엔젤피시 이름으로도 성어 크기가 다르다고 해서 종 이름을 먼저 확인한 게 도움이 됐습니다.'),
    ('FI-SW-02', 'demo-review-author-sample-01', 4, '해양 교육 영상에서 어린 뱀상어의 옆구리 줄무늬가 선명하게 보였어요. 성체가 되면 무늬가 흐릿해지고 몸집이 크게 자란다는 설명이 기억에 남았습니다.'),
    ('FI-SW-02', 'demo-review-author-sample-02', 3, '박물관의 뱀상어 자료를 보고 왔어요. 이름이 비슷한 샌드타이거상어와는 다른 종이고, 가정 수조에서 돌볼 수 있는 규모의 동물이 아니라는 점을 알게 됐습니다.'),
    ('FI-FW-01', 'demo-review-author-sample-01', 5, '연못에 가면 수면 가까이 모이는 비단잉어를 보는 재미가 있어요. 가을에는 낙엽이 쌓여 여과기 앞을 평소보다 자주 확인했습니다.'),
    ('FI-FW-01', 'demo-review-author-sample-02', 4, '작을 때만 생각하고 시작했다가 자라면서 연못 공간과 여과 장비를 다시 마련했어요. 먹이를 주는 시간보다 장비를 점검하고 청소하는 데 손이 더 갔습니다.'),
    ('FI-FW-02', 'demo-review-author-sample-01', 5, '먹이통을 들고 다가가면 금붕어가 앞유리 쪽으로 모여요. 물이 맑아 보여도 주말에는 수질을 체크하는 습관이 생겼습니다.'),
    ('FI-FW-02', 'demo-review-author-sample-02', 3, '작은 어항이면 손이 덜 갈 줄 알았는데 바닥에 찌꺼기가 눈에 띄게 쌓였어요. 큰 수조와 여과기로 바꾼 뒤에도 정기 청소는 계속 챙겨야 하더라고요.'),
    ('K9-BD-01', 'demo-review-author-sample-01', 4, '집에서는 발밑에 누워 있는 시간이 길고, 산책은 짧게 다녀오는 걸 좋아했어요. 더운 날에는 숨이 빨라져 시간이 지나 선선해질 때 외출했습니다.'),
    ('K9-BD-01', 'demo-review-author-sample-02', 3, '짧은 털은 빗질이 수월했는데 얼굴 주름은 자주 확인하게 되더라고요. 산책 거리는 짧아도 날씨와 컨디션에 따라 일정을 바꿔야 해서 돌봄은 생각보다 신경 쓸 게 많았어요.'),
    ('K9-PO-02', 'demo-review-author-sample-01', 5, '장난감을 숨겨두면 금방 찾아서 짧은 놀이를 여러 번 하게 돼요. 털이 바닥에 덜 보이는 편이지만 귀 뒤와 겨드랑이는 빗질을 미루면 잘 엉켰어요.'),
    ('K9-PO-02', 'demo-review-author-sample-02', 4, '산책만 하고 온 날보다 집에서 같이 찾기 놀이까지 한 날에 한결 잘 쉬었어요. 곱슬털이 엉키지 않도록 집에서 빗질하고 미용 일정도 따로 잡고 있습니다.'),
    ('K9-DL-01', 'demo-review-author-sample-01', 4, '짧게 한 바퀴만 돌고 들어온 날엔 집에서도 계속 놀자고 했어요. 길게 걷고 냄새 찾기 놀이까지 한 날은 쉬는 시간이 늘었습니다.'),
    ('K9-DL-01', 'demo-review-author-sample-02', 4, '장거리 산책을 좋아하는 저와는 잘 맞았어요. 털이 짧아서 손이 덜 갈 줄 알았는데 차량 시트나 소파에 남는 하얀 털은 자주 치우게 됩니다.'),
    ('K9-RT-01', 'demo-review-author-sample-01', 5, '공을 던지면 들고 다시 오기를 좋아해서 산책이 자연스럽게 놀이 시간이 됐어요. 털갈이 때는 복도에 털이 금방 모여 빗질을 더 자주 했습니다.'),
    ('K9-RT-01', 'demo-review-author-sample-02', 4, '가족이 있는 거실에 와서 쉬는 날이 많아요. 비 오는 날 산책하고 들어오면 귀 뒤나 다리 쪽 긴 털이 젖어서 말리고 빗어주는 데 시간이 걸렸어요.'),
    ('K9-RT-02', 'demo-review-author-sample-01', 5, '물가 산책을 가면 물에 들어가고 싶어 하고, 집에서도 공 물어오기를 좋아해요. 짧은 털이라 편할 줄 알았는데 털갈이 때는 청소가 꽤 잦았습니다.'),
    ('K9-RT-02', 'demo-review-author-sample-02', 4, '간식이 보이면 훈련에 금방 집중했어요. 산책 때 당기는 힘이 생각보다 커서 처음에는 천천히 걷는 연습에 시간을 많이 썼습니다.'),
    ('K9-CW-01', 'demo-review-author-sample-01', 4, '몸집은 작아도 집에서 놀자고 자주 와요. 복도 발소리에 반응해 짖는 날이 있어서 아파트에서는 소리 적응 연습에 시간을 썼습니다.'),
    ('K9-CW-01', 'demo-review-author-sample-02', 4, '오래 걷기보다는 동네를 짧게 다녀오고 집에서 같이 노는 편이에요. 겨울에는 바람이 찬 날 유독 빨리 집으로 돌아가려고 했어요.'),
    ('RP-SN-01', 'demo-review-author-sample-01', 4, '동물원 파충류 전시에서 유리 너머로 관찰했어요. 꼬리의 방울이 경고에 쓰인다는 설명이 인상적이었고, 독이 있는 종이라 가정에서 돌볼 동물로는 생각하지 않았습니다.'),
    ('RP-SN-01', 'demo-review-author-sample-02', 3, '자연사박물관 자료에서 방울뱀도 여러 종이 있다는 걸 처음 알았어요. 상품 이름만으로는 어느 종인지 알 수 없어서 관찰 기록으로만 남깁니다.'),
    ('RP-LI-02', 'demo-review-author-sample-01', 4, '우리 집에서 돌본 녹색이구아나는 높은 가지에 올라가 쉬는 시간이 길었어요. 자라면서 사육 공간을 다시 만들었고 조명과 온도 점검에 가장 손이 많이 갔습니다.'),
    ('RP-LI-02', 'demo-review-author-sample-02', 3, '처음에는 먹이 준비만 생각했는데 사육장이 자리도 많이 차지하고 청소도 오래 걸렸어요. 높은 곳을 자주 이용해서 바닥 면적만 보고 공간을 정한 게 아쉬웠습니다.'),
    ('FL-DSH-01', 'demo-review-author-sample-01', 5, '평소엔 소파 옆에서 조용히 쉬다가 저녁에 장난감을 던져주면 몇 번이고 물고 왔어요. 짧은 털인데도 촘촘해서 털갈이 때는 빗에 털이 제법 모였습니다.'),
    ('FL-DSH-01', 'demo-review-author-sample-02', 4, '낮에는 창가에 가만히 앉아 있는데 밤에 낚싯대를 꺼내면 갑자기 활발해져요. 처음 보는 손님에게 다가가기까지는 시간이 좀 걸렸습니다.'),
    ('FL-DLH-02', 'demo-review-author-sample-01', 5, '조용히 옆에 와서 쉬는 시간이 많고 긴 놀이보다 짧은 놀이를 즐겼어요. 빗질을 하루 건너뛰면 목 주변에 털이 엉켜서 요즘은 매일 조금씩 빗겨요.'),
    ('FL-DLH-02', 'demo-review-author-sample-02', 4, '가만히 안아 있는 걸 좋아하는 줄 알았는데 우리 집 아이는 제 옆에 스스로 와서 눕는 편이에요. 배와 겨드랑이 털이 엉킨 날엔 돌봄 시간이 눈에 띄게 늘었습니다.'),
    ('AV-CB-01', 'demo-review-author-sample-01', 4, '익숙해진 인사말을 따라 할 때는 재미있지만 아침에 가족을 부를 때는 방 밖에서도 들려요. 손을 써서 장난감을 풀어낼 때 오래 집중하는 모습이 인상적이었어요.'),
    ('AV-CB-01', 'demo-review-author-sample-02', 3, '장난감도 며칠 같은 것만 두면 관심이 줄어서 교체해 주고 같이 놀아줘요. 통화 소리가 묻힐 만큼 크게 울 때가 있어서 집 구조를 충분히 생각했으면 좋았겠어요.'),
    ('AV-SB-02', 'demo-review-author-sample-01', 5, '핀치들이 횃대 사이를 오가는 모습을 지켜보는 게 재미있어요. 우리 집 새들은 손에 올라오는 것보다 자기들끼리 움직이는 걸 더 편해했어요.'),
    ('AV-SB-02', 'demo-review-author-sample-02', 4, '큰 소리보다는 짧은 지저귐이 아침마다 이어지는 편이에요. 먹이 껍질이 새장 주변에 떨어져서 바닥을 정리하는 데 생각보다 자주 손이 갔어요.')
) AS v (product_id, author_id, rating, content)
ON r.productid = v.product_id AND r.userid = v.author_id
WHEN MATCHED THEN
    UPDATE SET rating = v.rating, content = TRIM(v.content), updatedat = CURRENT_TIMESTAMP
WHEN NOT MATCHED THEN
    INSERT (productid, userid, rating, content)
    VALUES (v.product_id, v.author_id, v.rating, TRIM(v.content));

DELETE FROM review_evaluation
WHERE reviewid IN (
    SELECT reviewid FROM product_review
    WHERE userid IN ('demo-review-author-sample-01', 'demo-review-author-sample-02')
);

-- Use the current ReviewCriteria options. Observation-only reviews record experience alone.
INSERT INTO review_evaluation (reviewid, metriccode, valuecode)
SELECT r.reviewid,
       TRIM(CASE m.slot
           WHEN 1 THEN 'EXPERIENCE_PERIOD'
           WHEN 2 THEN 'ACTIVITY_LEVEL'
           WHEN 3 THEN 'CARE_DIFFICULTY'
           WHEN 4 THEN 'DAILY_CARE_TIME'
           WHEN 5 THEN v.metric_one
           WHEN 6 THEN v.metric_two
       END),
       TRIM(CASE m.slot
           WHEN 1 THEN v.experience
           WHEN 2 THEN v.activity
           WHEN 3 THEN v.care
           WHEN 4 THEN v.daily_time
           WHEN 5 THEN v.value_one
           WHEN 6 THEN v.value_two
       END)
FROM (VALUES
    ('FI-SW-01', 'demo-review-author-sample-01', 'SIX_MONTHS_TO_2_YEARS', 'MEDIUM', 'HARD', 'MIN_30_TO_60', 'WATER_CARE_DIFFICULTY', 'HARD', 'EQUIPMENT_BURDEN', 'HIGH'),
    ('FI-SW-01', 'demo-review-author-sample-02', 'UNDER_6_MONTHS', 'MEDIUM', 'HARD', 'MIN_30_TO_60', 'WATER_CARE_DIFFICULTY', 'MEDIUM', 'EQUIPMENT_BURDEN', 'HIGH'),
    ('FI-SW-02', 'demo-review-author-sample-01', 'NO_EXPERIENCE', NULL, NULL, NULL, 'WATER_CARE_DIFFICULTY', NULL, 'EQUIPMENT_BURDEN', NULL),
    ('FI-SW-02', 'demo-review-author-sample-02', 'NO_EXPERIENCE', NULL, NULL, NULL, 'WATER_CARE_DIFFICULTY', NULL, 'EQUIPMENT_BURDEN', NULL),
    ('FI-FW-01', 'demo-review-author-sample-01', 'OVER_2_YEARS', 'MEDIUM', 'MEDIUM', 'MIN_30_TO_60', 'WATER_CARE_DIFFICULTY', 'MEDIUM', 'EQUIPMENT_BURDEN', 'HIGH'),
    ('FI-FW-01', 'demo-review-author-sample-02', 'SIX_MONTHS_TO_2_YEARS', 'MEDIUM', 'HARD', 'HOUR_1_TO_2', 'WATER_CARE_DIFFICULTY', 'HARD', 'EQUIPMENT_BURDEN', 'HIGH'),
    ('FI-FW-02', 'demo-review-author-sample-01', 'OVER_2_YEARS', 'MEDIUM', 'MEDIUM', 'MIN_30_TO_60', 'WATER_CARE_DIFFICULTY', 'MEDIUM', 'EQUIPMENT_BURDEN', 'MEDIUM'),
    ('FI-FW-02', 'demo-review-author-sample-02', 'UNDER_6_MONTHS', 'LOW', 'HARD', 'HOUR_1_TO_2', 'WATER_CARE_DIFFICULTY', 'HARD', 'EQUIPMENT_BURDEN', 'HIGH'),
    ('K9-BD-01', 'demo-review-author-sample-01', 'SIX_MONTHS_TO_2_YEARS', 'LOW', 'MEDIUM', 'MIN_30_TO_60', 'WALK_BURDEN', 'LOW', 'GROOMING_BURDEN', 'MEDIUM'),
    ('K9-BD-01', 'demo-review-author-sample-02', 'OVER_2_YEARS', 'LOW', 'HARD', 'HOUR_1_TO_2', 'WALK_BURDEN', 'MEDIUM', 'GROOMING_BURDEN', 'EASY'),
    ('K9-PO-02', 'demo-review-author-sample-01', 'SIX_MONTHS_TO_2_YEARS', 'HIGH', 'MEDIUM', 'HOUR_1_TO_2', 'WALK_BURDEN', 'MEDIUM', 'GROOMING_BURDEN', 'HARD'),
    ('K9-PO-02', 'demo-review-author-sample-02', 'OVER_2_YEARS', 'HIGH', 'HARD', 'HOUR_1_TO_2', 'WALK_BURDEN', 'HIGH', 'GROOMING_BURDEN', 'HARD'),
    ('K9-DL-01', 'demo-review-author-sample-01', 'SIX_MONTHS_TO_2_YEARS', 'HIGH', 'HARD', 'OVER_2_HOURS', 'WALK_BURDEN', 'HIGH', 'GROOMING_BURDEN', 'MEDIUM'),
    ('K9-DL-01', 'demo-review-author-sample-02', 'OVER_2_YEARS', 'HIGH', 'MEDIUM', 'HOUR_1_TO_2', 'WALK_BURDEN', 'HIGH', 'GROOMING_BURDEN', 'MEDIUM'),
    ('K9-RT-01', 'demo-review-author-sample-01', 'OVER_2_YEARS', 'HIGH', 'MEDIUM', 'HOUR_1_TO_2', 'WALK_BURDEN', 'HIGH', 'GROOMING_BURDEN', 'HARD'),
    ('K9-RT-01', 'demo-review-author-sample-02', 'SIX_MONTHS_TO_2_YEARS', 'HIGH', 'MEDIUM', 'HOUR_1_TO_2', 'WALK_BURDEN', 'HIGH', 'GROOMING_BURDEN', 'HARD'),
    ('K9-RT-02', 'demo-review-author-sample-01', 'OVER_2_YEARS', 'HIGH', 'MEDIUM', 'OVER_2_HOURS', 'WALK_BURDEN', 'HIGH', 'GROOMING_BURDEN', 'MEDIUM'),
    ('K9-RT-02', 'demo-review-author-sample-02', 'UNDER_6_MONTHS', 'HIGH', 'HARD', 'HOUR_1_TO_2', 'WALK_BURDEN', 'HIGH', 'GROOMING_BURDEN', 'EASY'),
    ('K9-CW-01', 'demo-review-author-sample-01', 'SIX_MONTHS_TO_2_YEARS', 'MEDIUM', 'MEDIUM', 'MIN_30_TO_60', 'WALK_BURDEN', 'LOW', 'GROOMING_BURDEN', 'EASY'),
    ('K9-CW-01', 'demo-review-author-sample-02', 'OVER_2_YEARS', 'MEDIUM', 'EASY', 'MIN_30_TO_60', 'WALK_BURDEN', 'LOW', 'GROOMING_BURDEN', 'MEDIUM'),
    ('RP-SN-01', 'demo-review-author-sample-01', 'NO_EXPERIENCE', NULL, NULL, NULL, 'ENVIRONMENT_CARE_DIFFICULTY', NULL, 'FEEDING_BURDEN', NULL),
    ('RP-SN-01', 'demo-review-author-sample-02', 'NO_EXPERIENCE', NULL, NULL, NULL, 'ENVIRONMENT_CARE_DIFFICULTY', NULL, 'FEEDING_BURDEN', NULL),
    ('RP-LI-02', 'demo-review-author-sample-01', 'SIX_MONTHS_TO_2_YEARS', 'MEDIUM', 'HARD', 'HOUR_1_TO_2', 'ENVIRONMENT_CARE_DIFFICULTY', 'HARD', 'FEEDING_BURDEN', 'MEDIUM'),
    ('RP-LI-02', 'demo-review-author-sample-02', 'UNDER_6_MONTHS', 'MEDIUM', 'HARD', 'HOUR_1_TO_2', 'ENVIRONMENT_CARE_DIFFICULTY', 'HARD', 'FEEDING_BURDEN', 'HIGH'),
    ('FL-DSH-01', 'demo-review-author-sample-01', 'OVER_2_YEARS', 'MEDIUM', 'MEDIUM', 'MIN_30_TO_60', 'INTERACTION_NEED', 'MEDIUM', 'GROOMING_BURDEN', 'MEDIUM'),
    ('FL-DSH-01', 'demo-review-author-sample-02', 'SIX_MONTHS_TO_2_YEARS', 'MEDIUM', 'EASY', 'MIN_30_TO_60', 'INTERACTION_NEED', 'MEDIUM', 'GROOMING_BURDEN', 'EASY'),
    ('FL-DLH-02', 'demo-review-author-sample-01', 'OVER_2_YEARS', 'LOW', 'MEDIUM', 'MIN_30_TO_60', 'INTERACTION_NEED', 'MEDIUM', 'GROOMING_BURDEN', 'HARD'),
    ('FL-DLH-02', 'demo-review-author-sample-02', 'SIX_MONTHS_TO_2_YEARS', 'LOW', 'HARD', 'HOUR_1_TO_2', 'INTERACTION_NEED', 'MEDIUM', 'GROOMING_BURDEN', 'HARD'),
    ('AV-CB-01', 'demo-review-author-sample-01', 'OVER_2_YEARS', 'HIGH', 'HARD', 'OVER_2_HOURS', 'NOISE_LEVEL', 'HIGH', 'INTERACTION_NEED', 'HIGH'),
    ('AV-CB-01', 'demo-review-author-sample-02', 'SIX_MONTHS_TO_2_YEARS', 'HIGH', 'HARD', 'HOUR_1_TO_2', 'NOISE_LEVEL', 'HIGH', 'INTERACTION_NEED', 'HIGH'),
    ('AV-SB-02', 'demo-review-author-sample-01', 'OVER_2_YEARS', 'HIGH', 'MEDIUM', 'MIN_30_TO_60', 'NOISE_LEVEL', 'LOW', 'INTERACTION_NEED', 'LOW'),
    ('AV-SB-02', 'demo-review-author-sample-02', 'UNDER_6_MONTHS', 'MEDIUM', 'MEDIUM', 'MIN_30_TO_60', 'NOISE_LEVEL', 'MEDIUM', 'INTERACTION_NEED', 'LOW')
) AS v (product_id, author_id, experience, activity, care, daily_time, metric_one, value_one, metric_two, value_two)
JOIN product_review r ON r.productid = v.product_id AND r.userid = v.author_id
CROSS JOIN (VALUES (1), (2), (3), (4), (5), (6)) AS m (slot)
WHERE v.experience <> 'NO_EXPERIENCE' OR m.slot = 1;
