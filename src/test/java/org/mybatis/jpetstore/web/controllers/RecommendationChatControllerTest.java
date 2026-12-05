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
package org.mybatis.jpetstore.web.controllers;

import static org.assertj.core.api.Assertions.assertThat;
import static org.mockito.ArgumentMatchers.any;
import static org.mockito.ArgumentMatchers.anyString;
import static org.mockito.Mockito.doThrow;
import static org.mockito.Mockito.mock;
import static org.mockito.Mockito.never;
import static org.mockito.Mockito.verify;
import static org.mockito.Mockito.when;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.get;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.post;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.model;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.redirectedUrl;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.status;

import java.util.List;
import java.util.Map;

import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.Test;
import org.mybatis.jpetstore.domain.Account;
import org.mybatis.jpetstore.domain.Category;
import org.mybatis.jpetstore.domain.RecommendationChat;
import org.mybatis.jpetstore.domain.RecommendationContext;
import org.mybatis.jpetstore.domain.RecommendationIntake;
import org.mybatis.jpetstore.mapper.RecommendationHistoryMapper;
import org.mybatis.jpetstore.service.CatalogService;
import org.mybatis.jpetstore.service.ClaudeClient.ClaudeException;
import org.mybatis.jpetstore.service.RecommendationChatService;
import org.springframework.mock.web.MockHttpSession;
import org.springframework.test.web.servlet.MockMvc;
import org.springframework.test.web.servlet.ResultMatcher;
import org.springframework.test.web.servlet.setup.MockMvcBuilders;

class RecommendationChatControllerTest {
  private static final String TOKEN = "token-1";

  private RecommendationChatService chatService;
  private MockMvc mvc;
  private MockHttpSession session;
  private RecommendationIntake intake;
  private RecommendationChat chat;

  @BeforeEach
  void setUp() {
    chatService = mock(RecommendationChatService.class);
    CatalogService catalog = mock(CatalogService.class);
    Category dogs = new Category();
    dogs.setCategoryId("DOGS");
    dogs.setName("Dogs");
    when(catalog.getCategory("DOGS")).thenReturn(dogs);
    mvc = MockMvcBuilders.standaloneSetup(
        new RecommendationChatController(chatService, catalog, mock(RecommendationHistoryMapper.class))).build();
    session = new MockHttpSession();
    Account account = new Account();
    account.setUsername("j2ee");
    session.setAttribute("accountBean", new AccountController.AccountSession(account, List.of(), true));
    session.setAttribute("recommendationCsrfToken", TOKEN);
    intake = new RecommendationIntake("j2ee", List.of(), "DOGS");
    chat = new RecommendationChat(intake, new RecommendationContext(List.of(), "ctx", Map.of()));
  }

  private static ResultMatcher modelIs(String name, Object expected) {
    return result -> assertThat(result.getModelAndView().getModel().get(name)).isEqualTo(expected);
  }

  private void withIntake() {
    session.setAttribute("recommendationIntake", intake);
  }

  private void withChat() {
    withIntake();
    session.setAttribute("recommendationChat", chat);
  }

  @Test
  void requiresLoginAndPreAnswers() throws Exception {
    mvc.perform(get("/recommendation/chat")).andExpect(redirectedUrl("/account"));
    mvc.perform(post("/recommendation/chat/start")).andExpect(redirectedUrl("/account"));
    mvc.perform(post("/recommendation/chat/answer")).andExpect(redirectedUrl("/account"));
    mvc.perform(get("/recommendation/chat").session(session)).andExpect(redirectedUrl("/recommendation"));
    mvc.perform(post("/recommendation/chat/start").session(session).param("csrfToken", TOKEN))
        .andExpect(redirectedUrl("/recommendation"));
  }

  @Test
  void doesNotUseAnotherAccountsAnswersOrChat() throws Exception {
    session.setAttribute("recommendationIntake", new RecommendationIntake("another", List.of(), "DOGS"));
    session.setAttribute("recommendationChat", chat);

    mvc.perform(get("/recommendation/chat").session(session)).andExpect(redirectedUrl("/recommendation"));
  }

  @Test
  void rejectsForgedPosts() throws Exception {
    withChat();

    mvc.perform(post("/recommendation/chat/start").session(session)).andExpect(status().isForbidden());
    mvc.perform(post("/recommendation/chat/answer").session(session).param("answer", "hi"))
        .andExpect(status().isForbidden());

    verify(chatService, never()).start(any());
    verify(chatService, never()).answer(any(), anyString());
  }

  @Test
  void startStoresChatAndRedirects() throws Exception {
    withIntake();
    when(chatService.start(intake)).thenReturn(chat);

    mvc.perform(post("/recommendation/chat/start").session(session).param("csrfToken", TOKEN))
        .andExpect(redirectedUrl("/recommendation/chat"));

    assertThat(session.getAttribute("recommendationChat")).isSameAs(chat);
  }

  @Test
  void startFailureShowsMessageOnCompletePage() throws Exception {
    withIntake();
    when(chatService.start(intake)).thenThrow(new ClaudeException("AI 서버에 연결하지 못했습니다."));

    mvc.perform(post("/recommendation/chat/start").session(session).param("csrfToken", TOKEN))
        .andExpect(modelIs("error", "AI 서버에 연결하지 못했습니다."))
        .andExpect(result -> assertThat(result.getModelAndView().getViewName()).isEqualTo("recommendation/Complete"));
    assertThat(session.getAttribute("recommendationChat")).isNull();
  }

  @Test
  void chatPageNeedsAConversationForTheCurrentAnswers() throws Exception {
    withIntake();
    mvc.perform(get("/recommendation/chat").session(session)).andExpect(redirectedUrl("/recommendation/complete"));

    session.setAttribute("recommendationChat", chat);
    mvc.perform(get("/recommendation/chat").session(session)).andExpect(modelIs("chat", chat))
        .andExpect(result -> assertThat(result.getModelAndView().getViewName()).isEqualTo("recommendation/Chat"));

    // 사전 답변을 수정하면 이전 대화는 무효가 된다
    session.setAttribute("recommendationIntake", new RecommendationIntake("j2ee", List.of(), "DOGS"));
    mvc.perform(get("/recommendation/chat").session(session)).andExpect(redirectedUrl("/recommendation/complete"));
  }

  @Test
  void answerIsTrimmedAndPassedToService() throws Exception {
    withChat();

    mvc.perform(
        post("/recommendation/chat/answer").session(session).param("csrfToken", TOKEN).param("answer", "  매일 산책  "))
        .andExpect(redirectedUrl("/recommendation/chat"));

    verify(chatService).answer(chat, "매일 산책");
  }

  @Test
  void rejectsEmptyOrOversizedAnswers() throws Exception {
    withChat();
    for (String answer : new String[] { "   ", "가".repeat(501) }) {
      mvc.perform(
          post("/recommendation/chat/answer").session(session).param("csrfToken", TOKEN).param("answer", answer))
          .andExpect(redirectedUrl("/recommendation/chat"));
      mvc.perform(get("/recommendation/chat").session(session)).andExpect(model().attributeExists("error"))
          .andExpect(modelIs("answer", answer));
    }

    verify(chatService, never()).answer(any(), anyString());
  }

  @Test
  void serviceFailureKeepsTheTypedAnswer() throws Exception {
    withChat();
    doThrow(new ClaudeException("down")).when(chatService).answer(chat, "답");

    mvc.perform(post("/recommendation/chat/answer").session(session).param("csrfToken", TOKEN).param("answer", "답"))
        .andExpect(redirectedUrl("/recommendation/chat"));
    mvc.perform(get("/recommendation/chat").session(session)).andExpect(modelIs("error", "down"))
        .andExpect(modelIs("answer", "답"))
        .andExpect(result -> assertThat(result.getModelAndView().getViewName()).isEqualTo("recommendation/Chat"));
    // 오류는 한 번만 보여 주고, 새로고침하면 사라진다
    mvc.perform(get("/recommendation/chat").session(session))
        .andExpect(result -> assertThat(result.getModelAndView().getModel()).doesNotContainKey("error"));
  }

  @Test
  void failedStartDoesNotBlockTheNextAttempt() throws Exception {
    withIntake();
    when(chatService.start(intake)).thenThrow(new ClaudeException("down")).thenReturn(chat);

    mvc.perform(post("/recommendation/chat/start").session(session).param("csrfToken", TOKEN))
        .andExpect(modelIs("error", "down"));
    mvc.perform(post("/recommendation/chat/start").session(session).param("csrfToken", TOKEN))
        .andExpect(redirectedUrl("/recommendation/chat"));
  }
}
