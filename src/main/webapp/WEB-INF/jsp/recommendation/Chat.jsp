<%--

       Copyright 2010-2026 the original author or authors.

       Licensed under the Apache License, Version 2.0 (the "License");
       you may not use this file except in compliance with the License.
       You may obtain a copy of the License at

          https://www.apache.org/licenses/LICENSE-2.0

       Unless required by applicable law or agreed to in writing, software
       distributed under the License is distributed on an "AS IS" BASIS,
       WITHOUT WARRANTIES OR CONDITIONS OF ANY KIND, either express or implied.
       See the License for the specific language governing permissions and
       limitations under the License.

--%>
<%@ page pageEncoding="UTF-8" %>
<%@ include file="../common/IncludeTop.jsp" %>
<main id="Recommendation" lang="ko">
    <h1>AI 맞춤 상담</h1>
    <c:set var="q" value="0" />
    <c:forEach var="message" items="${chat.transcript}">
        <c:if test="${message.role == 'assistant'}"><c:set var="q" value="${q + 1}" /></c:if>
        <p><strong><c:out value="${message.role == 'assistant' ? 'Q'.concat(q) : '나'}" /></strong>: <c:out value="${message.content}" /></p>
    </c:forEach>
    <c:choose>
        <c:when test="${not empty chat.result}">
            <h2>추천 결과</h2>
            <h3><a href="${pageContext.request.contextPath}/catalog/viewProduct?productId=<c:out value='${chat.result.product.productId}' />"><c:out value="${chat.result.product.name}" /></a></h3>
            <p><c:out value="${chat.result.summary}" /></p>
            <h3>내 답변과 맞은 점</h3>
            <h4>공식 자료 기반 상세정보</h4>
            <c:choose>
                <c:when test="${empty chat.result.officialMatches}"><p>확인 필요 (아직 등록된 자료가 없어요)</p></c:when>
                <c:otherwise>
                    <ul>
                        <c:forEach var="match" items="${chat.result.officialMatches}">
                            <li>‘<c:out value="${match.answer}" />’ → <c:out value="${match.trait}" /></li>
                        </c:forEach>
                    </ul>
                </c:otherwise>
            </c:choose>
            <h4>상품 설명 기반</h4>
            <c:choose>
                <c:when test="${empty chat.result.descriptionMatches}"><p>없음</p></c:when>
                <c:otherwise>
                    <ul>
                        <c:forEach var="match" items="${chat.result.descriptionMatches}">
                            <li>‘<c:out value="${match.answer}" />’ → <c:out value="${match.trait}" /></li>
                        </c:forEach>
                    </ul>
                </c:otherwise>
            </c:choose>
            <h4>다른 회원의 리뷰 경험 기반</h4>
            <c:choose>
                <c:when test="${empty chat.result.reviewMatches}"><p>없음</p></c:when>
                <c:otherwise>
                    <ul>
                        <c:forEach var="match" items="${chat.result.reviewMatches}">
                            <li>‘<c:out value="${match.answer}" />’ → <c:out value="${match.trait}" />
                                <c:forEach var="review" items="${match.reviews}">
                                    <blockquote>
                                        <p>별점 <c:out value="${review.rating}" />
                                            <c:forEach var="metric" items="${review.metrics}"> · <c:choose><c:when test="${metric.highlighted}"><strong><c:out value="${metric.label}" />: <c:out value="${metric.value}" /></strong></c:when><c:otherwise><c:out value="${metric.label}" />: <c:out value="${metric.value}" /></c:otherwise></c:choose></c:forEach>
                                        </p>
                                        <p><c:forEach var="part" items="${review.parts}"><c:choose><c:when test="${part.highlighted}"><strong><c:out value="${part.text}" /></strong></c:when><c:otherwise><c:out value="${part.text}" /></c:otherwise></c:choose> </c:forEach></p>
                                    </blockquote>
                                </c:forEach>
                            </li>
                        </c:forEach>
                    </ul>
                </c:otherwise>
            </c:choose>
            <c:if test="${fromHistory}"><a class="Button" href="${pageContext.request.contextPath}/recommendation/history">내역으로</a></c:if>
            <a class="Button" href="${pageContext.request.contextPath}/recommendation/complete">다시 상담하기</a>
            <a href="${pageContext.request.contextPath}/catalog">메인으로 돌아가기</a>
        </c:when>
        <c:otherwise>
            <c:if test="${not empty error}">
                <p class="recommendation-error" role="alert"><c:out value="${error}" /></p>
            </c:if>
            <form method="post" action="${pageContext.request.contextPath}/recommendation/chat/answer" accept-charset="UTF-8">
                <input type="hidden" name="csrfToken" value="<c:out value='${sessionScope.recommendationCsrfToken}' />" />
                <label for="answer">답변</label>
                <textarea id="answer" name="answer" rows="3" maxlength="500" required><c:out value="${answer}" /></textarea>
                <button type="submit">답변 보내기</button>
            </form>
        </c:otherwise>
    </c:choose>
</main>
<%@ include file="../common/IncludeBottom.jsp" %>
