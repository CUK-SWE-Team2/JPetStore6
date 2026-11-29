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

import java.util.LinkedHashMap;
import java.util.List;
import java.util.Locale;
import java.util.Map;
import java.util.stream.Collectors;

import org.mybatis.jpetstore.domain.Category;
import org.mybatis.jpetstore.domain.Product;
import org.mybatis.jpetstore.domain.RecommendationContext;
import org.mybatis.jpetstore.domain.RecommendationContext.ReviewRef;
import org.mybatis.jpetstore.domain.RecommendationIntake;
import org.mybatis.jpetstore.domain.Review;
import org.springframework.stereotype.Service;

/** AI가 보는 익명 처리된 후보와 리뷰 텍스트를 만든다. */
@Service
public class RecommendationContextService {
  static final int MAX_REVIEWS_PER_PRODUCT = 10;
  static final int MAX_REVIEW_CHARS = 300;

  private final CatalogService catalogService;
  private final ReviewService reviewService;

  public RecommendationContextService(CatalogService catalogService, ReviewService reviewService) {
    this.catalogService = catalogService;
    this.reviewService = reviewService;
  }

  public RecommendationContext build(RecommendationIntake intake) {
    Category category = catalogService.getCategory(intake.getCategoryId());
    List<Product> products = catalogService.getProductListByCategory(intake.getCategoryId());
    Map<String, ReviewRef> refs = new LinkedHashMap<>();
    StringBuilder text = new StringBuilder();
    text.append("[카테고리] ").append(category.getName()).append('\n');
    text.append("[현재 기르는 동물] ")
        .append(intake.getCurrentPets().isEmpty() ? "없음" : String.join(", ", intake.getCurrentPets())).append('\n');
    text.append("[후보]\n");
    for (Product product : products) {
      text.append("- ").append(product.getProductId()).append(' ').append(product.getName()).append(": ")
          .append(stripTags(product.getDescription())).append('\n');
      // ponytail: 아직 상세정보 테이블이 없다. pet_fact 테이블이 들어오면 이 줄을 실제 정보로 교체한다.
      text.append("  상세정보: 확인 필요\n");
      int total = reviewService.countReviews(product.getProductId());
      if (total == 0) {
        text.append("  리뷰: 아직 리뷰 없음\n");
        continue;
      }
      double average = reviewService.averageRating(product.getProductId());
      text.append(String.format(Locale.ROOT, "  리뷰 %d건, 평균 별점 %.1f%n", total, average));
      for (Review review : reviewService.getReviewsByProductId(product.getProductId(), MAX_REVIEWS_PER_PRODUCT)) {
        String alias = "R" + (refs.size() + 1);
        String evaluations = review.getEvaluations().stream().map(e -> e.getMetricLabel() + "=" + e.getValueLabel())
            .collect(Collectors.joining(", "));
        String line = "별점 " + review.getRating() + (evaluations.isEmpty() ? "" : ", " + evaluations) + " | "
            + clip(review.getContent());
        refs.put(alias, new ReviewRef(review.getReviewId(), product.getProductId(), line));
        text.append("  ").append(alias).append(' ').append(line).append('\n');
      }
    }
    return new RecommendationContext(products, text.toString(), refs);
  }

  private static String stripTags(String html) {
    return html == null ? "" : html.replaceAll("<[^>]*>", "").strip();
  }

  private static String clip(String content) {
    String flat = content == null ? "" : content.replaceAll("\\s+", " ").strip();
    return flat.codePointCount(0, flat.length()) <= MAX_REVIEW_CHARS ? flat
        : flat.substring(0, flat.offsetByCodePoints(0, MAX_REVIEW_CHARS)) + "…";
  }
}
