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
package org.mybatis.jpetstore.service;

import java.util.ArrayList;
import java.util.List;
import java.util.Map;

import org.mybatis.jpetstore.domain.Product;
import org.mybatis.jpetstore.domain.Review;
import org.mybatis.jpetstore.domain.ReviewCriteria;
import org.mybatis.jpetstore.domain.ReviewEvaluation;
import org.mybatis.jpetstore.mapper.ReviewMapper;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

@Service
public class ReviewService {
  private final ReviewMapper reviewMapper;
  private final CatalogService catalogService;

  public ReviewService(ReviewMapper reviewMapper, CatalogService catalogService) {
    this.reviewMapper = reviewMapper;
    this.catalogService = catalogService;
  }

  @Transactional(readOnly = true)
  public List<Review> getReviewsByProductId(String productId) {
    List<Review> reviews = reviewMapper.getReviewsByProductId(productId);
    for (Review review : reviews) {
      review.setEvaluations(reviewMapper.getEvaluationsByReviewId(review.getReviewId()));
    }
    return reviews;
  }

  /** 앞의 {@code limit}건만 가져와서, 리뷰별 평가 항목 조회가 최대 {@code limit}번만 실행되게 한다. */
  @Transactional(readOnly = true)
  public List<Review> getReviewsByProductId(String productId, int limit) {
    List<Review> reviews = reviewMapper.getReviewsByProductId(productId);
    List<Review> first = reviews.subList(0, Math.min(reviews.size(), limit));
    for (Review review : first) {
      review.setEvaluations(reviewMapper.getEvaluationsByReviewId(review.getReviewId()));
    }
    return first;
  }

  @Transactional(readOnly = true)
  public Review getReviewByProductAndUser(String productId, String username) {
    Review review = reviewMapper.getReviewByProductAndUser(productId, username);
    if (review != null) {
      review.setEvaluations(reviewMapper.getEvaluationsByReviewId(review.getReviewId()));
    }
    return review;
  }

  public boolean hasPurchased(String productId, String username) {
    return username != null && reviewMapper.countPurchasesByProductAndUser(productId, username) > 0;
  }

  public int countReviews(String productId) {
    return reviewMapper.countReviewsByProductId(productId);
  }

  public double averageRating(String productId) {
    Double average = reviewMapper.getAverageRatingByProductId(productId);
    return average == null ? 0.0 : average;
  }

  @Transactional
  public void saveReview(String productId, Long reviewId, String username, int rating, String content,
      Map<String, String> submitted) {
    if (username == null || username.isBlank()) {
      throw new SecurityException("로그인이 필요합니다.");
    }
    Product product = catalogService.getProduct(productId);
    if (product == null) {
      throw new IllegalArgumentException("존재하지 않는 상품입니다.");
    }
    if (rating < 1 || rating > 5) {
      throw new IllegalArgumentException("별점은 1~5점 중 선택해 주세요.");
    }
    String cleanedContent = content == null ? null : content.trim();
    if (cleanedContent != null && cleanedContent.length() > 2000) {
      throw new IllegalArgumentException("자유 후기는 2,000자 이하로 작성해 주세요.");
    }
    if (cleanedContent != null && cleanedContent.isEmpty())
      cleanedContent = null;

    if (!hasPurchased(productId, username)) {
      throw new SecurityException("해당 상품의 구매 내역이 있는 회원만 리뷰를 작성할 수 있습니다.");
    }

    List<ReviewEvaluation> evaluations = validateEvaluations(product.getCategoryId(), submitted);

    Review review;
    if (reviewId == null) {
      if (reviewMapper.getReviewByProductAndUser(productId, username) != null) {
        throw new IllegalStateException("이미 작성한 리뷰가 있습니다. 기존 리뷰를 수정해 주세요.");
      }
      review = new Review();
      review.setProductId(productId);
      review.setUsername(username);
      review.setRating(rating);
      review.setContent(cleanedContent);
      reviewMapper.insertReview(review);
      if (review.getReviewId() == null) {
        throw new IllegalStateException("리뷰 번호를 생성하지 못했습니다.");
      }
    } else {
      Review existing = reviewMapper.getReviewById(reviewId);
      if (existing == null || !username.equals(existing.getUsername()) || !productId.equals(existing.getProductId())) {
        throw new SecurityException("본인의 리뷰만 수정할 수 있습니다.");
      }
      review = existing;
      review.setRating(rating);
      review.setContent(cleanedContent);
      if (reviewMapper.updateReview(review) != 1) {
        throw new IllegalStateException("리뷰 수정에 실패했습니다.");
      }
      reviewMapper.deleteEvaluationsByReviewId(reviewId);
    }

    for (ReviewEvaluation evaluation : evaluations) {
      evaluation.setReviewId(review.getReviewId());
      reviewMapper.insertEvaluation(evaluation);
    }
  }

  @Transactional
  public void deleteReview(Long reviewId, String productId, String username) {
    if (username == null || username.isBlank()) {
      throw new SecurityException("로그인이 필요합니다.");
    }
    Review review = reviewMapper.getReviewById(reviewId);
    if (review == null || !username.equals(review.getUsername()) || !productId.equals(review.getProductId())) {
      throw new SecurityException("본인의 리뷰만 삭제할 수 있습니다.");
    }
    reviewMapper.deleteEvaluationsByReviewId(reviewId);
    if (reviewMapper.deleteReview(reviewId, productId, username) != 1) {
      throw new IllegalStateException("리뷰 삭제에 실패했습니다.");
    }
  }

  private List<ReviewEvaluation> validateEvaluations(String categoryId, Map<String, String> submitted) {
    List<ReviewEvaluation> result = new ArrayList<>();
    String experience = submitted.get("EXPERIENCE_PERIOD");
    boolean noExperience = "NO_EXPERIENCE".equals(experience);

    for (ReviewCriteria.Metric metric : ReviewCriteria.getAllMetrics(categoryId)) {
      String value = submitted.get(metric.getCode());
      if (value == null || value.isBlank())
        continue;
      if (!metric.getOptions().containsKey(value)) {
        throw new IllegalArgumentException(metric.getLabel() + " 선택값이 올바르지 않습니다.");
      }
      // Non-owners may rate a purchase, but must not submit animal-care observations.
      if (noExperience && !"EXPERIENCE_PERIOD".equals(metric.getCode()))
        continue;
      result.add(new ReviewEvaluation(null, metric.getCode(), value));
    }
    return result;
  }
}