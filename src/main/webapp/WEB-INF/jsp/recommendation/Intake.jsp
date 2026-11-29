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
    <h1>반려동물 추천</h1>
    <p>함께 지내는 동물과 관심 있는 카테고리를 알려주세요.</p>
    <c:if test="${not empty error}">
        <p class="recommendation-error" role="alert"><c:out value="${error}" /></p>
    </c:if>
    <form method="post" action="${pageContext.request.contextPath}/recommendation" accept-charset="UTF-8">
        <input type="hidden" name="csrfToken" value="<c:out value='${sessionScope.recommendationCsrfToken}' />" />
        <fieldset>
            <legend>1. 현재 기르고 있는 동물이 있나요?</legend>
            <label for="currentPets">기르고 있는 동물을 모두 입력해 주세요.</label>
            <p id="petsHelp">한 줄에 한 종류씩 적어주세요. 예를 들어 ‘푸들 1마리’, ‘금붕어 2마리’처럼 입력할 수 있어요.</p>
            <textarea id="currentPets" name="currentPets" rows="5" maxlength="2000" aria-describedby="petsHelp"><c:out value="${currentPets}" /></textarea>
            <label class="recommendation-option"><input type="checkbox" name="noPets" value="true" ${noPets ? 'checked' : ''} /> 없음</label>
        </fieldset>
        <fieldset>
            <legend>2. 어떤 동물을 추천받고 싶으세요?</legend>
            <div class="recommendation-categories">
                <c:forEach var="category" items="${categories}">
                    <label class="recommendation-option">
                        <input type="radio" name="categoryId" value="<c:out value='${category.categoryId}' />" required ${categoryId == category.categoryId ? 'checked' : ''} />
                        <c:choose>
                            <c:when test="${category.categoryId == 'FISH'}">물고기 (Fish)</c:when>
                            <c:when test="${category.categoryId == 'DOGS'}">개 (Dogs)</c:when>
                            <c:when test="${category.categoryId == 'REPTILES'}">파충류 (Reptiles)</c:when>
                            <c:when test="${category.categoryId == 'CATS'}">고양이 (Cats)</c:when>
                            <c:when test="${category.categoryId == 'BIRDS'}">새 (Birds)</c:when>
                        </c:choose>
                    </label>
                </c:forEach>
            </div>
        </fieldset>
        <button type="submit">사전 답변 제출</button>
        <a href="${pageContext.request.contextPath}/catalog">메인으로 돌아가기</a>
    </form>
</main>
<%@ include file="../common/IncludeBottom.jsp" %>
