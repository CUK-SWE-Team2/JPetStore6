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

import com.fasterxml.jackson.databind.JsonNode;
import com.fasterxml.jackson.databind.ObjectMapper;
import com.fasterxml.jackson.databind.node.ObjectNode;
import com.sun.net.httpserver.HttpServer;

import java.io.IOException;
import java.net.InetSocketAddress;
import java.nio.charset.StandardCharsets;
import java.time.Duration;
import java.util.List;
import java.util.concurrent.atomic.AtomicReference;

import org.junit.jupiter.api.AfterEach;
import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.Test;
import org.mybatis.jpetstore.domain.ChatMessage;
import org.mybatis.jpetstore.service.ClaudeClient.ClaudeException;

class ClaudeClientTest {
  private static final ObjectMapper MAPPER = new ObjectMapper();

  private HttpServer server;
  private final AtomicReference<String> requestBody = new AtomicReference<>();
  private final AtomicReference<String> apiKeyHeader = new AtomicReference<>();
  private int status = 200;
  private String responseBody = "";

  @BeforeEach
  void startServer() throws IOException {
    server = HttpServer.create(new InetSocketAddress("127.0.0.1", 0), 0);
    server.createContext("/v1/messages", exchange -> {
      requestBody.set(new String(exchange.getRequestBody().readAllBytes(), StandardCharsets.UTF_8));
      apiKeyHeader.set(exchange.getRequestHeaders().getFirst("x-api-key"));
      byte[] bytes = responseBody.getBytes(StandardCharsets.UTF_8);
      exchange.sendResponseHeaders(status, bytes.length);
      exchange.getResponseBody().write(bytes);
      exchange.close();
    });
    server.start();
  }

  @AfterEach
  void stopServer() {
    server.stop(0);
  }

  private ClaudeClient client(String key) {
    return new ClaudeClient(key, "http://127.0.0.1:" + server.getAddress().getPort() + "/v1/messages", "test-model",
        Duration.ofSeconds(5));
  }

  private static ObjectNode tool() {
    ObjectNode tool = MAPPER.createObjectNode();
    tool.put("name", "respond");
    tool.putObject("input_schema").put("type", "object");
    return tool;
  }

  @Test
  void returnsToolInputAndSendsForcedToolRequest() throws IOException {
    responseBody = "{\"content\":[{\"type\":\"text\",\"text\":\"hi\"},"
        + "{\"type\":\"tool_use\",\"name\":\"respond\",\"input\":{\"action\":\"ask\",\"question\":\"산책은?\"}}]}";

    JsonNode input = client("sk-test").callTool("sys", List.of(new ChatMessage("user", "안녕")), tool());

    assertThat(input.get("action").asText()).isEqualTo("ask");
    assertThat(input.get("question").asText()).isEqualTo("산책은?");
    assertThat(apiKeyHeader.get()).isEqualTo("sk-test");
    JsonNode sent = MAPPER.readTree(requestBody.get());
    assertThat(sent.get("model").asText()).isEqualTo("test-model");
    assertThat(sent.get("system").asText()).startsWith("sys").contains("'respond'");
    assertThat(sent.get("messages").get(0).get("content").asText()).isEqualTo("안녕");
    assertThat(sent.get("tool_choice").get("type").asText()).isEqualTo("auto");
    assertThat(sent.get("max_tokens").asInt()).isEqualTo(ClaudeClient.MAX_TOKENS).isGreaterThanOrEqualTo(4096);
  }

  @Test
  void failsWithoutApiKeyAndNeverCallsServer() {
    assertThatThrownBy(() -> client(" ").callTool("s", List.of(), tool())).isInstanceOf(ClaudeException.class)
        .hasMessageContaining("설정되지 않았습니다");
    assertThat(requestBody.get()).isNull();
  }

  @Test
  void failsOnHttpErrorWithoutLeakingKeyOrBody() {
    status = 529;
    responseBody = "{\"error\":\"overloaded sk-test\"}";

    assertThatThrownBy(() -> client("sk-test").callTool("s", List.of(), tool())).isInstanceOf(ClaudeException.class)
        .hasMessageContaining("529").message().doesNotContain("sk-test", "overloaded");
  }

  @Test
  void failsWhenNoToolUseBlock() {
    responseBody = "{\"content\":[{\"type\":\"text\",\"text\":\"hi\"}]}";

    assertThatThrownBy(() -> client("k").callTool("s", List.of(), tool())).isInstanceOf(ClaudeException.class)
        .hasMessageContaining("해석하지 못했습니다");
  }

  @Test
  void failsOnUnparsableBody() {
    responseBody = "not json";

    assertThatThrownBy(() -> client("k").callTool("s", List.of(), tool())).isInstanceOf(ClaudeException.class);
  }
}
