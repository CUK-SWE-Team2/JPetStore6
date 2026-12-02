/*
 *    Copyright 2010-2026 the original author or authors.
 *
 *    Licensed under the Apache License, Version 2.0 (the "License");
 *    you may not use this file except in compliance with the License.
 *    You may obtain a copy of the License at
 *
 *       https://www.apache.org/licenses/LICENSE-2.0
 *
 *    Unless required by applicable law or agreed to in writing, software
 *    distributed under the License is distributed on an "AS IS" BASIS,
 *    WITHOUT WARRANTIES OR CONDITIONS OF ANY KIND, either express or implied.
 *    See the License for the specific language governing permissions and
 *    limitations under the License.
 */
package org.mybatis.jpetstore.service;

import java.util.ArrayList;
import java.util.Collections;
import java.util.LinkedHashMap;
import java.util.List;
import java.util.Map;
import java.util.Optional;

import org.mybatis.jpetstore.domain.PetDetail;
import org.mybatis.jpetstore.domain.PetFact;
import org.mybatis.jpetstore.domain.PetProfile;
import org.mybatis.jpetstore.domain.SourceReference;
import org.mybatis.jpetstore.mapper.PetDetailMapper;
import org.springframework.stereotype.Service;

@Service
public class PetDetailService {

  private final PetDetailMapper petDetailMapper;

  public PetDetailService(PetDetailMapper petDetailMapper) {
    this.petDetailMapper = petDetailMapper;
  }

  /**
   * Returns an empty result for an unknown product. A known product may have no profile or facts.
   */
  public Optional<PetDetail> getPetDetailByProductId(String productId) {
    if (productId == null || productId.trim().isEmpty() || productId.length() > 10) {
      return Optional.empty();
    }
    return Optional
        .ofNullable(petDetailMapper.getPetDetailByProductId(productId, petDetailMapper.hasEvidenceMetadata()));
  }

  public Optional<PetProfile> getPetProfileByProductId(String productId) {
    return getPetDetailByProductId(productId).map(PetDetail::getProfile);
  }

  public List<PetFact> getPetFactsByProductId(String productId) {
    return getPetDetailByProductId(productId).map(PetDetail::getFacts).orElseGet(Collections::emptyList);
  }

  /**
   * Returns each source revision once, in first-use order across the current facts.
   */
  public List<SourceReference> getPetSourcesByProductId(String productId) {
    Map<Long, SourceReference> sources = new LinkedHashMap<>();
    for (PetFact fact : getPetFactsByProductId(productId)) {
      for (SourceReference source : fact.getSources()) {
        sources.putIfAbsent(source.getSourceId(), source);
      }
    }
    return new ArrayList<>(sources.values());
  }
}
