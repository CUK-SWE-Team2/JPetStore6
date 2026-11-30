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
import static org.mockito.Mockito.mock;
import static org.mockito.Mockito.when;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.get;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.post;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.model;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.redirectedUrl;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.status;

import java.util.List;

import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.Test;
import org.mybatis.jpetstore.domain.Account;
import org.mybatis.jpetstore.domain.Category;
import org.mybatis.jpetstore.domain.RecommendationIntake;
import org.mybatis.jpetstore.service.CatalogService;
import org.springframework.mock.web.MockHttpSession;
import org.springframework.test.web.servlet.MockMvc;
import org.springframework.test.web.servlet.setup.MockMvcBuilders;

class RecommendationControllerTest {
  private MockMvc mvc;
  private MockHttpSession session;
  private String token;

  @BeforeEach
  void setUp() throws Exception {
    CatalogService catalog = mock(CatalogService.class);
    Category dogs = new Category();
    dogs.setCategoryId("DOGS");
    dogs.setName("Dogs");
    when(catalog.getCategoryList()).thenReturn(List.of(dogs));
    when(catalog.getCategory("DOGS")).thenReturn(dogs);
    mvc = MockMvcBuilders.standaloneSetup(new RecommendationController(catalog)).build();
    session = new MockHttpSession();
    Account account = new Account();
    account.setUsername("j2ee");
    session.setAttribute("accountBean", new AccountController.AccountSession(account, List.of(), true));
    mvc.perform(get("/recommendation").session(session))
        .andExpect(result -> assertThat(result.getModelAndView().getViewName()).isEqualTo("recommendation/Intake"));
    token = (String) session.getAttribute("recommendationCsrfToken");
  }

  @Test
  void requiresLoginForEveryEndpoint() throws Exception {
    mvc.perform(get("/recommendation")).andExpect(redirectedUrl("/account"));
    mvc.perform(get("/recommendation/complete")).andExpect(redirectedUrl("/account"));
    mvc.perform(post("/recommendation")).andExpect(redirectedUrl("/account"));
  }

  @Test
  void savesPetsAndSupportsEditing() throws Exception {
    mvc.perform(post("/recommendation").session(session).param("csrfToken", token)
        .param("currentPets", " 푸들 1마리\r\n\n금붕어 2마리 ").param("categoryId", "DOGS"))
        .andExpect(redirectedUrl("/recommendation/complete"));
    RecommendationIntake intake = (RecommendationIntake) session.getAttribute("recommendationIntake");
    assertThat(intake.getCurrentPets()).containsExactly("푸들 1마리", "금붕어 2마리");
    assertThat(intake.getUsername()).isEqualTo("j2ee");
    assertThat(intake.getCategoryId()).isEqualTo("DOGS");
    mvc.perform(get("/recommendation/complete").session(session))
        .andExpect(result -> assertThat(result.getModelAndView().getViewName()).isEqualTo("recommendation/Complete"));
    mvc.perform(get("/recommendation").session(session)).andExpect(
        result -> assertThat(result.getModelAndView().getModel().get("currentPets")).isEqualTo("푸들 1마리\n금붕어 2마리"));
  }

  @Test
  void acceptsExplicitNoneAndReplacesPreviousAnswers() throws Exception {
    session.setAttribute("recommendationIntake", new RecommendationIntake("j2ee", List.of("cat"), "CATS"));
    mvc.perform(post("/recommendation").session(session).param("csrfToken", token).param("noPets", "true")
        .param("categoryId", "DOGS")).andExpect(redirectedUrl("/recommendation/complete"));
    RecommendationIntake intake = (RecommendationIntake) session.getAttribute("recommendationIntake");
    assertThat(intake.getCurrentPets()).isEmpty();
    assertThat(intake.getCategoryId()).isEqualTo("DOGS");
  }

  @Test
  void rejectsMissingConflictingOversizedOrInvalidAnswers() throws Exception {
    String[][] inputs = { { "", "false", "DOGS" }, { "cat", "true", "DOGS" }, { "cat", "false", "BAD" },
        { "cat", "false", "" }, { "x".repeat(101), "false", "DOGS" }, { "cat\n".repeat(31), "false", "DOGS" } };
    for (String[] input : inputs) {
      mvc.perform(post("/recommendation").session(session).param("csrfToken", token).param("currentPets", input[0])
          .param("noPets", input[1]).param("categoryId", input[2]))
          .andExpect(result -> assertThat(result.getModelAndView().getViewName()).isEqualTo("recommendation/Intake"))
          .andExpect(model().attributeExists("error"))
          .andExpect(result -> assertThat(result.getModelAndView().getModel().get("currentPets")).isEqualTo(input[0]));
      assertThat(session.getAttribute("recommendationIntake")).isNull();
    }
  }

  @Test
  void rejectsForgedSubmission() throws Exception {
    mvc.perform(post("/recommendation").session(session).param("noPets", "true").param("categoryId", "DOGS"))
        .andExpect(status().isForbidden());
    assertThat(session.getAttribute("recommendationIntake")).isNull();
  }

  @Test
  void doesNotExposeAnswersFromAnotherAccount() throws Exception {
    session.setAttribute("recommendationIntake", new RecommendationIntake("another", List.of("cat"), "DOGS"));
    mvc.perform(get("/recommendation").session(session)).andExpect(model().attributeDoesNotExist("currentPets"));
    mvc.perform(get("/recommendation/complete").session(session)).andExpect(redirectedUrl("/recommendation"));
  }
}
