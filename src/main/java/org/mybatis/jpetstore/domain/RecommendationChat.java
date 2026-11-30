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
import java.util.concurrent.CopyOnWriteArrayList;

/** 추천 대화 하나의 상태. 세션에 보관한다. */
public class RecommendationChat implements Serializable {
  private static final long serialVersionUID = 1L;

  private final RecommendationIntake intake;
  private final RecommendationContext context;
  // copy-on-write: 화면은 컨트롤러가 반환된 뒤 락 밖에서 그려지고, 그동안 다른 탭이 메시지를 추가할 수 있다
  private final List<ChatMessage> messages = new CopyOnWriteArrayList<>();
  private int questionCount;
  private RecommendationResult result;

  public RecommendationChat(RecommendationIntake intake, RecommendationContext context) {
    this.intake = intake;
    this.context = context;
  }

  public RecommendationIntake getIntake() {
    return intake;
  }

  public RecommendationContext getContext() {
    return context;
  }

  /** 모델에 보내는 내용. 컨텍스트로 만든 후보 텍스트가 맨 앞에 오고, 그 뒤에 대화가 이어진다. */
  public List<ChatMessage> getMessages() {
    List<ChatMessage> all = new ArrayList<>();
    all.add(new ChatMessage("user", context.getText() + "\n\n위 후보 중에서 이 회원에게 맞는 품목을 추천하기 위한 상담을 시작해 주세요."));
    all.addAll(messages);
    return all;
  }

  /** 회원에게 보여줄 메시지. AI의 질문과 회원의 답변이다. */
  public List<ChatMessage> getTranscript() {
    return new ArrayList<>(messages);
  }

  public int getQuestionCount() {
    return questionCount;
  }

  public RecommendationResult getResult() {
    return result;
  }

  public void addMessage(ChatMessage message) {
    messages.add(message);
  }

  public void removeLastMessage() {
    messages.remove(messages.size() - 1);
  }

  public void recordQuestion(String question) {
    messages.add(new ChatMessage("assistant", question));
    questionCount++;
  }

  public void finish(RecommendationResult result) {
    this.result = result;
  }
}
