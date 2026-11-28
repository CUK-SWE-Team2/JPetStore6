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
  @Autowired
  private ReviewMapper reviewMapper;
  @Autowired
  private JdbcTemplate jdbcTemplate;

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
    assertThat(reviewMapper.insertEvaluation(new ReviewEvaluation(review.getReviewId(), "ACTIVITY_LEVEL", "HIGH")))
        .isEqualTo(1);
    assertThat(reviewMapper.insertEvaluation(new ReviewEvaluation(review.getReviewId(), "WALK_BURDEN", "HIGH")))
        .isEqualTo(1);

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

    // 1. 구매 전에는 주문 기록이 없는지 JDBC로 확인
    Integer beforeCount = jdbcTemplate.queryForObject("SELECT COUNT(*) FROM orders " + "WHERE userid = ?",
        Integer.class, "j2ee");

    assertThat(beforeCount).isZero();

    // 2. 테스트용 주문 데이터 생성
    jdbcTemplate.execute(
        "INSERT INTO orders (orderid, userid, orderdate, " + "shipaddr1, shipcity, shipstate, shipzip, shipcountry, "
            + "billaddr1, billcity, billstate, billzip, billcountry, "
            + "courier, totalprice, billtofirstname, billtolastname, "
            + "shiptofirstname, shiptolastname, creditcard, exprdate, cardtype, locale) "
            + "VALUES (2000, 'j2ee', CURRENT_DATE, " + "'A', 'City', 'CA', '10000', 'USA', "
            + "'A', 'City', 'CA', '10000', 'USA', " + "'Courier', 10.00, 'A', 'B', 'A', 'B', "
            + "'1234', '01/2030', 'Visa', 'en')");

    // 3. 불독 상품(K9-BD-01)의 ITEM 구매 내역 추가
    jdbcTemplate.execute("INSERT INTO lineitem " + "(orderid, linenum, itemid, quantity, unitprice) "
        + "VALUES (2000, 1, 'EST-6', 1, 18.50)");

    // 4. JDBC로 주문과 상품 연결이 정상인지 확인
    Integer purchaseCount = jdbcTemplate.queryForObject(
        "SELECT COUNT(*) " + "FROM orders o " + "INNER JOIN lineitem li ON o.orderid = li.orderid "
            + "INNER JOIN item i ON li.itemid = i.itemid " + "WHERE o.userid = ? AND i.productid = ?",
        Integer.class, "j2ee", "K9-BD-01");

    assertThat(purchaseCount).isEqualTo(1);

    // 5. MyBatis Mapper로 구매 이력 검증
    assertThat(reviewMapper.countPurchasesByProductAndUser("K9-BD-01", "j2ee")).isEqualTo(1);

    // 6. 다른 사용자의 구매 이력은 없어야 함
    assertThat(reviewMapper.countPurchasesByProductAndUser("K9-BD-01", "ACID")).isZero();
  }

  @Test
  void uniqueProductUserPreventsDuplicateReviews() {
    reviewMapper.insertReview(newReview("j2ee", 5));
    assertThatThrownBy(() -> reviewMapper.insertReview(newReview("j2ee", 4))).isInstanceOf(RuntimeException.class);
  }
}