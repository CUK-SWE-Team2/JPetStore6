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
import java.util.Date;

/** 저장된 AI 추천 내역 한 건. */
public class RecommendationHistory implements Serializable {
  private static final long serialVersionUID = 1L;

  private static final int SHORT_LENGTH = 40;

  private Long historyId;
  private String categoryId;
  private String productId;
  private String productName;
  private String currentPets;
  private String summary;
  private Date createdAt;
  private boolean detailAvailable;
  private byte[] snapshot;

  public Long getHistoryId() {
    return historyId;
  }

  public void setHistoryId(Long historyId) {
    this.historyId = historyId;
  }

  public String getCategoryId() {
    return categoryId;
  }

  public void setCategoryId(String categoryId) {
    this.categoryId = categoryId;
  }

  public String getProductId() {
    return productId;
  }

  public void setProductId(String productId) {
    this.productId = productId;
  }

  public String getProductName() {
    return productName;
  }

  public void setProductName(String productName) {
    this.productName = productName;
  }

  public String getCurrentPets() {
    return currentPets;
  }

  public void setCurrentPets(String currentPets) {
    this.currentPets = currentPets;
  }

  public String getSummary() {
    return summary;
  }

  public void setSummary(String summary) {
    this.summary = summary;
  }

  /** 목록에 보여줄 한 줄 요약. */
  public String getShortSummary() {
    if (summary == null || summary.length() <= SHORT_LENGTH) {
      return summary;
    }
    return summary.substring(0, SHORT_LENGTH).strip() + "…";
  }

  public byte[] getSnapshot() {
    return snapshot;
  }

  public void setSnapshot(byte[] snapshot) {
    this.snapshot = snapshot;
  }

  public boolean isDetailAvailable() {
    return detailAvailable;
  }

  public void setDetailAvailable(boolean detailAvailable) {
    this.detailAvailable = detailAvailable;
  }

  public Date getCreatedAt() {
    return createdAt;
  }

  public void setCreatedAt(Date createdAt) {
    this.createdAt = createdAt;
  }
}
