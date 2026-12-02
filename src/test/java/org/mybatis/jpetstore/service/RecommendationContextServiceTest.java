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

import static org.assertj.core.api.Assertions.assertThat;
import static org.mockito.Mockito.when;

import java.util.ArrayList;
import java.util.List;

import org.junit.jupiter.api.Test;
import org.junit.jupiter.api.extension.ExtendWith;
import org.mockito.InjectMocks;
import org.mockito.Mock;
import org.mockito.junit.jupiter.MockitoExtension;
import org.mybatis.jpetstore.domain.Category;
import org.mybatis.jpetstore.domain.Product;
import org.mybatis.jpetstore.domain.RecommendationContext;
import org.mybatis.jpetstore.domain.RecommendationIntake;
import org.mybatis.jpetstore.domain.Review;
import org.mybatis.jpetstore.domain.ReviewEvaluation;

@ExtendWith(MockitoExtension.class)
class RecommendationContextServiceTest {

  @Mock
  private CatalogService catalogService;
  @Mock
  private ReviewService reviewService;
  @Mock
  private PetDetailService petDetailService;
  @InjectMocks
  private RecommendationContextService service;

  private static Product product(String id, String name, String description) {
    Product product = new Product();
    product.setProductId(id);
    product.setName(name);
    product.setDescription(description);
    return product;
  }

  private static Review review(long id, String username, int rating, String content) {
    Review review = new Review();
    review.setReviewId(id);
    review.setUsername(username);
    review.setRating(rating);
    review.setContent(content);
    review.setEvaluations(List.of(new ReviewEvaluation(id, "WALK_BURDEN", "HIGH")));
    return review;
  }

  private void givenDogs(Product... products) {
    Category category = new Category();
    category.setCategoryId("DOGS");
    category.setName("Dogs");
    when(catalogService.getCategory("DOGS")).thenReturn(category);
    when(catalogService.getProductListByCategory("DOGS")).thenReturn(List.of(products));
  }

  @Test
  void stripsHtmlAndMarksMissingData() {
    givenDogs(product("K9BD", "Bulldog", "<image src=\"../images/bulldog_icon.gif\">Friendly dog"));
    when(reviewService.countReviews("K9BD")).thenReturn(0);

    RecommendationContext context = service.build(new RecommendationIntake("j2ee", List.of(), "DOGS"));

    assertThat(context.getText()).contains("K9BD Bulldog: Friendly dog").doesNotContain("<image")
        .contains("[현재 기르는 동물] 없음").contains("상세정보: 확인 필요").contains("아직 리뷰 없음");
    assertThat(context.getReviews()).isEmpty();
    assertThat(context.getCandidates()).hasSize(1);
  }

  @Test
  void anonymizesReviewsWithSequentialAliases() {
    givenDogs(product("K9BD", "Bulldog", "a"), product("K9PO", "Poodle", "b"));
    when(reviewService.countReviews("K9BD")).thenReturn(2);
    when(reviewService.averageRating("K9BD")).thenReturn(4.0);
    when(reviewService.countReviews("K9PO")).thenReturn(1);
    when(reviewService.averageRating("K9PO")).thenReturn(4.0);
    when(reviewService.getReviewsByProductId("K9BD", RecommendationContextService.MAX_REVIEWS_PER_PRODUCT))
        .thenReturn(List.of(review(987654, "secretuser", 5, "산책이 많이\n필요해요"), review(987655, "other", 3, "보통")));
    when(reviewService.getReviewsByProductId("K9PO", RecommendationContextService.MAX_REVIEWS_PER_PRODUCT))
        .thenReturn(List.of(review(111222, "third", 4, "좋아요")));

    RecommendationContext context = service.build(new RecommendationIntake("j2ee", List.of("고양이", "금붕어"), "DOGS"));

    assertThat(context.getReviews()).containsOnlyKeys("R1", "R2", "R3");
    assertThat(context.getReviews().get("R1").getReviewId()).isEqualTo(987654L);
    assertThat(context.getReviews().get("R1").getProductId()).isEqualTo("K9BD");
    assertThat(context.getReviews().get("R1").getSentences()).containsExactly("산책이 많이 필요해요");
    assertThat(context.getReviews().get("R1").getMetrics()).containsEntry("산책 부담", "많음");
    assertThat(context.getReviews().get("R1").getRating()).isEqualTo(5);
    assertThat(context.getReviews().get("R3").getProductId()).isEqualTo("K9PO");
    assertThat(context.getText()).contains("고양이, 금붕어").contains("리뷰 2건, 평균 별점 4.0")
        .contains("R1 별점 5, 산책 부담=많음\n    R1-1 산책이 많이 필요해요").contains("R3 별점 4")
        .doesNotContain("secretuser", "other", "third", "987654", "111222");
  }

  @Test
  void clipsLongContentAndCapsReviewsButAveragesAll() {
    givenDogs(product("K9BD", "Bulldog", "a"));
    List<Review> reviews = new ArrayList<>();
    reviews.add(review(1, "u", 5, "가".repeat(RecommendationContextService.MAX_REVIEW_CHARS + 50)));
    for (int i = 2; i <= RecommendationContextService.MAX_REVIEWS_PER_PRODUCT + 5; i++) {
      reviews.add(review(i, "u", 1, "x"));
    }
    when(reviewService.countReviews("K9BD")).thenReturn(reviews.size());
    when(reviewService.averageRating("K9BD")).thenReturn(1.3);
    when(reviewService.getReviewsByProductId("K9BD", RecommendationContextService.MAX_REVIEWS_PER_PRODUCT))
        .thenReturn(reviews.subList(0, RecommendationContextService.MAX_REVIEWS_PER_PRODUCT));

    RecommendationContext context = service.build(new RecommendationIntake("j2ee", List.of(), "DOGS"));

    assertThat(context.getReviews()).hasSize(RecommendationContextService.MAX_REVIEWS_PER_PRODUCT);
    assertThat(context.getText()).contains("가".repeat(RecommendationContextService.MAX_REVIEW_CHARS) + "…")
        .doesNotContain("가".repeat(RecommendationContextService.MAX_REVIEW_CHARS + 1)).contains("리뷰 15건");
  }

  @Test
  void includesOnlyVerifiedFactsAndMarksProductOfficial() {
    givenDogs(product("K9BD", "Bulldog", "a"), product("K9PO", "Poodle", "b"));
    when(reviewService.countReviews(org.mockito.ArgumentMatchers.anyString())).thenReturn(0);
    org.mybatis.jpetstore.domain.PetFact verified = new org.mybatis.jpetstore.domain.PetFact();
    verified.setVerificationStatus("VERIFIED");
    verified.setFactType("LIFESPAN");
    verified.setSummaryText("10-12 years");
    verified.setSources(List.of());
    org.mybatis.jpetstore.domain.PetFact unknown = new org.mybatis.jpetstore.domain.PetFact();
    unknown.setVerificationStatus("UNKNOWN");
    unknown.setFactType("CARE_DIFFICULTY");
    unknown.setSources(List.of());
    when(petDetailService.getPetFactsByProductId("K9BD")).thenReturn(List.of(verified, unknown));
    when(petDetailService.getPetFactsByProductId("K9PO")).thenReturn(List.of(unknown));

    RecommendationContext context = service.build(new RecommendationIntake("j2ee", List.of(), "DOGS"));

    assertThat(context.getOfficialProductIds()).containsExactly("K9BD");
    assertThat(context.getText()).contains("LIFESPAN: 10-12 years").doesNotContain("CARE_DIFFICULTY");
  }

  @Test
  void splitsReviewBodyIntoNumberedSentences() {
    assertThat(RecommendationContextService.sentences("산책을 좋아해요. 털이 많이 빠져요! 괜찮나요? 네")).containsExactly("산책을 좋아해요.",
        "털이 많이 빠져요!", "괜찮나요?", "네");
    assertThat(RecommendationContextService.sentences("")).isEmpty();

    givenDogs(product("K9BD", "Bulldog", "a"));
    when(reviewService.countReviews("K9BD")).thenReturn(1);
    when(reviewService.averageRating("K9BD")).thenReturn(4.0);
    when(reviewService.getReviewsByProductId("K9BD", RecommendationContextService.MAX_REVIEWS_PER_PRODUCT))
        .thenReturn(List.of(review(1, "u", 4, "산책을 좋아해요. 털이 많이 빠져요.")));

    RecommendationContext context = service.build(new RecommendationIntake("j2ee", List.of(), "DOGS"));

    assertThat(context.getText()).contains("    R1-1 산책을 좋아해요.\n").contains("    R1-2 털이 많이 빠져요.\n");
  }
}
