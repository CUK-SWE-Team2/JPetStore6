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

<div id="BackLink"><a href="${pageContext.request.contextPath}/catalog">Return to Main Menu</a></div>

    <div id="Catalog">Please confirm the information below and then press continue...

        <table>
            <tr>
                <th align="center" colspan="2">
                    <font size="4"><b>Order</b></font>
                    <br />
                    <font size="3"><b>${order.formattedOrderDate}</b></font>
                </th>
            </tr>

            <tr>
                <th colspan="2">Billing Address</th>
            </tr>
            <tr>
                <td>First name:</td>
                <td><c:out value="${order.billToFirstName}" /></td>
            </tr>
            <tr>
                <td>Last name:</td>
                <td><c:out value="${order.billToLastName}" /></td>
            </tr>
            <tr>
                <td>Address 1:</td>
                <td><c:out value="${order.billAddress1}" /></td>
            </tr>
            <tr>
                <td>Address 2:</td>
                <td><c:out value="${order.billAddress2}" /></td>
            </tr>
            <tr>
                <td>City:</td>
                <td><c:out value="${order.billCity}" /></td>
            </tr>
            <tr>
                <td>State:</td>
                <td><c:out value="${order.billState}" /></td>
            </tr>
            <tr>
                <td>Zip:</td>
                <td><c:out value="${order.billZip}" /></td>
            </tr>
            <tr>
                <td>Country:</td>
                <td><c:out value="${order.billCountry}" /></td>
            </tr>
            <tr>
                <th colspan="2">Shipping Address</th>
            </tr>
            <tr>
                <td>First name:</td>
                <td><c:out value="${order.shipToFirstName}" /></td>
            </tr>
            <tr>
                <td>Last name:</td>
                <td><c:out value="${order.shipToLastName}" /></td>
            </tr>
            <tr>
                <td>Address 1:</td>
                <td><c:out value="${order.shipAddress1}" /></td>
            </tr>
            <tr>
                <td>Address 2:</td>
                <td><c:out value="${order.shipAddress2}" /></td>
            </tr>
            <tr>
                <td>City:</td>
                <td><c:out value="${order.shipCity}" /></td>
            </tr>
            <tr>
                <td>State:</td>
                <td><c:out value="${order.shipState}" /></td>
            </tr>
            <tr>
                <td>Zip:</td>
                <td><c:out value="${order.shipZip}" /></td>
            </tr>
            <tr>
                <td>Country:</td>
                <td><c:out value="${order.shipCountry}" /></td>
            </tr>

        </table>

        <form id="purchaseConfirmation" method="post" action="${pageContext.request.contextPath}/order/new" accept-charset="UTF-8">
            <input type="hidden" name="confirmed" value="true" />
            <input type="hidden" name="purchaseToken" value="<c:out value='${sessionScope.purchaseToken}' />" />
            <section class="purchase-awareness" aria-labelledby="responsibilityTitle" lang="ko">
                <span class="eyebrow">새로운 가족을 맞이하기 전</span>
                <h2 id="responsibilityTitle">반려동물은 평생 함께할 가족입니다.</h2>
                <p>반려동물은 단순한 상품이 아닌, 평생 책임져야 할 생명입니다.
                    충분한 돌봄 시간과 경제적 여건, 생활환경을 고려해 주세요.
                    한 번의 선택이 한 생명의 평생을 결정할 수 있습니다.</p>
                <ul>
                    <li><strong>평생의 책임</strong> — 동물의 종류와 건강에 따라 양육 기간이 다릅니다. 상세정보의 수명과 특성을 확인하고 노년기까지 함께할 계획을 세워 주세요.</li>
                    <li><strong>지속적인 비용</strong> — 식비, 생활용품, 정기 진료와 예상치 못한 의료비를 준비해 주세요.</li>
                    <li><strong>매일의 시간</strong> — 먹이, 청결, 교감과 종에 맞는 활동을 매일 돌볼 수 있는지 생각해 주세요.</li>
                    <li><strong>생활환경과 건강관리</strong> — 안전한 공간, 적정 온도와 위생, 함께 사는 가족의 동의와 돌봄 계획이 필요합니다.</li>
                    <li><strong>유기·파양 예방</strong> — 이사, 여행, 생활 변화에도 돌봄을 이어갈 준비가 되었나요? 어려움이 생기면 전문가와 상담하고 책임 있는 해결 방법을 찾아 주세요.</li>
                </ul>
                <label class="responsibility-check" for="responsibilityAccepted">
                    <input id="responsibilityAccepted" type="checkbox" name="responsibilityAccepted" value="true" required />
                    위 안내를 읽었으며, 평생 책임 있는 양육을 할 준비가 되었는지 충분히 생각했습니다.
                </label>
                <p class="muted">아직 준비가 필요하다면 취소해도 괜찮습니다. 취소하면 주문은 생성되지 않으며 장바구니는 유지됩니다.</p>
            </section>
            <input type="submit" class="Button" value="Confirm" />
            <button type="submit" class="secondary" formnovalidate formaction="${pageContext.request.contextPath}/order/cancel">취소하고 장바구니로</button>
            <p id="purchaseStatus" role="status" aria-live="polite"></p>
        </form>
    </div>

<%@ include file="../common/IncludeBottom.jsp"%>
