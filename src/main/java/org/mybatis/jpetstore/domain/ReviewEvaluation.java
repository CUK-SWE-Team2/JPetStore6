package org.mybatis.jpetstore.domain;

import java.io.Serializable;

public class ReviewEvaluation implements Serializable {
    private static final long serialVersionUID = 1L;

    private Long reviewId;
    private String metricCode;
    private String valueCode;

    public ReviewEvaluation() { }

    public ReviewEvaluation(Long reviewId, String metricCode, String valueCode) {
        this.reviewId = reviewId;
        this.metricCode = metricCode;
        this.valueCode = valueCode;
    }

    public Long getReviewId() { return reviewId; }
    public void setReviewId(Long reviewId) { this.reviewId = reviewId; }

    public String getMetricCode() { return metricCode; }
    public void setMetricCode(String metricCode) { this.metricCode = metricCode; }

    public String getValueCode() { return valueCode; }
    public void setValueCode(String valueCode) { this.valueCode = valueCode; }

    public String getMetricLabel() {
        return ReviewCriteria.getMetricLabel(metricCode);
    }

    public String getValueLabel() {
        return ReviewCriteria.getValueLabel(metricCode, valueCode);
    }
}