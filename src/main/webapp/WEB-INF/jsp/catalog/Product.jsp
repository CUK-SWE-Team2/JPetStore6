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

<div id="BackLink">
    <a href="${pageContext.request.contextPath}/catalog/viewCategory?categoryId=${product.categoryId}">
        Return to <c:out value="${product.categoryId}"/>
    </a>
</div>

<div id="Catalog">

    <h2><c:out value="${product.name}"/></h2>

    <table>
        <tr>
            <th>Item ID</th>
            <th>Product ID</th>
            <th>Description</th>
            <th>List Price</th>
            <th>&nbsp;</th>
        </tr>

        <c:forEach var="item" items="${itemList}">
            <tr>
                <td>
                    <a href="${pageContext.request.contextPath}/catalog/viewItem?itemId=${item.itemId}">
                        <c:out value="${item.itemId}"/>
                    </a>
                </td>

                <td>
                    <c:out value="${item.product.productId}"/>
                </td>

                <td>
                    <c:out value="${item.attribute1}"/>
                    <c:out value="${item.attribute2}"/>
                    <c:out value="${item.attribute3}"/>
                    <c:out value="${item.attribute4}"/>
                    <c:out value="${item.attribute5}"/>
                    <c:out value="${product.name}"/>
                </td>

                <td>
                    <fmt:formatNumber
                        value="${item.listPrice}"
                        pattern="$#,##0.00"/>
                </td>

                <td>
                    <a class="Button"
                       href="${pageContext.request.contextPath}/cart/addItem?workingItemId=${item.itemId}">
                        Add to Cart
                    </a>
                </td>
            </tr>
        </c:forEach>

    </table>

    <%@ include file="IncludePetDetail.jspf" %>

</div>

<%@ include file="IncludePetSources.jspf" %>

<!-- ======================================= -->
<!-- 구매자 리뷰 -->
<!-- ======================================= -->

<div id="ReviewSection"
     style="clear:both;
            margin:22px auto 0;
            padding:22px;
            max-width:820px;
            background:white;
            border:1px solid #ddd;
            text-align:left;">

    <h2>구매자 리뷰</h2>

    <p>
        평균 별점:
        <strong>
            <fmt:formatNumber
                value="${averageRating}"
                minFractionDigits="1"
                maxFractionDigits="1"/> / 5
        </strong>

        &nbsp; | &nbsp;

        리뷰
        <strong>
            <c:out value="${reviewCount}"/>
        </strong>개
    </p>

    <!-- =================================== -->
    <!-- 리뷰 작성 권한 -->
    <!-- =================================== -->

    <c:choose>

        <c:when test="${not signedIn}">
            <p>
                리뷰를 작성하려면
                <a href="${pageContext.request.contextPath}/account">
                    로그인
                </a>
                해 주세요.
            </p>
        </c:when>

        <c:when test="${not canReview}">
            <p>
                해당 상품을 주문한 이력이 있는 회원만
                리뷰를 작성할 수 있습니다.
            </p>
        </c:when>

        <c:otherwise>

            <h3>
                <c:choose>
                    <c:when test="${not empty myReview}">
                        내 리뷰 수정
                    </c:when>

                    <c:otherwise>
                        리뷰 작성
                    </c:otherwise>
                </c:choose>
            </h3>

            <!-- =============================== -->
            <!-- 리뷰 등록 및 수정 폼 -->
            <!-- =============================== -->

            <form method="post"
                  action="${pageContext.request.contextPath}/review/save"
                  id="reviewForm">

                <input type="hidden"
                       name="productId"
                       value="<c:out value='${product.productId}'/>"/>

                <input type="hidden"
                       name="csrfToken"
                       value="<c:out value='${reviewCsrfToken}'/>"/>

                <c:if test="${not empty myReview}">
                    <input type="hidden"
                           name="reviewId"
                           value="<c:out value='${myReview.reviewId}'/>"/>
                </c:if>

                <!-- =========================== -->
                <!-- 종합 만족도 -->
                <!-- =========================== -->

                <p>
                    <label for="reviewRating">
                        <strong>종합 만족도 (필수)</strong>
                    </label>
                </p>

                <select id="reviewRating"
                        name="rating"
                        required
                        style="padding:8px; min-width:170px;">

                    <option value="">
                        별점을 선택해 주세요
                    </option>

                    <c:forEach var="star" begin="1" end="5">
                        <option value="${star}"
                            <c:if test="${not empty myReview and myReview.rating eq star}">
                                selected="selected"
                            </c:if>>
                            ${star}점
                        </option>
                    </c:forEach>

                </select>

                <!-- =========================== -->
                <!-- 공통 선택형 평가 -->
                <!-- =========================== -->

                <h3 style="margin-top:20px;">
                    공통 평가 (선택)
                </h3>

                <p style="padding:0;">
                    실제 양육 경험을 바탕으로 선택해 주세요.
                    경험이 없다면 양육 기간만 선택해도 됩니다.
                </p>

                <c:forEach var="metric" items="${commonReviewMetrics}">

                    <div class="review-metric ${metric.code ne 'EXPERIENCE_PERIOD' ? 'experience-field' : ''}"
                         style="margin:12px 0;">

                        <label for="${metric.code}">
                            <strong>
                                <c:out value="${metric.label}"/>
                            </strong>
                        </label>

                        <select id="${metric.code}"
                                name="${metric.code}"
                                style="display:block;
                                       padding:8px;
                                       margin-top:5px;
                                       width:100%;
                                       max-width:380px;">

                            <option value="">
                                선택 안 함
                            </option>

                            <c:forEach var="choice" items="${metric.options}">
                                <option value="${choice.key}"
                                    <c:if test="${not empty myReview and myReview.evaluationValues[metric.code] eq choice.key}">
                                        selected="selected"
                                    </c:if>>
                                    <c:out value="${choice.value}"/>
                                </option>
                            </c:forEach>

                        </select>

                    </div>

                </c:forEach>

                <!-- =========================== -->
                <!-- 동물군별 맞춤 평가 -->
                <!-- =========================== -->

                <c:if test="${not empty categoryReviewMetrics}">

                    <div class="experience-field">

                        <h3 style="margin-top:20px;">
                            동물군 맞춤 평가 (선택)
                        </h3>

                        <c:forEach var="metric" items="${categoryReviewMetrics}">

                            <div class="review-metric"
                                 style="margin:12px 0;">

                                <label for="${metric.code}">
                                    <strong>
                                        <c:out value="${metric.label}"/>
                                    </strong>
                                </label>

                                <select id="${metric.code}"
                                        name="${metric.code}"
                                        style="display:block;
                                               padding:8px;
                                               margin-top:5px;
                                               width:100%;
                                               max-width:380px;">

                                    <option value="">
                                        선택 안 함
                                    </option>

                                    <c:forEach var="choice" items="${metric.options}">
                                        <option value="${choice.key}"
                                            <c:if test="${not empty myReview and myReview.evaluationValues[metric.code] eq choice.key}">
                                                selected="selected"
                                            </c:if>>
                                            <c:out value="${choice.value}"/>
                                        </option>
                                    </c:forEach>

                                </select>

                            </div>

                        </c:forEach>

                    </div>

                </c:if>

                <!-- =========================== -->
                <!-- 자유 후기 -->
                <!-- =========================== -->

                <div style="margin:16px 0;">

                    <label for="reviewContent">
                        <strong>자유 후기 (선택)</strong>
                    </label>

                    <textarea id="reviewContent"
                              name="content"
                              maxlength="2000"
                              rows="5"
                              style="display:block;
                                     margin-top:6px;
                                     padding:8px;
                                     width:95%;"><c:out value="${myReview.content}"/></textarea>

                </div>

                <!-- =========================== -->
                <!-- 리뷰 저장 버튼 -->
                <!-- =========================== -->

                <button type="submit"
                        style="padding:9px 20px; cursor:pointer;">

                    <c:choose>
                        <c:when test="${not empty myReview}">
                            리뷰 수정
                        </c:when>

                        <c:otherwise>
                            리뷰 등록
                        </c:otherwise>
                    </c:choose>

                </button>

            </form>

            <!-- =============================== -->
            <!-- 리뷰 삭제 -->
            <!-- =============================== -->

            <c:if test="${not empty myReview}">

                <form method="post"
                      action="${pageContext.request.contextPath}/review/delete"
                      style="margin-top:8px;">

                    <input type="hidden"
                           name="productId"
                           value="<c:out value='${product.productId}'/>"/>

                    <input type="hidden"
                           name="reviewId"
                           value="<c:out value='${myReview.reviewId}'/>"/>

                    <input type="hidden"
                           name="csrfToken"
                           value="<c:out value='${reviewCsrfToken}'/>"/>

                    <button type="submit"
                            onclick="return confirm('정말 리뷰를 삭제할까요?');"
                            style="padding:8px 16px; cursor:pointer;">
                        리뷰 삭제
                    </button>

                </form>

            </c:if>

        </c:otherwise>

    </c:choose>

    <!-- =================================== -->
    <!-- 전체 리뷰 목록 -->
    <!-- =================================== -->

    <hr style="margin:25px 0;"/>

    <h3>전체 리뷰</h3>

    <c:if test="${empty reviews}">
        <p>아직 등록된 리뷰가 없습니다.</p>
    </c:if>

    <c:forEach var="review" items="${reviews}">

        <div style="border-bottom:1px solid #ddd;
                    padding:16px 0;">

            <div>
                <strong>
                    <c:out value="${review.displayUsername}"/>
                </strong>

                &nbsp; | &nbsp;

                <strong>
                    ★ <c:out value="${review.rating}"/>/5
                </strong>

                &nbsp; | &nbsp;

                <small>
                    <c:out value="${review.createdAt}"/>
                </small>
            </div>

            <!-- 선택형 평가 결과 -->

            <c:if test="${not empty review.evaluations}">

                <ul style="margin:8px 0;
                           padding-left:20px;">

                    <c:forEach var="evaluation"
                               items="${review.evaluations}">

                        <li>
                            <c:out value="${evaluation.metricLabel}"/>:
                            <c:out value="${evaluation.valueLabel}"/>
                        </li>

                    </c:forEach>

                </ul>

            </c:if>

            <!-- 자유 후기 -->

            <c:if test="${not empty review.content}">

                <p style="white-space:pre-wrap;
                          padding:5px 0;">
                    <c:out value="${review.content}"/>
                </p>

            </c:if>

        </div>

    </c:forEach>

</div>

<!-- ======================================= -->
<!-- 양육 경험에 따른 선택형 평가 표시 -->
<!-- ======================================= -->

<script>
(function () {

    var experienceSelect =
        document.getElementById('EXPERIENCE_PERIOD');

    if (!experienceSelect) {
        return;
    }

    function syncExperience() {

        var noExperience =
            experienceSelect.value === 'NO_EXPERIENCE';

        var fields =
            document.querySelectorAll('.experience-field');

        for (var i = 0; i < fields.length; i++) {

            fields[i].style.display =
                noExperience ? 'none' : '';

            var selects =
                fields[i].querySelectorAll('select');

            for (var j = 0; j < selects.length; j++) {
                selects[j].disabled = noExperience;
            }
        }
    }

    experienceSelect.addEventListener(
        'change',
        syncExperience
    );

    syncExperience();

})();
</script>

<!-- 리뷰 카드 아래의 여백을 흰색 콘텐츠 영역 안에 유지하여 푸터와 연결 -->
<div style="clear:both; height:18px; background:#fff;"></div>

<%@ include file="../common/IncludeBottom.jsp"%>
