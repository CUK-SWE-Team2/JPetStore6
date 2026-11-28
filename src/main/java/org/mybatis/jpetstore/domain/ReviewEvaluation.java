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

public class ReviewEvaluation implements Serializable {
  private static final long serialVersionUID = 1L;

  private Long reviewId;
  private String metricCode;
  private String valueCode;

  public ReviewEvaluation() {
  }

  public ReviewEvaluation(Long reviewId, String metricCode, String valueCode) {
    this.reviewId = reviewId;
    this.metricCode = metricCode;
    this.valueCode = valueCode;
  }

  public Long getReviewId() {
    return reviewId;
  }

  public void setReviewId(Long reviewId) {
    this.reviewId = reviewId;
  }

  public String getMetricCode() {
    return metricCode;
  }

  public void setMetricCode(String metricCode) {
    this.metricCode = metricCode;
  }

  public String getValueCode() {
    return valueCode;
  }

  public void setValueCode(String valueCode) {
    this.valueCode = valueCode;
  }

  public String getMetricLabel() {
    return ReviewCriteria.getMetricLabel(metricCode);
  }

  public String getValueLabel() {
    return ReviewCriteria.getValueLabel(metricCode, valueCode);
  }
}