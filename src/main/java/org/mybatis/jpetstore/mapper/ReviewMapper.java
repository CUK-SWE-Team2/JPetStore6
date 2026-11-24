package org.mybatis.jpetstore.mapper;

import java.util.List;
import org.apache.ibatis.annotations.Param;
import org.mybatis.jpetstore.domain.Review;
import org.mybatis.jpetstore.domain.ReviewEvaluation;

public interface ReviewMapper {
    int insertReview(Review review);
    Review getReviewById(@Param("reviewId") Long reviewId);
    Review getReviewByProductAndUser(@Param("productId") String productId,
                                     @Param("username") String username);
    List<Review> getReviewsByProductId(@Param("productId") String productId);
    int updateReview(Review review);
    int deleteReview(@Param("reviewId") Long reviewId,
                     @Param("productId") String productId,
                     @Param("username") String username);

    int insertEvaluation(ReviewEvaluation evaluation);
    List<ReviewEvaluation> getEvaluationsByReviewId(@Param("reviewId") Long reviewId);
    int deleteEvaluationsByReviewId(@Param("reviewId") Long reviewId);

    int countReviewsByProductId(@Param("productId") String productId);
    Double getAverageRatingByProductId(@Param("productId") String productId);
    int countPurchasesByProductAndUser(@Param("productId") String productId,
                                       @Param("username") String username);
}