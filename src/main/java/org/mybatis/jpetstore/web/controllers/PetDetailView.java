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
package org.mybatis.jpetstore.web.controllers;

import java.util.ArrayList;
import java.util.LinkedHashMap;
import java.util.List;
import java.util.Map;

import org.mybatis.jpetstore.domain.PetDetail;
import org.mybatis.jpetstore.domain.PetFact;
import org.mybatis.jpetstore.domain.SourceReference;

/** Groups the catalog facts, citations, and supplemental questions. */
public class PetDetailView {

  private final List<PetFact> introduction = new ArrayList<>();
  private final List<PetFact> traits = new ArrayList<>();
  private final List<PetFact> environment = new ArrayList<>();
  private final List<PetFact> cautions = new ArrayList<>();
  private final List<String> aiPurchaseQuestions = new ArrayList<>();
  private final Map<String, SourceReference> sources = new LinkedHashMap<>();
  private boolean identityPending;

  PetDetailView(PetDetail detail) {
    for (PetFact fact : detail.getFacts()) {
      if ("catalog_identity".equals(fact.getFactKey()) && "UNKNOWN".equals(fact.getVerificationStatus())) {
        identityPending = true;
      }
      if ("ai_purchase_questions".equals(fact.getFactKey()) && "UNVERIFIED".equals(fact.getEvidenceStatus())
          && fact.getStatusNote() != null) {
        aiPurchaseQuestions.add(fact.getStatusNote());
        continue;
      }
      if (!isDisplayable(fact)) {
        continue;
      }
      group(fact).add(fact);
      for (SourceReference source : fact.getSources()) {
        sources.merge(source.getOriginalUrl(), source,
            (previous, next) -> next.getRevisionNo() > previous.getRevisionNo() ? next : previous);
      }
    }
  }

  private boolean isDisplayable(PetFact fact) {
    if ("UNVERIFIED".equals(fact.getEvidenceStatus()) || "MISSING".equals(fact.getEvidenceStatus())) {
      return false;
    }
    if ("VERIFIED".equals(fact.getVerificationStatus()) && fact.getSummaryText() != null && !fact.getSources().isEmpty()
        && !fact.isWebSearchOnly()) {
      return true;
    }
    return "PARTIAL".equals(fact.getEvidenceStatus()) && fact.isWebSearchOnly() && fact.getDisplaySummary() != null
        && ("TEMPERAMENT".equals(fact.getFactType()) || "ACTIVITY".equals(fact.getFactType())
            || "LIFESPAN".equals(fact.getFactType()));
  }

  private List<PetFact> group(PetFact fact) {
    String key = fact.getFactKey();
    if ("breed_intro".equals(key)) {
      return introduction;
    }
    if (key.startsWith("environment_") || "indoor_climate".equals(key) || "aquarium_space".equals(key)) {
      return environment;
    }
    if ("HEALTH_CARE".equals(fact.getFactType()) || "PRECAUTION".equals(fact.getFactType())) {
      return cautions;
    }
    return traits;
  }

  public List<PetFact> getIntroduction() {
    return introduction;
  }

  public List<PetFact> getTraits() {
    return traits;
  }

  public List<PetFact> getEnvironment() {
    return environment;
  }

  public List<PetFact> getCautions() {
    return cautions;
  }

  public List<SourceReference> getSources() {
    return new ArrayList<>(sources.values());
  }

  public List<String> getAiPurchaseQuestions() {
    return aiPurchaseQuestions;
  }

  public boolean isIdentityPending() {
    return identityPending;
  }
}
