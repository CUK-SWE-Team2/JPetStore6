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

import java.net.URLEncoder;
import java.nio.charset.StandardCharsets;
import java.util.Map;

import javax.servlet.http.HttpSession;

import org.mybatis.jpetstore.service.ReviewService;
import org.springframework.dao.DataIntegrityViolationException;
import org.springframework.stereotype.Controller;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RequestParam;
import org.springframework.web.servlet.mvc.support.RedirectAttributes;

@Controller
@RequestMapping("/review")
public class ReviewController {
  private final ReviewService reviewService;

  public ReviewController(ReviewService reviewService) {
    this.reviewService = reviewService;
  }

  @PostMapping("/save")
  public String save(@RequestParam("productId") String productId,
      @RequestParam(value = "reviewId", required = false) Long reviewId,
      @RequestParam(value = "rating", required = false) Integer rating,
      @RequestParam(value = "content", required = false) String content, @RequestParam("csrfToken") String csrfToken,
      @RequestParam Map<String, String> form, HttpSession session, RedirectAttributes redirect) {
    String username = currentUsername(session);
    if (username == null) {
      redirect.addFlashAttribute("message", "리뷰 작성은 로그인 후 이용할 수 있습니다.");
      return "redirect:/account";
    }
    if (!validCsrf(session, csrfToken)) {
      redirect.addFlashAttribute("message", "잘못된 요청입니다. 페이지를 새로고침해 주세요.");
      return productRedirect(productId);
    }
    if (rating == null) {
      redirect.addFlashAttribute("message", "별점은 1~5점 중 선택해 주세요.");
      return productRedirect(productId);
    }
    try {
      reviewService.saveReview(productId, reviewId, username, rating, content, form);
      redirect.addFlashAttribute("message", "리뷰가 저장되었습니다.");
    } catch (IllegalArgumentException | IllegalStateException | SecurityException e) {
      redirect.addFlashAttribute("message", e.getMessage());
    } catch (DataIntegrityViolationException e) {
      // Two simultaneous submits both passed the "no review yet" check; the unique key stopped the second.
      redirect.addFlashAttribute("message", "이미 작성한 리뷰가 있습니다. 기존 리뷰를 수정해 주세요.");
    }
    return productRedirect(productId);
  }

  @PostMapping("/delete")
  public String delete(@RequestParam("productId") String productId, @RequestParam("reviewId") Long reviewId,
      @RequestParam("csrfToken") String csrfToken, HttpSession session, RedirectAttributes redirect) {
    String username = currentUsername(session);
    if (username == null) {
      redirect.addFlashAttribute("message", "로그인이 필요합니다.");
      return "redirect:/account";
    }
    if (!validCsrf(session, csrfToken)) {
      redirect.addFlashAttribute("message", "잘못된 요청입니다. 페이지를 새로고침해 주세요.");
      return productRedirect(productId);
    }
    try {
      reviewService.deleteReview(reviewId, productId, username);
      redirect.addFlashAttribute("message", "리뷰가 삭제되었습니다.");
    } catch (IllegalArgumentException | IllegalStateException | SecurityException e) {
      redirect.addFlashAttribute("message", e.getMessage());
    }
    return productRedirect(productId);
  }

  private String currentUsername(HttpSession session) {
    Object value = session.getAttribute("accountBean");
    if (!(value instanceof AccountController.AccountSession))
      return null;
    AccountController.AccountSession account = (AccountController.AccountSession) value;
    return account.isAuthenticated() ? account.getAccount().getUsername() : null;
  }

  private boolean validCsrf(HttpSession session, String token) {
    Object expected = session.getAttribute("reviewCsrfToken");
    return expected instanceof String && expected.equals(token);
  }

  private String productRedirect(String productId) {
    return "redirect:/catalog/viewProduct?productId=" + URLEncoder.encode(productId, StandardCharsets.UTF_8);
  }
}