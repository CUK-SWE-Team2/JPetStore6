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
import java.util.List;
import java.util.Map;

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
    private final String line;

    public ReviewRef(Long reviewId, String productId, String line) {
      this.reviewId = reviewId;
      this.productId = productId;
      this.line = line;
    }

    public Long getReviewId() {
      return reviewId;
    }

    public String getProductId() {
      return productId;
    }

    /** AI에 보낸 그대로의 익명 처리된 리뷰 텍스트. 회원에게 보여줘도 안전하다. */
    public String getLine() {
      return line;
    }
  }

  private final List<Product> candidates;
  private final String text;
  private final Map<String, ReviewRef> reviews;

  public RecommendationContext(List<Product> candidates, String text, Map<String, ReviewRef> reviews) {
    this.candidates = List.copyOf(candidates);
    this.text = text;
    this.reviews = Map.copyOf(reviews);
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
