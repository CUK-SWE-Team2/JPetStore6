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

import com.fasterxml.jackson.databind.JsonNode;
import com.fasterxml.jackson.databind.ObjectMapper;
import com.fasterxml.jackson.databind.node.ArrayNode;
import com.fasterxml.jackson.databind.node.ObjectNode;

import java.io.IOException;
import java.net.URI;
import java.net.http.HttpClient;
import java.net.http.HttpRequest;
import java.net.http.HttpResponse;
import java.time.Duration;
import java.util.List;

import org.mybatis.jpetstore.domain.ChatMessage;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Component;

/**
 * 최소한의 Claude Messages API 클라이언트. 도구 호출 하나로 답하게 하고 그 도구의 입력을 돌려줘서, 호출하는 쪽이 자유 텍스트 대신 구조화된 JSON을 받게 한다. API 키는
 * JPETSTORE_AI_KEY 환경변수에서 읽고 로그에는 남기지 않는다.
 */
@Component
public class ClaudeClient {

  /** 회원에게 그대로 보여줘도 되는 메시지를 담은 예외. */
  public static class ClaudeException extends RuntimeException {
    private static final long serialVersionUID = 1L;

    public ClaudeException(String message) {
      super(message);
    }
  }

  static final String DEFAULT_MODEL = "claude-haiku-5-5";
  static final int MAX_TOKENS = 4096;
  static final String DEFAULT_URL = "https://api.anthropic.com/v1/messages";
  private static final ObjectMapper MAPPER = new ObjectMapper();

  private final String apiKey;
  private final String url;
  private final String model;
  private final Duration timeout;
  private final HttpClient http;

  @Autowired
  public ClaudeClient() {
    this(System.getenv("JPETSTORE_AI_KEY"), System.getenv().getOrDefault("ANTHROPIC_API_URL", DEFAULT_URL),
        DEFAULT_MODEL, Duration.ofSeconds(30));
  }

  ClaudeClient(String apiKey, String url, String model, Duration timeout) {
    this.apiKey = apiKey;
    this.url = url;
    this.model = model;
    this.timeout = timeout;
    this.http = HttpClient.newBuilder().connectTimeout(Duration.ofSeconds(10)).build();
  }

  /**
   * 모델을 호출하고 도구 호출의 입력을 돌려준다.
   *
   * @param tool
   *          도구 정의: name, description, input_schema
   */
  public JsonNode callTool(String system, List<ChatMessage> messages, ObjectNode tool) {
    if (apiKey == null || apiKey.isBlank()) {
      throw new ClaudeException("AI 추천 서비스가 설정되지 않았습니다. 관리자에게 문의해 주세요.");
    }
    ObjectNode body = MAPPER.createObjectNode();
    body.put("model", model);
    // 모델의 내부 추론(thinking) 토큰도 이 한도에 포함된다. 1024로는 추천 단계에서 추론이 끝나기 전에 잘려 도구 호출이 사라졌다
    body.put("max_tokens", MAX_TOKENS);
    body.put("system", system + "\n\n반드시 '" + tool.get("name").asText() + "' 도구를 호출해서만 답하세요. 일반 텍스트로 답하지 마세요.");
    ArrayNode array = body.putArray("messages");
    for (ChatMessage message : messages) {
      array.addObject().put("role", message.getRole()).put("content", message.getContent());
    }
    body.putArray("tools").add(tool);
    // claude-sonnet-5-5(와 아마 더 새 모델)는 강제 tool_choice("tool"/"any")를 400으로 거부한다. "auto"와 시스템 프롬프트
    // 조합은 동작한다.
    // haiku는 강제를 받아들이므로 도구를 안 부르고 텍스트로 답하는 실패를 막는다
    ObjectNode choice = body.putObject("tool_choice");
    if (model.contains("haiku")) {
      choice.put("type", "tool").put("name", tool.get("name").asText());
    } else {
      choice.put("type", "auto");
    }

    HttpResponse<String> response;
    try {
      response = http.send(
          HttpRequest.newBuilder(URI.create(url)).timeout(timeout).header("x-api-key", apiKey)
              .header("anthropic-version", "2023-06-01").header("content-type", "application/json")
              .POST(HttpRequest.BodyPublishers.ofString(body.toString())).build(),
          HttpResponse.BodyHandlers.ofString());
    } catch (InterruptedException e) {
      Thread.currentThread().interrupt();
      throw new ClaudeException("AI 응답을 기다리다 중단되었습니다. 다시 시도해 주세요.");
    } catch (IOException e) {
      throw new ClaudeException("AI 서버에 연결하지 못했습니다. 잠시 후 다시 시도해 주세요.");
    }
    if (response.statusCode() != 200) {
      // 상태 코드와 에러 종류만 남긴다. 응답 본문에 요청 내용(동물 이름, 리뷰 글)이 그대로 들어올 수 있다
      String errorType = "unknown";
      try {
        errorType = MAPPER.readTree(response.body()).path("error").path("type").asText("unknown");
      } catch (IOException e) {
        // "unknown" 그대로 둔다
      }
      java.util.logging.Logger.getLogger(ClaudeClient.class.getName())
          .warning("Claude API " + response.statusCode() + " " + errorType);
      throw new ClaudeException("AI 서버가 요청을 처리하지 못했습니다. (상태 " + response.statusCode() + ")");
    }
    try {
      JsonNode root = MAPPER.readTree(response.body());
      StringBuilder types = new StringBuilder();
      for (JsonNode block : root.path("content")) {
        if ("tool_use".equals(block.path("type").asText())) {
          return block.path("input");
        }
        types.append(block.path("type").asText()).append(' ');
      }
      // 본문(회원 입력이 섞일 수 있음)은 남기지 않고 원인 구분에 필요한 값만 남긴다
      java.util.logging.Logger.getLogger(ClaudeClient.class.getName())
          .warning("Claude no tool_use: model=" + model + " stop_reason=" + root.path("stop_reason").asText("?")
              + " blocks=[" + types.toString().trim() + "] output_tokens="
              + root.path("usage").path("output_tokens").asText("?"));
    } catch (IOException e) {
      // 아래의 일반 메시지로 넘어간다
    }
    throw new ClaudeException("AI 응답을 해석하지 못했습니다. 다시 시도해 주세요.");
  }
}
