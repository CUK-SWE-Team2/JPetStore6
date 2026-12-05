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

import java.io.ByteArrayInputStream;
import java.io.ByteArrayOutputStream;
import java.io.IOException;
import java.io.ObjectInputStream;
import java.io.ObjectOutputStream;
import java.io.Serializable;
import java.util.ArrayList;
import java.util.List;

/** 끝난 상담의 질의응답과 추천 결과. 내역 화면에서 그대로 다시 보여주려고 DB에 직렬화해 저장한다. */
public class RecommendationSnapshot implements Serializable {
  private static final long serialVersionUID = 1L;

  private final List<ChatMessage> transcript;
  private final RecommendationResult result;

  public RecommendationSnapshot(RecommendationChat chat) {
    this.transcript = new ArrayList<>(chat.getTranscript());
    this.result = chat.getResult();
  }

  public List<ChatMessage> getTranscript() {
    return transcript;
  }

  public RecommendationResult getResult() {
    return result;
  }

  public byte[] toBytes() {
    ByteArrayOutputStream bytes = new ByteArrayOutputStream();
    try (ObjectOutputStream out = new ObjectOutputStream(bytes)) {
      out.writeObject(this);
    } catch (IOException e) {
      throw new IllegalStateException(e);
    }
    return bytes.toByteArray();
  }

  /** 우리 DB에 우리가 쓴 값만 읽는다. 클래스가 바뀌어 읽지 못하면 null. */
  public static RecommendationSnapshot fromBytes(byte[] data) {
    try (ObjectInputStream in = new ObjectInputStream(new ByteArrayInputStream(data))) {
      return (RecommendationSnapshot) in.readObject();
    } catch (IOException | ClassNotFoundException | ClassCastException e) {
      return null;
    }
  }
}
