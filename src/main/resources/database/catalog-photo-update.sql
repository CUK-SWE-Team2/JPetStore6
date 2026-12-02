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

-- Replace the original catalog image tag and preserve the surrounding description.
MERGE INTO product p
USING (VALUES
    ('FI-SW-01', 'fish1.gif', '<img src="/jpetstore/images/catalog/emperor-angelfish.jpg" alt="Emperor angelfish" width="132" height="99">'),
    ('FI-SW-02', 'fish4.gif', '<img src="/jpetstore/images/catalog/tiger-shark.jpg" alt="Tiger shark" width="132" height="98">'),
    ('FI-FW-02', 'fish2.gif', '<img src="/jpetstore/images/catalog/goldfish.jpg" alt="Goldfish" width="132" height="108">'),
    ('K9-BD-01', 'dog2.gif', '<img src="/jpetstore/images/catalog/english-bulldog.jpg" alt="English Bulldog" width="132" height="96">'),
    ('K9-PO-02', 'dog6.gif', '<img src="/jpetstore/images/catalog/standard-poodle.jpg" alt="Standard Poodle" width="85" height="132">'),
    ('K9-DL-01', 'dog5.gif', '<img src="/jpetstore/images/catalog/dalmatian.jpg" alt="Dalmatian" width="132" height="86">'),
    ('K9-RT-01', 'dog1.gif', '<img src="/jpetstore/images/catalog/golden-retriever.jpg" alt="Golden Retriever" width="132" height="98">'),
    ('K9-RT-02', 'dog5.gif', '<img src="/jpetstore/images/catalog/labrador-retriever.jpg" alt="Labrador Retriever" width="132" height="99">'),
    ('K9-CW-01', 'dog4.gif', '<img src="/jpetstore/images/catalog/chihuahua.jpg" alt="Chihuahua" width="132" height="88">'),
    ('FL-DLH-02', 'cat1.gif', '<img src="/jpetstore/images/catalog/persian-cat.jpg" alt="Persian cat" width="132" height="99">'),
    ('AV-CB-01', 'bird2.gif', '<img src="/jpetstore/images/catalog/blue-fronted-amazon.jpg" alt="Blue-fronted Amazon parrot" width="97" height="132">'),
    ('AV-SB-02', 'bird1.gif', '<img src="/jpetstore/images/catalog/zebra-finch.jpg" alt="Zebra finch" width="132" height="99">')
) AS v (product_id, old_file, new_tag)
ON p.productid = v.product_id
WHEN MATCHED THEN
    UPDATE SET descn = REPLACE(p.descn, '<image src="/jpetstore/images/' || TRIM(v.old_file) || '">',
        TRIM(v.new_tag) || ' ');
