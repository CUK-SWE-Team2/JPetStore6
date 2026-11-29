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
import java.util.ArrayList;
import java.util.List;

public class PetFact {

  public boolean isWebSearchOnly() {
    return sources.stream().anyMatch(source -> "WEB_SEARCH".equals(source.getSourceType()))
        && sources.stream().allMatch(source -> "WEB_SEARCH".equals(source.getSourceType()));
  }

  public String getDisplaySummary() {
    return summaryText == null ? statusNote : summaryText;
  }

  private String evidenceStatus;

  public String getEvidenceStatus() {
    return evidenceStatus;
  }

  public void setEvidenceStatus(String evidenceStatus) {
    this.evidenceStatus = evidenceStatus;
  }

  private String valueOrigin;

  public String getValueOrigin() {
    return valueOrigin;
  }

  public void setValueOrigin(String valueOrigin) {
    this.valueOrigin = valueOrigin;
  }

  private Integer careMinMinutes;

  public Integer getCareMinMinutes() {
    return careMinMinutes;
  }

  public void setCareMinMinutes(Integer careMinMinutes) {
    this.careMinMinutes = careMinMinutes;
  }

  private Integer careMaxMinutes;

  public Integer getCareMaxMinutes() {
    return careMaxMinutes;
  }

  public void setCareMaxMinutes(Integer careMaxMinutes) {
    this.careMaxMinutes = careMaxMinutes;
  }

  private String carePeriod;

  public String getCarePeriod() {
    return carePeriod;
  }

  public void setCarePeriod(String carePeriod) {
    this.carePeriod = carePeriod;
  }

  private long factId;
  private String factKey;
  private String factType;
  private String scopeLevel;
  private String scopeSubject;
  private int revisionNo;
  private String verificationStatus;
  private String summaryText;
  private String statusNote;
  private LocalDateTime recordedAt;
  private String rubricCode;
  private Integer rubricVersion;
  private String criteriaText;
  private List<SourceReference> sources = new ArrayList<>();

  public long getFactId() {
    return factId;
  }

  public void setFactId(long factId) {
    this.factId = factId;
  }

  public String getFactKey() {
    return factKey;
  }

  public void setFactKey(String factKey) {
    this.factKey = factKey;
  }

  public String getFactType() {
    return factType;
  }

  public void setFactType(String factType) {
    this.factType = factType;
  }

  public String getScopeLevel() {
    return scopeLevel;
  }

  public void setScopeLevel(String scopeLevel) {
    this.scopeLevel = scopeLevel;
  }

  public String getScopeSubject() {
    return scopeSubject;
  }

  public void setScopeSubject(String scopeSubject) {
    this.scopeSubject = scopeSubject;
  }

  public int getRevisionNo() {
    return revisionNo;
  }

  public void setRevisionNo(int revisionNo) {
    this.revisionNo = revisionNo;
  }

  public String getVerificationStatus() {
    return verificationStatus;
  }

  public void setVerificationStatus(String verificationStatus) {
    this.verificationStatus = verificationStatus;
  }

  public String getSummaryText() {
    return summaryText;
  }

  public void setSummaryText(String summaryText) {
    this.summaryText = summaryText;
  }

  public String getStatusNote() {
    return statusNote;
  }

  public void setStatusNote(String statusNote) {
    this.statusNote = statusNote;
  }

  public LocalDateTime getRecordedAt() {
    return recordedAt;
  }

  public void setRecordedAt(LocalDateTime recordedAt) {
    this.recordedAt = recordedAt;
  }

  public String getRubricCode() {
    return rubricCode;
  }

  public void setRubricCode(String rubricCode) {
    this.rubricCode = rubricCode;
  }

  public Integer getRubricVersion() {
    return rubricVersion;
  }

  public void setRubricVersion(Integer rubricVersion) {
    this.rubricVersion = rubricVersion;
  }

  public String getCriteriaText() {
    return criteriaText;
  }

  public void setCriteriaText(String criteriaText) {
    this.criteriaText = criteriaText;
  }

  public List<SourceReference> getSources() {
    return sources;
  }

  public void setSources(List<SourceReference> sources) {
    this.sources = sources;
  }
}
