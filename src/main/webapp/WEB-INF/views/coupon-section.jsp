<%@ page contentType="text/html; charset=UTF-8"
    pageEncoding="UTF-8"
    import="com.food.model.CouponResult,
            com.food.util.CouponSecurity" %>

<%
    CouponResult couponResult =
        (CouponResult) request.getAttribute("couponResult");

    String couponToken =
        CouponSecurity.escape(
            (String) request.getAttribute("couponToken")
        );

    String couponSuccess =
        (String) session.getAttribute("couponSuccess");

    String couponError =
        (String) session.getAttribute("couponError");

    session.removeAttribute("couponSuccess");
    session.removeAttribute("couponError");
%>

<section class="rf-coupon-section rf-pointer">

    <span class="coupon-eyebrow">

        ✦ YOUR EXCLUSIVE ROYAL SAVINGS

    </span>

    <h3>Offers & Discounts</h3>

    <% if (couponSuccess != null) { %>

        <div class="rf-coupon-success" role="status">

            ✓ <%= CouponSecurity.escape(couponSuccess) %>

        </div>

    <% } %>

    <% if (couponError != null) { %>

        <div class="rf-coupon-error" role="alert">

            <%= CouponSecurity.escape(couponError) %>

        </div>

    <% } %>


    <% if (couponResult != null &&
           couponResult.isValid()) { %>

        <div class="rf-applied-coupon">

            <strong>

                ✓ <%= CouponSecurity.escape(
                    couponResult.getCoupon().getCouponCode()
                ) %>

            </strong>

            <form
                action="${pageContext.request.contextPath}/coupon-action"
                method="post">

                <input type="hidden"
                       name="csrfToken"
                       value="<%= couponToken %>">

                <input type="hidden"
                       name="action"
                       value="remove">

                <button type="submit"
                        class="rf-remove-coupon">

                    × Remove

                </button>

            </form>

        </div>

        <div class="rf-coupon-savings">

            You saved ₹<%= couponResult.getDiscount() %>
            on your royal feast!

        </div>

    <% } else { %>

        <form
            action="${pageContext.request.contextPath}/coupon-action"
            method="post"
            class="rf-coupon-form">

            <input type="hidden"
                   name="csrfToken"
                   value="<%= couponToken %>">

            <input type="hidden"
                   name="action"
                   value="apply">

            <input type="text"
                   name="couponCode"
                   class="rf-coupon-input"
                   placeholder="Enter coupon code"
                   aria-label="Coupon code"
                   maxlength="30"
                   required>

            <button type="submit"
                    class="coupon-gold">

                Apply Coupon

            </button>

        </form>

    <% } %>

    <a class="rf-coupon-link"
       href="${pageContext.request.contextPath}/coupons">

        ♛ Explore Available Offers →

    </a>

</section>