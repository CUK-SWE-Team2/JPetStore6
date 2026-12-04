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
import static org.mockito.ArgumentMatchers.anyInt;
import static org.mockito.ArgumentMatchers.eq;
import static org.mockito.Mockito.doThrow;
import static org.mockito.Mockito.mock;
import static org.mockito.Mockito.never;
import static org.mockito.Mockito.verify;

import java.util.List;
import java.util.Map;

import org.junit.jupiter.api.Test;
import org.mybatis.jpetstore.domain.Account;
import org.mybatis.jpetstore.service.ReviewService;
import org.springframework.dao.DuplicateKeyException;
import org.springframework.mock.web.MockHttpSession;
import org.springframework.web.servlet.mvc.support.RedirectAttributes;
import org.springframework.web.servlet.mvc.support.RedirectAttributesModelMap;

class ReviewControllerTest {
  private final ReviewService reviewService = mock(ReviewService.class);
  private final ReviewController controller = new ReviewController(reviewService);

  private static MockHttpSession signedIn() {
    MockHttpSession session = new MockHttpSession();
    Account account = new Account();
    account.setUsername("j2ee");
    session.setAttribute("accountBean", new AccountController.AccountSession(account, List.of(), true));
    session.setAttribute("reviewCsrfToken", "t");
    return session;
  }

  @Test
  void missingRatingShowsMessageInsteadOfBadRequest() {
    RedirectAttributes redirect = new RedirectAttributesModelMap();

    String view = controller.save("EST-1", null, null, null, "t", Map.of(), signedIn(), redirect);

    assertThat(view).startsWith("redirect:/catalog/viewProduct");
    assertThat(redirect.getFlashAttributes()).containsKey("message");
    verify(reviewService, never()).saveReview(any(), any(), any(), anyInt(), any(), any());
  }

  @Test
  void doubleSubmitHittingTheUniqueKeyShowsMessage() {
    doThrow(new DuplicateKeyException("dup")).when(reviewService).saveReview(eq("EST-1"), any(), eq("j2ee"), eq(5),
        any(), any());
    RedirectAttributes redirect = new RedirectAttributesModelMap();

    String view = controller.save("EST-1", null, 5, "좋아요", "t", Map.of(), signedIn(), redirect);

    assertThat(view).startsWith("redirect:/catalog/viewProduct");
    assertThat((String) redirect.getFlashAttributes().get("message")).contains("이미 작성한 리뷰");
  }
}
