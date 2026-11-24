package org.mybatis.jpetstore.mapper;

import static org.assertj.core.api.Assertions.assertThat;
import static org.assertj.core.api.Assertions.assertThatThrownBy;

import org.junit.jupiter.api.Test;
import org.junit.jupiter.api.extension.ExtendWith;
import org.mybatis.jpetstore.domain.Review;
import org.mybatis.jpetstore.domain.ReviewEvaluation;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.test.context.ContextConfiguration;
import org.springframework.test.context.junit.jupiter.SpringExtension;
import org.springframework.transaction.annotation.Transactional;

@ExtendWith(SpringExtension.class)
@ContextConfiguration(classes = MapperTestContext.class)
@Transactional
class ReviewMapperTest {
    @Autowired private ReviewMapper reviewMapper;
    @Autowired private JdbcTemplate jdbcTemplate;

    private Review newReview(String user, int rating) {
        Review review = new Review();
        review.setProductId("K9-BD-01");
        review.setUsername(user);
        review.setRating(rating);
        review.setContent("Friendly dog");
        return review;
    }

    @Test
    void insertAndReadWithEvaluations() {
        Review review = newReview("j2ee", 5);
        assertThat(reviewMapper.insertReview(review)).isEqualTo(1);
        assertThat(review.getReviewId()).isNotNull();
        assertThat(reviewMapper.insertEvaluation(new ReviewEvaluation(
                review.getReviewId(), "ACTIVITY_LEVEL", "HIGH"))).isEqualTo(1);
        assertThat(reviewMapper.insertEvaluation(new ReviewEvaluation(
                review.getReviewId(), "WALK_BURDEN", "HIGH"))).isEqualTo(1);

        Review saved = reviewMapper.getReviewById(review.getReviewId());
        assertThat(saved.getRating()).isEqualTo(5);
        assertThat(saved.getCreatedAt()).isNotNull();
        assertThat(reviewMapper.getEvaluationsByReviewId(review.getReviewId())).hasSize(2);
        assertThat(reviewMapper.countReviewsByProductId("K9-BD-01")).isEqualTo(1);
        assertThat(reviewMapper.getAverageRatingByProductId("K9-BD-01")).isEqualTo(5.0);
    }

    @Test
    void updateAndDeleteCheckAuthor() {
        Review review = newReview("j2ee", 5);
        reviewMapper.insertReview(review);
        review.setRating(3);
        review.setUsername("ACID");
        assertThat(reviewMapper.updateReview(review)).isZero();
        review.setUsername("j2ee");
        assertThat(reviewMapper.updateReview(review)).isEqualTo(1);
        assertThat(reviewMapper.getReviewById(review.getReviewId()).getRating()).isEqualTo(3);
        assertThat(reviewMapper.deleteReview(review.getReviewId(), "K9-BD-01", "ACID")).isZero();
        assertThat(reviewMapper.deleteReview(review.getReviewId(), "K9-BD-01", "j2ee")).isEqualTo(1);
    }

    @Test
    void purchaseQueryUsesExistingOrderItemProductRelationship() {
        assertThat(reviewMapper.countPurchasesByProductAndUser("K9-BD-01", "j2ee")).isZero();

        jdbcTemplate.execute(
                "INSERT INTO orders (orderid, userid, orderdate, " +
                        "shipaddr1, shipcity, shipstate, shipzip, shipcountry, " +
                        "billaddr1, billcity, billstate, billzip, billcountry, " +
                        "courier, totalprice, billtofirstname, billtolastname, " +
                        "shiptofirstname, shiptolastname, creditcard, exprdate, cardtype, locale) " +
                        "VALUES (2000, 'j2ee', CURRENT_DATE, " +
                        "'A', 'City', 'CA', '10000', 'USA', " +
                        "'A', 'City', 'CA', '10000', 'USA', " +
                        "'Courier', 10.00, 'A', 'B', 'A', 'B', " +
                        "'1234', '01/2030', 'Visa', 'en')");
        jdbcTemplate.execute(
                "INSERT INTO lineitem (orderid, linenum, itemid, quantity, unitprice) " +
                        "VALUES (2000, 1, 'EST-6', 1, 18.50)");

        assertThat(reviewMapper.countPurchasesByProductAndUser("K9-BD-01", "j2ee")).isEqualTo(1);
        assertThat(reviewMapper.countPurchasesByProductAndUser("K9-BD-01", "ACID")).isZero();
    }

    @Test
    void uniqueProductUserPreventsDuplicateReviews() {
        reviewMapper.insertReview(newReview("j2ee", 5));
        assertThatThrownBy(() -> reviewMapper.insertReview(newReview("j2ee", 4)))
                .isInstanceOf(RuntimeException.class);
    }
}