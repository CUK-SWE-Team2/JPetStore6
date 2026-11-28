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
    <p>AI와의 맞춤 상담은 준비 중입니다. 답변은 현재 로그인 세션 동안 보관됩니다.</p>
    <a class="Button" href="${pageContext.request.contextPath}/recommendation">답변 수정</a>
    <a href="${pageContext.request.contextPath}/catalog">메인으로 돌아가기</a>
</main>
<%@ include file="../common/IncludeBottom.jsp" %>
