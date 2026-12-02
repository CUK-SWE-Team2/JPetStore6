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
<%@ include file="../common/IncludeTop.jsp"%>

<div id="Welcome">
    <div id="WelcomeContent">
        <c:if test="${sessionScope.accountBean != null }">
            <c:if test="${sessionScope.accountBean.authenticated}">
                Welcome <c:out value="${sessionScope.accountBean.account.firstName}"/>!
            </c:if>
        </c:if>
    </div>
</div>

<div id="Main">
    <section class="home-hero" lang="ko">
        <span class="eyebrow">A LITTLE FRIEND, A LIFELONG PROMISE</span>
        <h1>작은 만남으로 시작되는<br />평생의 가족.</h1>
        <p>나의 생활에 맞는 반려동물을 알아보고,<br />함께할 내일을 천천히 준비해 보세요.</p>
        <button id="openCategoryDialog" type="button" aria-haspopup="dialog" aria-controls="categoryDialog">새로운 가족 알아보기</button>
        <span class="hero-note">충분히 알아보고, 책임 있게 함께해요.</span>
    </section>
    <div id="Sidebar">
        <div id="SidebarContent">
            <a href="${pageContext.request.contextPath}/catalog/viewCategory?categoryId=FISH">Fish <small>물고기 · 수중의 작은 친구</small></a>
            <a href="${pageContext.request.contextPath}/catalog/viewCategory?categoryId=DOGS">Dogs <small>강아지 · 함께 걷는 일상</small></a>
            <a href="${pageContext.request.contextPath}/catalog/viewCategory?categoryId=CATS">Cats <small>고양이 · 다정한 동행</small></a>
            <a href="${pageContext.request.contextPath}/catalog/viewCategory?categoryId=REPTILES">Reptiles <small>파충류 · 특별한 매력</small></a>
            <a href="${pageContext.request.contextPath}/catalog/viewCategory?categoryId=BIRDS">Birds <small>새 · 생기 가득한 하루</small></a>
        </div>
    </div>
    <div id="MainImage">
        <div id="MainImageContent">
            <map name="estoremap">
                <area alt="Birds" coords="72,2,280,250" href="${pageContext.request.contextPath}/catalog/viewCategory?categoryId=BIRDS" shape="RECT" />
                <area alt="Fish" coords="2,180,72,250" href="${pageContext.request.contextPath}/catalog/viewCategory?categoryId=FISH" shape="RECT" />
                <area alt="Dogs" coords="60,250,130,320" href="${pageContext.request.contextPath}/catalog/viewCategory?categoryId=DOGS" shape="RECT" />
                <area alt="Reptiles" coords="140,270,210,340" href="${pageContext.request.contextPath}/catalog/viewCategory?categoryId=REPTILES" shape="RECT" />
                <area alt="Cats" coords="225,240,295,310" href="${pageContext.request.contextPath}/catalog/viewCategory?categoryId=CATS" shape="RECT" />
                <area alt="Birds" coords="280,180,350,250" href="${pageContext.request.contextPath}/catalog/viewCategory?categoryId=BIRDS" shape="RECT" />
            </map>
            <img height="355" src="${pageContext.request.contextPath}/images/splash.gif" alt="JPetStore 동물 카테고리 안내" align="middle" usemap="#estoremap" width="350" />
        </div>
    </div>

    <c:if test="${sessionScope.accountBean.authenticated}">
        <div id="RecommendationEntry">
            <a class="Button" href="${pageContext.request.contextPath}/recommendation">동물 추천 받아보기</a>
        </div>
    </c:if>
    <div id="Separator">&nbsp;</div>
</div>

<dialog id="categoryDialog" class="category-modal" aria-labelledby="categoryDialogTitle" aria-describedby="categoryDialogDescription" lang="ko">
    <div class="category-modal__header">
        <span class="eyebrow">MEET YOUR NEW FAMILY</span>
        <button id="closeCategoryDialog" class="secondary" type="button" aria-label="카테고리 선택 모달 닫기" autofocus>닫기 <span aria-hidden="true">×</span></button>
    </div>
    <h2 id="categoryDialogTitle">어떤 가족을 만나고 싶으세요?</h2>
    <p id="categoryDialogDescription">관심 있는 동물을 선택하고, 함께할 생활을 알아보세요.</p>
    <nav class="category-modal__choices" aria-label="동물 카테고리">
        <a href="${pageContext.request.contextPath}/catalog/viewCategory?categoryId=FISH">Fish <small>물고기</small></a>
        <a href="${pageContext.request.contextPath}/catalog/viewCategory?categoryId=DOGS">Dogs <small>강아지</small></a>
        <a href="${pageContext.request.contextPath}/catalog/viewCategory?categoryId=CATS">Cats <small>고양이</small></a>
        <a href="${pageContext.request.contextPath}/catalog/viewCategory?categoryId=REPTILES">Reptiles <small>파충류</small></a>
        <a href="${pageContext.request.contextPath}/catalog/viewCategory?categoryId=BIRDS">Birds <small>새</small></a>
    </nav>
    <p class="muted">충분히 알아보고, 책임 있게 함께해요.</p>
</dialog>

<%@ include file="../common/IncludeBottom.jsp"%>
