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

import javax.servlet.http.HttpSession;

import org.mybatis.jpetstore.domain.RecommendationChat;
import org.mybatis.jpetstore.domain.RecommendationIntake;
import org.mybatis.jpetstore.domain.RecommendationSnapshot;
import org.mybatis.jpetstore.mapper.RecommendationHistoryMapper;
import org.mybatis.jpetstore.service.CatalogService;
import org.mybatis.jpetstore.service.ClaudeClient.ClaudeException;
import org.mybatis.jpetstore.service.RecommendationChatService;
import org.springframework.http.HttpStatus;
import org.springframework.stereotype.Controller;
import org.springframework.ui.Model;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RequestParam;
import org.springframework.web.server.ResponseStatusException;

/** 사전 질문 다음에 이어지는 AI 대화. 질문을 한 번에 하나씩 하고, 마지막에 추천 상품 하나를 보여준다. */
@Controller
@RequestMapping("/recommendation/chat")
public class RecommendationChatController {
  public static final String CHAT_SESSION_ATTRIBUTE = "recommendationChat";
  private static final String LAST_START_ATTRIBUTE = "recommendationLastStart";
  private static final String FLASH_ERROR_ATTRIBUTE = "recommendationChatError";
  private static final String FLASH_ANSWER_ATTRIBUTE = "recommendationChatAnswer";
  private static final long START_COOLDOWN_MILLIS = 5_000;
  private static final int MAX_ANSWER_CHARS = 500;
  private static final String CHAT_VIEW = "recommendation/Chat";
  private static final String COMPLETE_VIEW = "recommendation/Complete";

  private final RecommendationChatService chatService;
  private final CatalogService catalogService;
  private final RecommendationHistoryMapper historyMapper;

  public RecommendationChatController(RecommendationChatService chatService, CatalogService catalogService,
      RecommendationHistoryMapper historyMapper) {
    this.chatService = chatService;
    this.catalogService = catalogService;
    this.historyMapper = historyMapper;
  }

  @GetMapping({ "", "/" })
  public String chat(HttpSession session, Model model) {
    String redirect = guard(session);
    if (redirect != null) {
      return redirect;
    }
    RecommendationChat chat = currentChat(session);
    if (chat == null) {
      return "redirect:/recommendation/complete";
    }
    // An error from the last POST is shown once here, so a browser refresh re-runs this GET, not the paid POST.
    Object error = session.getAttribute(FLASH_ERROR_ATTRIBUTE);
    if (error != null) {
      model.addAttribute("error", error);
      model.addAttribute("answer", session.getAttribute(FLASH_ANSWER_ATTRIBUTE));
      session.removeAttribute(FLASH_ERROR_ATTRIBUTE);
      session.removeAttribute(FLASH_ANSWER_ATTRIBUTE);
    }
    return show(chat, model);
  }

  @PostMapping("/start")
  public String start(@RequestParam(defaultValue = "") String csrfToken, HttpSession session, Model model) {
    String redirect = guard(session);
    if (redirect != null) {
      return redirect;
    }
    checkToken(csrfToken, session);
    RecommendationIntake intake = RecommendationController.currentIntake(session);
    try {
      // 시작할 때마다 유료 모델 호출이 나가므로, 대기 시간 안의 반복 클릭은 거절한다
      // 탭 두 개가 동시에 검사를 통과하지 못하도록 확인과 기록을 한 번에 한다
      synchronized (session) {
        Long last = (Long) session.getAttribute(LAST_START_ATTRIBUTE);
        long now = System.currentTimeMillis();
        if (last != null && now - last < START_COOLDOWN_MILLIS) {
          throw new ClaudeException("잠시 후 다시 시작해 주세요.");
        }
        session.setAttribute(LAST_START_ATTRIBUTE, now);
      }
      try {
        session.setAttribute(CHAT_SESSION_ATTRIBUTE, chatService.start(intake));
      } catch (ClaudeException e) {
        // 호출이 실패했으면 대기 없이 바로 다시 시도할 수 있게 한다
        session.removeAttribute(LAST_START_ATTRIBUTE);
        throw e;
      }
    } catch (ClaudeException e) {
      model.addAttribute("error", e.getMessage());
      model.addAttribute("intake", intake);
      model.addAttribute("category", catalogService.getCategory(intake.getCategoryId()));
      return COMPLETE_VIEW;
    }
    return "redirect:/recommendation/chat";
  }

  @PostMapping("/answer")
  public String answer(@RequestParam(defaultValue = "") String answer,
      @RequestParam(defaultValue = "") String csrfToken, HttpSession session) {
    String redirect = guard(session);
    if (redirect != null) {
      return redirect;
    }
    checkToken(csrfToken, session);
    RecommendationChat chat = currentChat(session);
    if (chat == null) {
      return "redirect:/recommendation/complete";
    }
    // 대화마다 요청을 한 번에 하나만 처리해서, 탭 두 개가 턴을 섞지 못하게 한다
    synchronized (chat) {
      if (chat.getResult() != null) {
        return "redirect:/recommendation/chat";
      }
      String text = answer.strip();
      if (text.isEmpty() || text.length() > MAX_ANSWER_CHARS) {
        return flashError(session, "답변을 1자 이상 " + MAX_ANSWER_CHARS + "자 이내로 입력해 주세요.", answer);
      }
      try {
        chatService.answer(chat, text);
        if (chat.getResult() != null) {
          RecommendationIntake intake = chat.getIntake();
          historyMapper.insertHistory(intake.getUsername(), intake.getCategoryId(),
              chat.getResult().getProduct().getProductId(), String.join("\n", intake.getCurrentPets()),
              chat.getResult().getSummary(), new RecommendationSnapshot(chat).toBytes());
        }
      } catch (ClaudeException e) {
        return flashError(session, e.getMessage(), answer);
      }
    }
    return "redirect:/recommendation/chat";
  }

  private static String flashError(HttpSession session, String message, String answer) {
    session.setAttribute(FLASH_ERROR_ATTRIBUTE, message);
    session.setAttribute(FLASH_ANSWER_ATTRIBUTE, answer);
    return "redirect:/recommendation/chat";
  }

  private String show(RecommendationChat chat, Model model) {
    model.addAttribute("chat", chat);
    return CHAT_VIEW;
  }

  /** 사전 질문 페이지와 같은 규칙. 로그인했고, 이 계정의 사전 답변이 있어야 한다. */
  private static String guard(HttpSession session) {
    if (!RecommendationController.signedIn(session)) {
      return "redirect:/account";
    }
    return RecommendationController.currentIntake(session) == null ? "redirect:/recommendation" : null;
  }

  private static void checkToken(String csrfToken, HttpSession session) {
    if (!csrfToken.equals(session.getAttribute(RecommendationController.TOKEN_ATTRIBUTE))) {
      throw new ResponseStatusException(HttpStatus.FORBIDDEN, "Invalid recommendation form token");
    }
  }

  /** 현재 사전 답변에 해당하는 대화. 사전 답변을 다시 제출하면 이전 대화는 무효가 된다. */
  private static RecommendationChat currentChat(HttpSession session) {
    Object value = session.getAttribute(CHAT_SESSION_ATTRIBUTE);
    if (value instanceof RecommendationChat
        && ((RecommendationChat) value).getIntake() == RecommendationController.currentIntake(session)) {
      return (RecommendationChat) value;
    }
    return null;
  }
}
