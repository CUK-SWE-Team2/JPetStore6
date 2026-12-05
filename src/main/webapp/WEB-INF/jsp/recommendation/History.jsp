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
<main id="Recommendation" class="history" lang="ko">
    <h1>AI 추천 내역</h1>
    <c:choose>
        <c:when test="${empty historyList}"><p>아직 추천받은 내역이 없어요.</p></c:when>
        <c:otherwise>
            <table class="history-table">
                <tr><th>날짜</th><th>추천 상품</th><th>기르는 동물</th><th>요약</th></tr>
                <c:forEach var="h" items="${historyList}">
                    <tr>
                        <td><fmt:formatDate value="${h.createdAt}" pattern="yyyy-MM-dd HH:mm" /></td>
                        <td><c:choose><c:when test="${h.detailAvailable}"><a href="${pageContext.request.contextPath}/recommendation/history/${h.historyId}"><c:out value="${h.productName}" /></a></c:when><c:otherwise><c:out value="${h.productName}" /></c:otherwise></c:choose></td>
                        <td><c:out value="${empty h.currentPets ? '없음' : h.currentPets}" /></td>
                        <td><c:out value="${h.shortSummary}" /></td>
                    </tr>
                </c:forEach>
            </table>
        </c:otherwise>
    </c:choose>
    <p class="recommendation-actions">
        <a class="Button" href="${pageContext.request.contextPath}/recommendation">AI 추천 받기</a>
        <a class="Button" href="${pageContext.request.contextPath}/account/edit">돌아가기</a>
    </p>
</main>
<%@ include file="../common/IncludeBottom.jsp" %>
