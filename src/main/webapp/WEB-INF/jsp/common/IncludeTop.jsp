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
<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" language="java" %>
<%@ taglib uri="http://java.sun.com/jsp/jstl/core" prefix="c"%>
<%@ taglib uri="http://java.sun.com/jsp/jstl/fmt" prefix="fmt"%>
<%@ taglib uri="http://java.sun.com/jsp/jstl/functions" prefix="fn"%>
<c:set var="imageBasePath" value="${pageContext.request.contextPath}/images/" />

<!DOCTYPE html>
<html lang="en">

<head>
    <link rel="StyleSheet"
          href="${pageContext.request.contextPath}/css/jpetstore.css"
          type="text/css"
          media="screen" />
    <link rel="stylesheet" href="${pageContext.request.contextPath}/css/store-theme.css" />

    <meta name="generator"
          content="HTML Tidy for Linux/x86 (vers 1st November 2002), see www.w3.org" />

    <title>JPetStore Demo</title>
    <meta charset="UTF-8" />
    <meta name="viewport" content="width=device-width, initial-scale=1" />
    <script src="${pageContext.request.contextPath}/js/store-ui.js" defer></script>
    <meta http-equiv="Cache-Control" content="max-age=0" />
    <meta http-equiv="Cache-Control" content="no-cache" />
    <meta http-equiv="expires" content="0" />
    <meta http-equiv="Expires" content="Tue, 01 Jan 1980 1:00:00 GMT" />
    <meta http-equiv="Pragma" content="no-cache" />
</head>

<body>
    <a class="skip-link" href="#Content">Skip to content · 본문 바로가기</a>

    <div id="Header">

        <div id="Logo">
            <div id="LogoContent">
                <a href="${pageContext.request.contextPath}/catalog">
                    <span class="brand-mark" aria-hidden="true">JP</span><span>JPetStore<span class="brand-caption">함께하는 삶의 시작</span></span>
                </a>
            </div>
        </div>

        <div id="Menu">
            <div id="MenuContent">

                <a href="${pageContext.request.contextPath}/cart" aria-label="Shopping Cart · 장바구니">
                    <img align="middle"
                         name="img_cart"
                         src="${pageContext.request.contextPath}/images/cart.gif" />
                    <span>Cart</span>
                </a>

                <img align="middle"
                     src="${pageContext.request.contextPath}/images/separator.gif" />

                <c:choose>
                    <c:when test="${sessionScope.accountBean == null || !sessionScope.accountBean.authenticated}">
                        <a href="${pageContext.request.contextPath}/account">Sign In</a>
                        <a href="${pageContext.request.contextPath}/account/new">Sign Up</a>
                    </c:when>

                    <c:otherwise>
                        <a href="${pageContext.request.contextPath}/account/signoff">Sign Out</a>

                        <img align="middle"
                             src="${pageContext.request.contextPath}/images/separator.gif" />

                        <a href="${pageContext.request.contextPath}/account/edit">My Account</a>
                    </c:otherwise>
                </c:choose>

                <img align="middle"
                     src="${pageContext.request.contextPath}/images/separator.gif" />

                <a href="${pageContext.request.contextPath}/help.html">?</a>

            </div>
        </div>

        <div id="Search">
            <div id="SearchContent">

                <form method="get"
                      action="${pageContext.request.contextPath}/catalog/searchProducts">

                    <input type="text"
                           name="keyword"
                           aria-label="Search pets · 반려동물 검색"
                           placeholder="어떤 가족을 찾고 있나요?"
                           size="14" />

                    <input type="submit"
                           name="searchProducts"
                           value="Search" />

                </form>

            </div>
        </div>

        <div id="QuickLinks">
            <a href="${pageContext.request.contextPath}/catalog/viewAllItems">All</a>
            <img src="${pageContext.request.contextPath}/images/separator.gif" />

            <a href="${pageContext.request.contextPath}/catalog/viewCategory?categoryId=FISH">
                Fish <span lang="ko">물고기</span>
            </a>

            <img src="${pageContext.request.contextPath}/images/separator.gif" />

            <a href="${pageContext.request.contextPath}/catalog/viewCategory?categoryId=DOGS">
                Dogs <span lang="ko">강아지</span>
            </a>

            <img src="${pageContext.request.contextPath}/images/separator.gif" />

            <a href="${pageContext.request.contextPath}/catalog/viewCategory?categoryId=REPTILES">
                Reptiles <span lang="ko">파충류</span>
            </a>

            <img src="${pageContext.request.contextPath}/images/separator.gif" />

            <a href="${pageContext.request.contextPath}/catalog/viewCategory?categoryId=CATS">
                Cats <span lang="ko">고양이</span>
            </a>

            <img src="${pageContext.request.contextPath}/images/separator.gif" />

            <a href="${pageContext.request.contextPath}/catalog/viewCategory?categoryId=BIRDS">
                Birds <span lang="ko">새</span>
            </a>

        </div>

    </div>

    <div id="Content">

        <c:if test="${not empty message}">
            <ul class="messages" role="status">
                <li><c:out value="${message}"/></li>
            </ul>
        </c:if>
