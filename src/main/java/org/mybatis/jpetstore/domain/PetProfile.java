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
package org.mybatis.jpetstore.domain;

import java.time.LocalDateTime;

public class PetProfile {

  private String productId;
  private String animalGroup;
  private String speciesScientificName;
  private String breedName;
  private LocalDateTime updatedAt;

  public String getProductId() {
    return productId;
  }

  public void setProductId(String productId) {
    this.productId = productId;
  }

  public String getAnimalGroup() {
    return animalGroup;
  }

  public void setAnimalGroup(String animalGroup) {
    this.animalGroup = animalGroup;
  }

  public String getSpeciesScientificName() {
    return speciesScientificName;
  }

  public void setSpeciesScientificName(String speciesScientificName) {
    this.speciesScientificName = speciesScientificName;
  }

  public String getBreedName() {
    return breedName;
  }

  public void setBreedName(String breedName) {
    this.breedName = breedName;
  }

  public LocalDateTime getUpdatedAt() {
    return updatedAt;
  }

  public void setUpdatedAt(LocalDateTime updatedAt) {
    this.updatedAt = updatedAt;
  }
}
