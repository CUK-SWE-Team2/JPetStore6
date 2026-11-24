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
package org.mybatis.jpetstore.mapper;

import java.util.List;

import org.apache.ibatis.annotations.Param;
import org.mybatis.jpetstore.domain.Review;
import org.mybatis.jpetstore.domain.ReviewEvaluation;

public interface ReviewMapper {
  int insertReview(Review review);

  Review getReviewById(@Param("reviewId") Long reviewId);

  Review getReviewByProductAndUser(@Param("productId") String productId, @Param("username") String username);

  List<Review> getReviewsByProductId(@Param("productId") String productId);

  int updateReview(Review review);

  int deleteReview(@Param("reviewId") Long reviewId, @Param("productId") String productId,
      @Param("username") String username);

  int insertEvaluation(ReviewEvaluation evaluation);

  List<ReviewEvaluation> getEvaluationsByReviewId(@Param("reviewId") Long reviewId);

  int deleteEvaluationsByReviewId(@Param("reviewId") Long reviewId);

  int countReviewsByProductId(@Param("productId") String productId);

  Double getAverageRatingByProductId(@Param("productId") String productId);

  int countPurchasesByProductAndUser(@Param("productId") String productId, @Param("username") String username);
}
