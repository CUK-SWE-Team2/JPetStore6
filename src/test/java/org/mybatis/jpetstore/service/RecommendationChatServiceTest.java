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
import static org.assertj.core.api.Assertions.assertThatThrownBy;
import static org.mockito.ArgumentMatchers.any;
import static org.mockito.ArgumentMatchers.anyString;
import static org.mockito.Mockito.mock;
import static org.mockito.Mockito.times;
import static org.mockito.Mockito.verify;
import static org.mockito.Mockito.verifyNoInteractions;
import static org.mockito.Mockito.when;

import com.fasterxml.jackson.databind.JsonNode;
import com.fasterxml.jackson.databind.ObjectMapper;

import java.util.List;
import java.util.Map;
import java.util.concurrent.atomic.AtomicInteger;

import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.Test;
import org.mybatis.jpetstore.domain.ChatMessage;
import org.mybatis.jpetstore.domain.Product;
import org.mybatis.jpetstore.domain.RecommendationChat;
import org.mybatis.jpetstore.domain.RecommendationContext;
import org.mybatis.jpetstore.domain.RecommendationContext.ReviewRef;
import org.mybatis.jpetstore.domain.RecommendationIntake;
import org.mybatis.jpetstore.domain.RecommendationResult;
import org.mybatis.jpetstore.service.ClaudeClient.ClaudeException;

class RecommendationChatServiceTest {
  private static final ObjectMapper MAPPER = new ObjectMapper();

  private final RecommendationContextService contextService = mock(RecommendationContextService.class);
  private final ClaudeClient claude = mock(ClaudeClient.class);
  private final RecommendationChatService service = new RecommendationChatService(contextService, claude);
  private final RecommendationIntake intake = new RecommendationIntake("j2ee", List.of(), "DOGS");

  private static JsonNode json(String text) {
    try {
      return MAPPER.readTree(text);
    } catch (Exception e) {
      throw new IllegalArgumentException(e);
    }
  }

  private static Product product(String id) {
    Product product = new Product();
    product.setProductId(id);
    product.setName(id + " name");
    return product;
  }

  @BeforeEach
  void context() {
    RecommendationContext context = new RecommendationContext(List.of(product("K9BD"), product("K9PO")), "CONTEXT TEXT",
        Map.of("R1", new ReviewRef(10L, "K9BD", 5, List.of("좋아요.", "산책이 길어요.", "털이 빠져요."),
            Map.of("산책 부담", "적음", "털 관리 부담", "쉬움")), "R2", new ReviewRef(11L, "K9PO", 1, List.of("별로"), Map.of())));
    when(contextService.build(intake)).thenReturn(context);
  }

  private static String ask(String question) {
    return "{\"action\":\"ask\",\"question\":\"" + question + "\"}";
  }

  private static final String RECOMMEND = "{\"action\":\"recommend\",\"productId\":\"K9BD\",\"summary\":\"활동적이라 맞아요\","
      + "\"matches\":[" + "{\"answer\":\"매일 산책\",\"trait\":\"활동량 많음\",\"basis\":\"description\"},"
      + "{\"answer\":\"경험 있음\",\"trait\":\"관리 쉬움\",\"basis\":\"review\",\"reviews\":[\"R1\",\"R2\",\"R9\"]},"
      + "{\"answer\":\"x\",\"trait\":\"y\",\"basis\":\"official\"},"
      + "{\"answer\":\"z\",\"trait\":\"w\",\"basis\":\"review\"," + "\"reviews\":[\"R2\"]}]}";

  @Test
  void startAsksFirstQuestionWithOnlyAskAllowed() {
    when(claude.callTool(anyString(), any(), any())).thenReturn(json(ask("산책 시간은?")));

    RecommendationChat chat = service.start(intake);

    org.mockito.ArgumentCaptor<com.fasterxml.jackson.databind.node.ObjectNode> sent = org.mockito.ArgumentCaptor
        .forClass(com.fasterxml.jackson.databind.node.ObjectNode.class);
    verify(claude).callTool(anyString(), any(), sent.capture());
    assertThat(sent.getValue().at("/input_schema/properties/action/enum").toString()).isEqualTo("[\"ask\"]");
    assertThat(chat.getQuestionCount()).isEqualTo(1);
    assertThat(chat.getMessages().get(0).getContent()).startsWith("CONTEXT TEXT");
    assertThat(chat.getTranscript()).extracting(ChatMessage::getRole, ChatMessage::getContent)
        .containsExactly(org.assertj.core.groups.Tuple.tuple("assistant", "산책 시간은?"));
    assertThat(RecommendationChatService.tool(0).at("/input_schema/properties/action/enum").toString())
        .isEqualTo("[\"ask\"]");
    assertThat(RecommendationChatService.tool(3).at("/input_schema/properties/action/enum").toString())
        .isEqualTo("[\"ask\",\"recommend\"]");
    assertThat(RecommendationChatService.tool(7).at("/input_schema/properties/action/enum").toString())
        .isEqualTo("[\"recommend\"]");
  }

  @Test
  void startRejectsCategoryWithoutCandidatesBeforeCallingClaude() {
    RecommendationIntake empty = new RecommendationIntake("j2ee", List.of(), "FISH");
    when(contextService.build(empty)).thenReturn(new RecommendationContext(List.of(), "CONTEXT TEXT", Map.of()));

    assertThatThrownBy(() -> service.start(empty)).isInstanceOf(ClaudeException.class);
    verifyNoInteractions(claude);
  }

  @Test
  void fullConversationEndsWithValidatedResult() {
    AtomicInteger calls = new AtomicInteger();
    when(claude.callTool(anyString(), any(), any())).thenAnswer(invocation -> {
      int n = calls.incrementAndGet();
      return json(n <= 3 ? ask("질문" + n) : RECOMMEND);
    });

    RecommendationChat chat = service.start(intake);
    service.answer(chat, "답1");
    service.answer(chat, "답2");
    assertThat(chat.getResult()).isNull();
    service.answer(chat, "답3");

    RecommendationResult result = chat.getResult();
    assertThat(result).isNotNull();
    assertThat(result.getProduct().getProductId()).isEqualTo("K9BD");
    assertThat(result.getSummary()).isEqualTo("활동적이라 맞아요");
    // official 근거, 없는 별칭 R9, 다른 상품의 R2, 유효한 리뷰가 없는 연결은 모두 버린다
    assertThat(result.getDescriptionMatches()).hasSize(1);
    assertThat(result.getReviewMatches()).hasSize(1);
    // 번호만 준 리뷰는 강조 없이 전체를 보여준다
    assertThat(result.getReviewMatches().get(0).getReviews()).hasSize(1);
    assertThat(result.getReviewMatches().get(0).getReviews().get(0).getParts())
        .extracting(RecommendationResult.ReviewEvidence.Part::getText,
            RecommendationResult.ReviewEvidence.Part::isHighlighted)
        .containsExactly(org.assertj.core.groups.Tuple.tuple("좋아요.", false),
            org.assertj.core.groups.Tuple.tuple("산책이 길어요.", false),
            org.assertj.core.groups.Tuple.tuple("털이 빠져요.", false));
    assertThatThrownBy(() -> service.answer(chat, "더")).isInstanceOf(IllegalStateException.class);
  }

  @Test
  void recommendBeforeMinimumQuestionsIsRetriedThenFails() {
    when(claude.callTool(anyString(), any(), any())).thenReturn(json(ask("q1"))).thenReturn(json(RECOMMEND),
        json(RECOMMEND));
    RecommendationChat chat = service.start(intake);

    assertThatThrownBy(() -> service.answer(chat, "답")).isInstanceOf(ClaudeException.class);

    verify(claude, times(3)).callTool(anyString(), any(), any());
    assertThat(chat.getTranscript()).hasSize(1);
    assertThat(chat.getResult()).isNull();
  }

  @Test
  void unknownProductIsRetriedAndSecondValidAnswerWins() {
    AtomicInteger calls = new AtomicInteger();
    when(claude.callTool(anyString(), any(), any())).thenAnswer(invocation -> {
      int n = calls.incrementAndGet();
      if (n <= 3) {
        return json(ask("q" + n));
      }
      return json(n == 4 ? RECOMMEND.replace("K9BD", "NOPE") : RECOMMEND);
    });
    RecommendationChat chat = service.start(intake);
    service.answer(chat, "a");
    service.answer(chat, "b");
    service.answer(chat, "c");

    assertThat(chat.getResult().getProduct().getProductId()).isEqualTo("K9BD");
    assertThat(calls.get()).isEqualTo(5);
  }

  @Test
  void linkOrOversizedOrMultilineTextIsRejectedOrDropped() {
    AtomicInteger calls = new AtomicInteger();
    when(claude.callTool(anyString(), any(), any())).thenAnswer(invocation -> {
      int n = calls.incrementAndGet();
      if (n <= 3) {
        return json(ask("q" + n));
      }
      // 첫 시도: summary에 링크가 있어서 답변 전체를 재시도한다
      return json(n == 4 ? RECOMMEND.replace("활동적이라 맞아요", "자세히는 http://evil.example 참고")
          // 두 번째 시도: 여러 줄 trait과 너무 긴 trait은 버리지만 추천 자체는 받아들인다
          : RECOMMEND.replace("\"trait\":\"활동량 많음\"", "\"trait\":\"line1\\nline2\"").replace("\"trait\":\"관리 쉬움\"",
              "\"trait\":\"" + "가".repeat(201) + "\""));
    });
    RecommendationChat chat = service.start(intake);
    service.answer(chat, "a");
    service.answer(chat, "b");
    service.answer(chat, "c");
    assertThat(chat.getResult().getSummary()).isEqualTo("활동적이라 맞아요");
    assertThat(chat.getResult().getMatches()).isEmpty();
  }

  @Test
  void recommendWithoutMatchesIsAcceptedButWithoutSummaryIsRejected() {
    AtomicInteger calls = new AtomicInteger();
    when(claude.callTool(anyString(), any(), any())).thenAnswer(invocation -> {
      int n = calls.incrementAndGet();
      if (n <= 3) {
        return json(ask("q" + n));
      }
      return json(n == 4 ? "{\"action\":\"recommend\",\"productId\":\"K9BD\"}"
          : "{\"action\":\"recommend\",\"productId\":\"K9BD\",\"summary\":\"근거는 적지만 조건에 가까워요\"}");
    });
    RecommendationChat chat = service.start(intake);
    service.answer(chat, "a");
    service.answer(chat, "b");
    service.answer(chat, "c");

    assertThat(calls.get()).isEqualTo(5);
    assertThat(chat.getResult().getProduct().getProductId()).isEqualTo("K9BD");
    assertThat(chat.getResult().getMatches()).isEmpty();
  }

  @Test
  void linkedOrOversizedQuestionIsRetriedAndSecondValidQuestionWins() {
    when(claude.callTool(anyString(), any(), any())).thenReturn(json(ask("자세한 건 www.example.com 보세요")),
        json(ask("정상 질문")));

    assertThat(service.start(intake).getQuestionCount()).isEqualTo(1);

    when(claude.callTool(anyString(), any(), any()))
        .thenReturn(json(ask("q".repeat(RecommendationChatService.MAX_QUESTION_CHARS + 1))));

    assertThatThrownBy(() -> service.start(intake)).isInstanceOf(ClaudeException.class);
  }

  @Test
  void askAfterMaximumQuestionsIsRejected() {
    AtomicInteger calls = new AtomicInteger();
    when(claude.callTool(anyString(), any(), any())).thenAnswer(invocation -> {
      int n = calls.incrementAndGet();
      return json(n <= RecommendationChatService.MAX_QUESTIONS ? ask("q" + n) : ask("too many"));
    });
    RecommendationChat chat = service.start(intake);
    for (int i = 1; i < RecommendationChatService.MAX_QUESTIONS; i++) {
      service.answer(chat, "a" + i);
    }
    assertThat(chat.getQuestionCount()).isEqualTo(RecommendationChatService.MAX_QUESTIONS);

    assertThatThrownBy(() -> service.answer(chat, "last")).isInstanceOf(ClaudeException.class);

    assertThat(chat.getQuestionCount()).isEqualTo(RecommendationChatService.MAX_QUESTIONS);
    assertThat(chat.getTranscript()).hasSize(RecommendationChatService.MAX_QUESTIONS * 2 - 1);
  }

  @Test
  void apiFailureKeepsTheAnswerOutOfHistoryAndIsNotRetried() {
    when(claude.callTool(anyString(), any(), any())).thenReturn(json(ask("q1"))).thenThrow(new ClaudeException("down"));
    RecommendationChat chat = service.start(intake);

    assertThatThrownBy(() -> service.answer(chat, "답")).isInstanceOf(ClaudeException.class).hasMessage("down");

    verify(claude, times(2)).callTool(anyString(), any(), any());
    assertThat(chat.getTranscript()).hasSize(1);
  }

  @Test
  void internalReviewAliasesAreReplacedInVisibleText() {
    AtomicInteger calls = new AtomicInteger();
    when(claude.callTool(anyString(), any(), any())).thenAnswer(invocation -> json(
        calls.incrementAndGet() <= 3 ? ask("q") : RECOMMEND.replace("활동적이라 맞아요", "짖음이 있다는 리뷰(R4)가 있어요. R12도 있어요")));

    RecommendationChat chat = service.start(intake);
    service.answer(chat, "a");
    service.answer(chat, "b");
    service.answer(chat, "c");

    assertThat(chat.getResult().getSummary()).isEqualTo("짖음이 있다는 리뷰(한 회원)가 있어요. 한 회원도 있어요");
  }

  @Test
  void officialBasisKeptOnlyWhenProductHasOfficialFacts() {
    RecommendationContext withFacts = new RecommendationContext(List.of(product("K9BD")), "CONTEXT TEXT", Map.of(),
        java.util.Set.of("K9BD"));
    when(contextService.build(intake)).thenReturn(withFacts);
    AtomicInteger calls = new AtomicInteger();
    when(claude.callTool(anyString(), any(), any()))
        .thenAnswer(invocation -> json(calls.incrementAndGet() <= 3 ? ask("q") : RECOMMEND));

    RecommendationChat chat = service.start(intake);
    service.answer(chat, "a");
    service.answer(chat, "b");
    service.answer(chat, "c");

    assertThat(chat.getResult().getOfficialMatches()).hasSize(1);
  }

  private RecommendationResult recommendWithReviews(String reviewsJson) {
    AtomicInteger calls = new AtomicInteger();
    String recommend = "{\"action\":\"recommend\",\"productId\":\"K9BD\",\"summary\":\"요약\",\"matches\":["
        + "{\"answer\":\"a\",\"trait\":\"t\",\"basis\":\"review\",\"reviews\":" + reviewsJson + "}]}";
    when(claude.callTool(anyString(), any(), any()))
        .thenAnswer(invocation -> json(calls.incrementAndGet() <= 3 ? ask("q") : recommend));
    RecommendationChat chat = service.start(intake);
    service.answer(chat, "a");
    service.answer(chat, "b");
    service.answer(chat, "c");
    return chat.getResult();
  }

  @Test
  void citedSentencesAndMetricsAreHighlightedAndTheRestIsElided() {
    RecommendationResult result = recommendWithReviews(
        "[{\"id\":\"R1\",\"sentences\":[\"R1-2\"],\"metrics\":[\"산책 부담\"]}]");

    RecommendationResult.ReviewEvidence evidence = result.getReviewMatches().get(0).getReviews().get(0);
    assertThat(evidence.getRating()).isEqualTo(5);
    assertThat(evidence.getParts())
        .extracting(RecommendationResult.ReviewEvidence.Part::getText,
            RecommendationResult.ReviewEvidence.Part::isHighlighted)
        .containsExactly(org.assertj.core.groups.Tuple.tuple("…", false),
            org.assertj.core.groups.Tuple.tuple("산책이 길어요.", true), org.assertj.core.groups.Tuple.tuple("…", false));
    assertThat(evidence.getMetrics()).filteredOn(RecommendationResult.ReviewEvidence.Metric::isHighlighted)
        .extracting(RecommendationResult.ReviewEvidence.Metric::getLabel).containsExactly("산책 부담");
  }

  @Test
  void invalidSentenceNumbersAndMetricNamesAreIgnoredAndFallBackToFullReview() {
    // R2-1은 다른 리뷰의 문장, R1-9는 없는 문장, "없는 항목"은 이 리뷰에 없다
    RecommendationResult result = recommendWithReviews(
        "[{\"id\":\"R1\",\"sentences\":[\"R2-1\",\"R1-9\",\"R1-0\",\"x\"],\"metrics\":[\"없는 항목\"]}]");

    RecommendationResult.ReviewEvidence evidence = result.getReviewMatches().get(0).getReviews().get(0);
    assertThat(evidence.getParts()).hasSize(3).noneMatch(RecommendationResult.ReviewEvidence.Part::isHighlighted);
    assertThat(evidence.getMetrics()).noneMatch(RecommendationResult.ReviewEvidence.Metric::isHighlighted);
  }

  @Test
  void onlyMetricsCitedKeepsBodyElidedAndSentenceAliasesAreReplacedInText() {
    RecommendationResult result = recommendWithReviews("[{\"id\":\"R1\",\"metrics\":[\"털 관리 부담\"]}]");

    assertThat(result.getReviewMatches().get(0).getReviews().get(0).getParts())
        .extracting(RecommendationResult.ReviewEvidence.Part::getText).containsExactly("…");
  }

  @Test
  void sentenceAliasesLikeR4Dash2AreReplacedInVisibleText() {
    AtomicInteger calls = new AtomicInteger();
    when(claude.callTool(anyString(), any(), any())).thenAnswer(
        invocation -> json(calls.incrementAndGet() <= 3 ? ask("q") : RECOMMEND.replace("활동적이라 맞아요", "R4-2 문장이 근거예요")));
    RecommendationChat chat = service.start(intake);
    service.answer(chat, "a");
    service.answer(chat, "b");
    service.answer(chat, "c");

    assertThat(chat.getResult().getSummary()).isEqualTo("한 회원 문장이 근거예요");
  }
}
