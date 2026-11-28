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

import java.io.Serializable;
import java.util.List;

/** Validated preliminary answers for the chatbot, owned by the authenticated member. */
public class RecommendationIntake implements Serializable {
  private static final long serialVersionUID = 1L;

  private final String username;
  private final List<String> currentPets;
  private final String categoryId;

  public RecommendationIntake(String username, List<String> currentPets, String categoryId) {
    this.username = username;
    this.currentPets = List.copyOf(currentPets);
    this.categoryId = categoryId;
  }

  public String getUsername() {
    return username;
  }

  public List<String> getCurrentPets() {
    return currentPets;
  }

  public String getCategoryId() {
    return categoryId;
  }
}
