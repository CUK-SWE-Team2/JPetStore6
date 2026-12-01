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

import java.io.Serializable;
import java.util.Collections;
import java.util.LinkedHashMap;
import java.util.List;
import java.util.Map;
import java.util.Set;

/**
 * 후보 상품과 AI에 보내는 익명 처리된 텍스트. 리뷰 별칭(R1, R2, ...)은 서버에서만 실제 리뷰와 연결된다.
 */
public class RecommendationContext implements Serializable {
  private static final long serialVersionUID = 1L;

  /** AI가 본 리뷰 하나. */
  public static final class ReviewRef implements Serializable {
    private static final long serialVersionUID = 1L;

    private final Long reviewId;
    private final String productId;
    private final int rating;
    private final List<String> sentences;
    private final Map<String, String> metrics;

    /**
     * @param sentences
     *          AI에 보낸 리뷰 본문을 문장으로 나눈 것. "R1-2"는 R1의 두 번째 문장이다
     * @param metrics
     *          평가 항목 이름과 값(예: 털 관리 부담 = 쉬움)
     */
    public ReviewRef(Long reviewId, String productId, int rating, List<String> sentences, Map<String, String> metrics) {
      this.reviewId = reviewId;
      this.productId = productId;
      this.rating = rating;
      this.sentences = List.copyOf(sentences);
      this.metrics = Collections.unmodifiableMap(new LinkedHashMap<>(metrics));
    }

    public Long getReviewId() {
      return reviewId;
    }

    public String getProductId() {
      return productId;
    }

    public int getRating() {
      return rating;
    }

    /** AI에 보낸 그대로의 익명 처리된 리뷰 문장. 회원에게 보여줘도 안전하다. */
    public List<String> getSentences() {
      return sentences;
    }

    public Map<String, String> getMetrics() {
      return metrics;
    }
  }

  private final List<Product> candidates;
  private final String text;
  private final Map<String, ReviewRef> reviews;
  private final Set<String> officialProductIds;

  public RecommendationContext(List<Product> candidates, String text, Map<String, ReviewRef> reviews) {
    this(candidates, text, reviews, Set.of());
  }

  public RecommendationContext(List<Product> candidates, String text, Map<String, ReviewRef> reviews,
      Set<String> officialProductIds) {
    this.candidates = List.copyOf(candidates);
    this.text = text;
    this.reviews = Map.copyOf(reviews);
    this.officialProductIds = Set.copyOf(officialProductIds);
  }

  /** 공식 자료로 확인된 상세정보가 AI에 전달된 상품 id. */
  public Set<String> getOfficialProductIds() {
    return officialProductIds;
  }

  public List<Product> getCandidates() {
    return candidates;
  }

  /** 프롬프트에 들어가는 내용. 아이디, 리뷰 번호, 날짜는 들어 있지 않다. */
  public String getText() {
    return text;
  }

  /** "R1" 같은 별칭과 그 뒤의 실제 리뷰를 연결한다. */
  public Map<String, ReviewRef> getReviews() {
    return reviews;
  }
}
