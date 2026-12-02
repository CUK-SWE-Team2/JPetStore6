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
import java.util.ArrayList;
import java.util.List;
import java.util.Set;
import java.util.stream.Collectors;

/** 최종 추천 결과. 상품 하나, 요약, 그리고 회원의 어떤 답변이 어떤 특성과 맞았는지를 담는다. */
public class RecommendationResult implements Serializable {
  private static final long serialVersionUID = 1L;

  /** 근거 구분 값. */
  public static final String BASIS_OFFICIAL = "official";
  public static final String BASIS_DESCRIPTION = "description";
  public static final String BASIS_REVIEW = "review";

  /** 회원의 답변 하나와 상품 특성 하나의 연결. */
  public static final class Match implements Serializable {
    private static final long serialVersionUID = 1L;

    private final String answer;
    private final String trait;
    private final String basis;
    private final List<ReviewEvidence> reviews;

    public Match(String answer, String trait, String basis, List<ReviewEvidence> reviews) {
      this.answer = answer;
      this.trait = trait;
      this.basis = basis;
      this.reviews = List.copyOf(reviews);
    }

    public String getAnswer() {
      return answer;
    }

    public String getTrait() {
      return trait;
    }

    /** {@link #BASIS_OFFICIAL}, {@link #BASIS_DESCRIPTION} 또는 {@link #BASIS_REVIEW}. */
    public String getBasis() {
      return basis;
    }

    /** 이 연결의 근거가 된 익명 리뷰. 근거가 review일 때만 값이 있다. */
    public List<ReviewEvidence> getReviews() {
      return reviews;
    }
  }

  /** 근거로 보여줄 리뷰 하나. 근거가 된 문장과 평가 항목은 강조하고, 나머지 문장은 "…"로 줄인다. */
  public static final class ReviewEvidence implements Serializable {
    private static final long serialVersionUID = 1L;
    private static final String ELLIPSIS = "…";

    /** 평가 항목 하나. */
    public static final class Metric implements Serializable {
      private static final long serialVersionUID = 1L;

      private final String label;
      private final String value;
      private final boolean highlighted;

      public Metric(String label, String value, boolean highlighted) {
        this.label = label;
        this.value = value;
        this.highlighted = highlighted;
      }

      public String getLabel() {
        return label;
      }

      public String getValue() {
        return value;
      }

      public boolean isHighlighted() {
        return highlighted;
      }
    }

    /** 본문의 한 조각. 문장이거나 줄여서 생략한 부분("…")이다. */
    public static final class Part implements Serializable {
      private static final long serialVersionUID = 1L;

      private final String text;
      private final boolean highlighted;

      public Part(String text, boolean highlighted) {
        this.text = text;
        this.highlighted = highlighted;
      }

      public String getText() {
        return text;
      }

      public boolean isHighlighted() {
        return highlighted;
      }
    }

    private final int rating;
    private final List<Metric> metrics;
    private final List<Part> parts;

    private ReviewEvidence(int rating, List<Metric> metrics, List<Part> parts) {
      this.rating = rating;
      this.metrics = List.copyOf(metrics);
      this.parts = List.copyOf(parts);
    }

    /**
     * @param sentenceIndexes
     *          근거로 고른 문장의 0부터 시작하는 위치
     * @param metricLabels
     *          근거로 고른 평가 항목 이름 고른 것이 하나도 없으면 강조 없이 리뷰 전체를 보여준다. 문장은 못 골랐지만 항목만 골랐다면 본문은 "…"로 줄인다.
     */
    public static ReviewEvidence of(RecommendationContext.ReviewRef ref, Set<Integer> sentenceIndexes,
        Set<String> metricLabels) {
      List<Metric> metrics = new ArrayList<>();
      ref.getMetrics().forEach((label, value) -> metrics.add(new Metric(label, value, metricLabels.contains(label))));
      List<Part> parts = new ArrayList<>();
      List<String> sentences = ref.getSentences();
      if (sentenceIndexes.isEmpty() && metricLabels.isEmpty()) {
        sentences.forEach(s -> parts.add(new Part(s, false)));
      } else if (sentenceIndexes.isEmpty()) {
        if (!sentences.isEmpty()) {
          parts.add(new Part(ELLIPSIS, false));
        }
      } else {
        boolean skipped = false;
        for (int i = 0; i < sentences.size(); i++) {
          if (sentenceIndexes.contains(i)) {
            parts.add(new Part(sentences.get(i), true));
            skipped = false;
          } else if (!skipped) {
            parts.add(new Part(ELLIPSIS, false));
            skipped = true;
          }
        }
      }
      return new ReviewEvidence(ref.getRating(), metrics, parts);
    }

    public int getRating() {
      return rating;
    }

    public List<Metric> getMetrics() {
      return metrics;
    }

    public List<Part> getParts() {
      return parts;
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

  public List<Match> getOfficialMatches() {
    return matches.stream().filter(m -> BASIS_OFFICIAL.equals(m.getBasis())).collect(Collectors.toList());
  }

  public List<Match> getDescriptionMatches() {
    return matches.stream().filter(m -> BASIS_DESCRIPTION.equals(m.getBasis())).collect(Collectors.toList());
  }

  public List<Match> getReviewMatches() {
    return matches.stream().filter(m -> BASIS_REVIEW.equals(m.getBasis())).collect(Collectors.toList());
  }
}
