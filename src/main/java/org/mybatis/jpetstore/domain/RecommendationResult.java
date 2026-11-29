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
import java.util.stream.Collectors;

/** 최종 추천 결과. 상품 하나, 요약, 그리고 회원의 어떤 답변이 어떤 특성과 맞았는지를 담는다. */
public class RecommendationResult implements Serializable {
  private static final long serialVersionUID = 1L;

  /** 근거 구분 값. 공식 상세정보는 상세정보 테이블이 생기면 추가한다. */
  public static final String BASIS_DESCRIPTION = "description";
  public static final String BASIS_REVIEW = "review";

  /** 회원의 답변 하나와 상품 특성 하나의 연결. */
  public static final class Match implements Serializable {
    private static final long serialVersionUID = 1L;

    private final String answer;
    private final String trait;
    private final String basis;
    private final List<String> reviewLines;

    public Match(String answer, String trait, String basis, List<String> reviewLines) {
      this.answer = answer;
      this.trait = trait;
      this.basis = basis;
      this.reviewLines = List.copyOf(reviewLines);
    }

    public String getAnswer() {
      return answer;
    }

    public String getTrait() {
      return trait;
    }

    /** {@link #BASIS_DESCRIPTION} 또는 {@link #BASIS_REVIEW}. */
    public String getBasis() {
      return basis;
    }

    /** 이 연결의 근거가 된 익명 리뷰 텍스트. 근거가 review일 때만 값이 있다. */
    public List<String> getReviewLines() {
      return reviewLines;
    }
  }

  private final Product product;
  private final String summary;
  private final List<Match> matches;

  public RecommendationResult(Product product, String summary, List<Match> matches) {
    this.product = product;
    this.summary = summary;
    this.matches = List.copyOf(matches);
  }

  public Product getProduct() {
    return product;
  }

  public String getSummary() {
    return summary;
  }

  public List<Match> getMatches() {
    return matches;
  }

  public List<Match> getDescriptionMatches() {
    return matches.stream().filter(m -> BASIS_DESCRIPTION.equals(m.getBasis())).collect(Collectors.toList());
  }

  public List<Match> getReviewMatches() {
    return matches.stream().filter(m -> BASIS_REVIEW.equals(m.getBasis())).collect(Collectors.toList());
  }
}
