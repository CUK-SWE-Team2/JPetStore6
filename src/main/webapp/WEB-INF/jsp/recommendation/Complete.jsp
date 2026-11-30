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
    <h1>사전 답변을 받았어요</h1>
    <h2>현재 기르는 동물</h2>
    <c:choose>
        <c:when test="${empty intake.currentPets}"><p>없음</p></c:when>
        <c:otherwise><ul><c:forEach var="pet" items="${intake.currentPets}"><li><c:out value="${pet}" /></li></c:forEach></ul></c:otherwise>
    </c:choose>
    <h2>추천받고 싶은 카테고리</h2>
    <p><c:out value="${category.name}" /></p>
    <c:if test="${not empty error}">
        <p class="recommendation-error" role="alert"><c:out value="${error}" /></p>
    </c:if>
    <p>답변은 현재 로그인 세션 동안 보관됩니다. 상담을 시작하면 입력한 동물 정보와 답변, 익명 처리된 리뷰 내용이 AI 서비스(Anthropic Claude)로 전송됩니다.</p>
    <div class="recommendation-actions">
        <form method="post" action="${pageContext.request.contextPath}/recommendation/chat/start" accept-charset="UTF-8">
            <input type="hidden" name="csrfToken" value="<c:out value='${sessionScope.recommendationCsrfToken}' />" />
            <button type="submit"><c:choose><c:when test="${sessionScope.recommendationChat.intake == intake and empty sessionScope.recommendationChat.result}">새 상담 시작 (진행 중인 상담은 사라져요)</c:when><c:otherwise>AI 상담 시작</c:otherwise></c:choose></button>
        </form>
        <c:if test="${sessionScope.recommendationChat.intake == intake}">
            <a class="Button" href="${pageContext.request.contextPath}/recommendation/chat">진행 중인 상담 이어가기</a>
        </c:if>
        <a class="Button" href="${pageContext.request.contextPath}/recommendation">답변 수정</a>
        <a href="${pageContext.request.contextPath}/catalog">메인으로 돌아가기</a>
    </div>
</main>
<%@ include file="../common/IncludeBottom.jsp" %>
