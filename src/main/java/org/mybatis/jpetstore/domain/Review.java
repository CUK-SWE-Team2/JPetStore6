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
import java.time.LocalDateTime;
import java.util.ArrayList;
import java.util.LinkedHashMap;
import java.util.List;
import java.util.Map;

public class Review implements Serializable {
  private static final long serialVersionUID = 1L;
  // The two reserved seed accounts are reused across products. Each sample review has its own display alias.
  private static final Map<String, List<String>> DEMO_REVIEW_ALIASES = Map.ofEntries(
      Map.entry("FI-SW-01", List.of("산호빛수조", "짠물일기")), Map.entry("FI-SW-02", List.of("바다도감", "줄무늬관찰자")),
      Map.entry("FI-FW-01", List.of("연못지기", "낙엽뜰채")), Map.entry("FI-FW-02", List.of("금붕어보리", "주말물갈이")),
      Map.entry("K9-BD-01", List.of("소파옆감자", "선선한산책")), Map.entry("K9-PO-02", List.of("곱슬콩이", "장난감숨기기")),
      Map.entry("K9-DL-01", List.of("점박이러너", "흰털청소중")), Map.entry("K9-RT-01", List.of("골든이랑공놀이", "비온뒤빗질")),
      Map.entry("K9-RT-02", List.of("물가의라떼", "간식주머니")), Map.entry("K9-CW-01", List.of("복도순찰대", "동네한바퀴")),
      Map.entry("RP-SN-01", List.of("유리너머관찰", "파충류전시노트")), Map.entry("RP-LI-02", List.of("높은가지", "사육장온도계")),
      Map.entry("FL-DSH-01", List.of("장난감던지는집사", "밤낚싯대")), Map.entry("FL-DLH-02", List.of("목도리빗질", "창가의솜이")),
      Map.entry("AV-CB-01", List.of("아침인사앵무", "장난감교대")), Map.entry("AV-SB-02", List.of("횃대옆의자", "아침짹짹")));

  private Long reviewId;
  private String productId;
  private String username;
  private int rating;
  private String content;
  private LocalDateTime createdAt;
  private LocalDateTime updatedAt;
  private List<ReviewEvaluation> evaluations = new ArrayList<>();

  public Long getReviewId() {
    return reviewId;
  }

  public void setReviewId(Long reviewId) {
    this.reviewId = reviewId;
  }

  public String getProductId() {
    return productId;
  }

  public void setProductId(String productId) {
    this.productId = productId;
  }

  public String getUsername() {
    return username;
  }

  public String getDisplayUsername() {
    List<String> aliases = productId == null ? null : DEMO_REVIEW_ALIASES.get(productId.stripTrailing());
    if (aliases == null) {
      return username;
    }
    if ("demo-review-author-sample-01".equals(username)) {
      return aliases.get(0);
    }
    if ("demo-review-author-sample-02".equals(username)) {
      return aliases.get(1);
    }
    return username;
  }

  public void setUsername(String username) {
    this.username = username;
  }

  public int getRating() {
    return rating;
  }

  public void setRating(int rating) {
    this.rating = rating;
  }

  public String getContent() {
    return content;
  }

  public void setContent(String content) {
    this.content = content;
  }

  public LocalDateTime getCreatedAt() {
    return createdAt;
  }

  public void setCreatedAt(LocalDateTime createdAt) {
    this.createdAt = createdAt;
  }

  public LocalDateTime getUpdatedAt() {
    return updatedAt;
  }

  public void setUpdatedAt(LocalDateTime updatedAt) {
    this.updatedAt = updatedAt;
  }

  public List<ReviewEvaluation> getEvaluations() {
    return evaluations;
  }

  public void setEvaluations(List<ReviewEvaluation> evaluations) {
    this.evaluations = evaluations == null ? new ArrayList<>() : evaluations;
  }

  /** Convenient for preselecting options when editing in JSP. */
  public Map<String, String> getEvaluationValues() {
    Map<String, String> result = new LinkedHashMap<>();
    for (ReviewEvaluation evaluation : evaluations) {
      result.put(evaluation.getMetricCode(), evaluation.getValueCode());
    }
    return result;
  }
}
