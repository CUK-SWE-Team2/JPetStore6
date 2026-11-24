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

    public Long getReviewId() { return reviewId; }
    public void setReviewId(Long reviewId) { this.reviewId = reviewId; }

    public String getProductId() { return productId; }
    public void setProductId(String productId) { this.productId = productId; }

    public String getUsername() { return username; }
    public void setUsername(String username) { this.username = username; }

    public int getRating() { return rating; }
    public void setRating(int rating) { this.rating = rating; }

    public String getContent() { return content; }
    public void setContent(String content) { this.content = content; }

    public LocalDateTime getCreatedAt() { return createdAt; }
    public void setCreatedAt(LocalDateTime createdAt) { this.createdAt = createdAt; }

    public LocalDateTime getUpdatedAt() { return updatedAt; }
    public void setUpdatedAt(LocalDateTime updatedAt) { this.updatedAt = updatedAt; }

    public List<ReviewEvaluation> getEvaluations() { return evaluations; }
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