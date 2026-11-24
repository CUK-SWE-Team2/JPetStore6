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

import java.util.ArrayList;
import java.util.Arrays;
import java.util.Collections;
import java.util.LinkedHashMap;
import java.util.List;
import java.util.Map;

/** Allowed selectable review questions and choices. */
public final class ReviewCriteria {

  public static final class Metric {
    private final String code;
    private final String label;
    private final Map<String, String> options;

    private Metric(String code, String label, String... pairs) {
      this.code = code;
      this.label = label;
      Map<String, String> map = new LinkedHashMap<>();
      for (int i = 0; i < pairs.length; i += 2) {
        map.put(pairs[i], pairs[i + 1]);
      }
      this.options = Collections.unmodifiableMap(map);
    }

    public String getCode() {
      return code;
    }

    public String getLabel() {
      return label;
    }

    public Map<String, String> getOptions() {
      return options;
    }
  }

  private static final Metric EXPERIENCE = new Metric("EXPERIENCE_PERIOD", "실제 양육 기간", "NO_EXPERIENCE", "직접 양육 경험 없음",
      "UNDER_6_MONTHS", "6개월 미만", "SIX_MONTHS_TO_2_YEARS", "6개월~2년", "OVER_2_YEARS", "2년 이상");

  private static final Metric ACTIVITY = new Metric("ACTIVITY_LEVEL", "체감 활동량", "LOW", "낮음", "MEDIUM", "보통", "HIGH",
      "높음");

  private static final Metric CARE = new Metric("CARE_DIFFICULTY", "전반적인 관리 난이도", "EASY", "쉬움", "MEDIUM", "보통", "HARD",
      "어려움");

  private static final Metric TIME = new Metric("DAILY_CARE_TIME", "하루 평균 돌봄 시간", "UNDER_30_MIN", "30분 미만",
      "MIN_30_TO_60", "30분~1시간", "HOUR_1_TO_2", "1~2시간", "OVER_2_HOURS", "2시간 이상");

  private static final Metric WALK = new Metric("WALK_BURDEN", "산책 부담", "LOW", "적음", "MEDIUM", "보통", "HIGH", "많음");

  private static final Metric GROOMING = new Metric("GROOMING_BURDEN", "털 관리 부담", "EASY", "쉬움", "MEDIUM", "보통", "HARD",
      "어려움");

  private static final Metric INTERACTION = new Metric("INTERACTION_NEED", "놀이·교감 요구", "LOW", "낮음", "MEDIUM", "보통",
      "HIGH", "높음");

  private static final Metric WATER = new Metric("WATER_CARE_DIFFICULTY", "수질 관리 난이도", "EASY", "쉬움", "MEDIUM", "보통",
      "HARD", "어려움");

  private static final Metric EQUIPMENT = new Metric("EQUIPMENT_BURDEN", "수조·장비 관리 부담", "LOW", "적음", "MEDIUM", "보통",
      "HIGH", "많음");

  private static final Metric NOISE = new Metric("NOISE_LEVEL", "소음 정도", "LOW", "낮음", "MEDIUM", "보통", "HIGH", "높음");

  private static final Metric ENVIRONMENT = new Metric("ENVIRONMENT_CARE_DIFFICULTY", "온·습도 관리 난이도", "EASY", "쉬움",
      "MEDIUM", "보통", "HARD", "어려움");

  private static final Metric FEEDING = new Metric("FEEDING_BURDEN", "먹이 관리 부담", "LOW", "적음", "MEDIUM", "보통", "HIGH",
      "많음");

  private static final List<Metric> COMMON = Collections
      .unmodifiableList(Arrays.asList(EXPERIENCE, ACTIVITY, CARE, TIME));

  private static final Map<String, List<Metric>> CATEGORY = new LinkedHashMap<>();
  private static final Map<String, Metric> BY_CODE = new LinkedHashMap<>();

  static {
    CATEGORY.put("DOGS", Arrays.asList(WALK, GROOMING));
    CATEGORY.put("CATS", Arrays.asList(INTERACTION, GROOMING));
    CATEGORY.put("FISH", Arrays.asList(WATER, EQUIPMENT));
    CATEGORY.put("BIRDS", Arrays.asList(NOISE, INTERACTION));
    CATEGORY.put("REPTILES", Arrays.asList(ENVIRONMENT, FEEDING));

    for (Metric metric : COMMON)
      BY_CODE.put(metric.getCode(), metric);
    for (List<Metric> metrics : CATEGORY.values()) {
      for (Metric metric : metrics)
        BY_CODE.put(metric.getCode(), metric);
    }
  }

  private ReviewCriteria() {
  }

  public static List<Metric> getCommonMetrics() {
    return COMMON;
  }

  public static List<Metric> getCategoryMetrics(String categoryId) {
    List<Metric> metrics = CATEGORY.get(categoryId);
    return metrics == null ? Collections.emptyList() : Collections.unmodifiableList(metrics);
  }

  public static List<Metric> getAllMetrics(String categoryId) {
    List<Metric> metrics = new ArrayList<>(COMMON);
    metrics.addAll(getCategoryMetrics(categoryId));
    return metrics;
  }

  public static String getMetricLabel(String code) {
    Metric metric = BY_CODE.get(code);
    return metric == null ? code : metric.getLabel();
  }

  public static String getValueLabel(String metricCode, String valueCode) {
    Metric metric = BY_CODE.get(metricCode);
    if (metric == null)
      return valueCode;
    return metric.getOptions().getOrDefault(valueCode, valueCode);
  }
}