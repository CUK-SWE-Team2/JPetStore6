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
    if ("demo-review-author-sample-01".equals(username)) {
      return "모카집사";
    }
    if ("demo-review-author-sample-02".equals(username)) {
      return "주말산책";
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
