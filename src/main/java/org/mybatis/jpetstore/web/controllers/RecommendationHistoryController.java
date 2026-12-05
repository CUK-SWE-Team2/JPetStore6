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

import org.mybatis.jpetstore.domain.RecommendationHistory;
import org.mybatis.jpetstore.domain.RecommendationSnapshot;
import org.mybatis.jpetstore.mapper.RecommendationHistoryMapper;
import org.springframework.stereotype.Controller;
import org.springframework.ui.Model;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PathVariable;
import org.springframework.web.bind.annotation.RequestMapping;

/** 로그인한 회원 본인의 AI 추천 내역. */
@Controller
@RequestMapping("/recommendation/history")
public class RecommendationHistoryController {
  private final RecommendationHistoryMapper historyMapper;

  public RecommendationHistoryController(RecommendationHistoryMapper historyMapper) {
    this.historyMapper = historyMapper;
  }

  @GetMapping({ "", "/" })
  public String list(HttpSession session, Model model) {
    if (!RecommendationController.signedIn(session)) {
      return "redirect:/account";
    }
    AccountController.AccountSession account = (AccountController.AccountSession) session.getAttribute("accountBean");
    model.addAttribute("historyList", historyMapper.getHistoryByUsername(account.getAccount().getUsername()));
    return "recommendation/History";
  }

  /** 저장해 둔 상담을 상담 화면 그대로 다시 보여준다. 본인 내역만 열린다. */
  @GetMapping("/{historyId}")
  public String view(@PathVariable Long historyId, HttpSession session, Model model) {
    if (!RecommendationController.signedIn(session)) {
      return "redirect:/account";
    }
    AccountController.AccountSession account = (AccountController.AccountSession) session.getAttribute("accountBean");
    RecommendationHistory history = historyMapper.getHistory(historyId, account.getAccount().getUsername());
    byte[] data = history == null ? null : history.getSnapshot();
    RecommendationSnapshot snapshot = data == null ? null : RecommendationSnapshot.fromBytes(data);
    if (snapshot == null) {
      return "redirect:/recommendation/history";
    }
    model.addAttribute("chat", snapshot);
    model.addAttribute("fromHistory", true);
    return "recommendation/Chat";
  }
}
