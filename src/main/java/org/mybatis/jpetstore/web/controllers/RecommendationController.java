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

import java.util.List;
import java.util.UUID;
import java.util.stream.Collectors;

import javax.servlet.http.HttpSession;

import org.mybatis.jpetstore.domain.Category;
import org.mybatis.jpetstore.domain.RecommendationIntake;
import org.mybatis.jpetstore.service.CatalogService;
import org.springframework.http.HttpStatus;
import org.springframework.stereotype.Controller;
import org.springframework.ui.Model;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RequestParam;
import org.springframework.web.server.ResponseStatusException;

@Controller
@RequestMapping("/recommendation")
public class RecommendationController {
  /** Chatbot code can read this session attribute after verifying its username matches the signed-in account. */
  public static final String INTAKE_SESSION_ATTRIBUTE = "recommendationIntake";
  private static final String TOKEN_ATTRIBUTE = "recommendationCsrfToken";
  private static final String FORM_VIEW = "recommendation/Intake";
  private static final List<String> CATEGORY_IDS = List.of("FISH", "DOGS", "REPTILES", "CATS", "BIRDS");

  private final CatalogService catalogService;

  public RecommendationController(CatalogService catalogService) {
    this.catalogService = catalogService;
  }

  @GetMapping({ "", "/" })
  public String form(HttpSession session, Model model) {
    if (!signedIn(session)) {
      return "redirect:/account";
    }
    RecommendationIntake intake = currentIntake(session);
    if (intake != null) {
      model.addAttribute("currentPets", String.join("\n", intake.getCurrentPets()));
      model.addAttribute("noPets", intake.getCurrentPets().isEmpty());
      model.addAttribute("categoryId", intake.getCategoryId());
    }
    if (session.getAttribute(TOKEN_ATTRIBUTE) == null) {
      session.setAttribute(TOKEN_ATTRIBUTE, UUID.randomUUID().toString());
    }
    model.addAttribute("categories", categories());
    return FORM_VIEW;
  }

  @PostMapping
  public String submit(@RequestParam(defaultValue = "") String currentPets,
      @RequestParam(defaultValue = "false") boolean noPets, @RequestParam(defaultValue = "") String categoryId,
      @RequestParam(defaultValue = "") String csrfToken, HttpSession session, Model model) {
    if (!signedIn(session)) {
      return "redirect:/account";
    }
    if (!csrfToken.equals(session.getAttribute(TOKEN_ATTRIBUTE))) {
      throw new ResponseStatusException(HttpStatus.FORBIDDEN, "Invalid recommendation form token");
    }
    List<Category> categories = categories();
    List<String> pets = currentPets.lines().map(String::strip).filter(pet -> !pet.isEmpty())
        .collect(Collectors.toList());
    String error = null;
    if (noPets != pets.isEmpty()) {
      error = "현재 기르는 동물을 입력하거나 ‘없음’을 선택해 주세요. 두 가지를 동시에 제출할 수 없습니다.";
    } else if (currentPets.length() > 2000 || pets.size() > 30 || pets.stream().anyMatch(pet -> pet.length() > 100)) {
      error = "동물 정보는 한 줄에 100자, 최대 30줄, 전체 2,000자 이내로 입력해 주세요.";
    } else if (categories.stream().noneMatch(category -> category.getCategoryId().equals(categoryId))) {
      error = "추천받고 싶은 카테고리를 하나 선택해 주세요.";
    }
    if (error != null) {
      model.addAttribute("error", error);
      model.addAttribute("currentPets", currentPets);
      model.addAttribute("noPets", noPets);
      model.addAttribute("categoryId", categoryId);
      model.addAttribute("categories", categories);
      return FORM_VIEW;
    }
    AccountController.AccountSession account = (AccountController.AccountSession) session.getAttribute("accountBean");
    session.setAttribute(INTAKE_SESSION_ATTRIBUTE,
        new RecommendationIntake(account.getAccount().getUsername(), pets, categoryId));
    return "redirect:/recommendation/complete";
  }

  @GetMapping("/complete")
  public String complete(HttpSession session, Model model) {
    if (!signedIn(session)) {
      return "redirect:/account";
    }
    RecommendationIntake intake = currentIntake(session);
    if (intake == null) {
      return "redirect:/recommendation";
    }
    model.addAttribute("intake", intake);
    model.addAttribute("category", catalogService.getCategory(intake.getCategoryId()));
    return "recommendation/Complete";
  }

  private List<Category> categories() {
    return catalogService.getCategoryList().stream().filter(category -> CATEGORY_IDS.contains(category.getCategoryId()))
        .collect(Collectors.toList());
  }

  private boolean signedIn(HttpSession session) {
    Object account = session.getAttribute("accountBean");
    return account instanceof AccountController.AccountSession
        && ((AccountController.AccountSession) account).isAuthenticated();
  }

  private RecommendationIntake currentIntake(HttpSession session) {
    Object value = session.getAttribute(INTAKE_SESSION_ATTRIBUTE);
    AccountController.AccountSession account = (AccountController.AccountSession) session.getAttribute("accountBean");
    if (value instanceof RecommendationIntake
        && ((RecommendationIntake) value).getUsername().equals(account.getAccount().getUsername())) {
      return (RecommendationIntake) value;
    }
    return null;
  }
}
