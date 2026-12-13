<%@ page contentType="text/html; charset=UTF-8"
    pageEncoding="UTF-8"
    import="java.util.List,
            com.food.model.Coupon,
            com.food.util.CouponSecurity" %>

<%
    List<Coupon> coupons =
        (List<Coupon>) request.getAttribute("coupons");

    String token = CouponSecurity.escape(
        (String) request.getAttribute("couponToken")
    );
%>

<!DOCTYPE html>
<html lang="en">

<head>

    <meta charset="UTF-8">

    <meta name="viewport"
          content="width=device-width, initial-scale=1">

    <title>Royal Feast | Offers & Coupons</title>

    <link rel="stylesheet"
          href="${pageContext.request.contextPath}/assets/css/coupons.css">
          
          <link rel="stylesheet"
      href="${pageContext.request.contextPath}/assets/css/royal-navigation.css">

</head>

<body class="coupon-page rf-offers-page">

<header class="navbar rf-navbar rf-pointer">

    <a class="brand rf-brand"
       href="${pageContext.request.contextPath}/home">

        <span class="rf-crown">♛</span>

        <span class="rf-brand-text">

            <span class="rf-brand-name">
                ROYAL <strong>FEAST</strong>
            </span>

            <small>LUXURY DINING EXPERIENCE</small>

        </span>

    </a>

    <nav class="nav-links rf-nav-links"
         aria-label="Main navigation">

        <a href="${pageContext.request.contextPath}/home">
            Home
        </a>

        <a href="${pageContext.request.contextPath}/restaurants">
            Restaurants
        </a>

        <a href="${pageContext.request.contextPath}/menu">
            Menu
        </a>

        <a href="${pageContext.request.contextPath}/customer/dashboard">
            Dashboard
        </a>

        <a href="${pageContext.request.contextPath}/coupons"
           class="active"
           aria-current="page">

            ♛ Royal Offers

        </a>

    </nav>

    <div class="user-actions rf-user-actions">

        <a class="rf-cart-link"
           href="${pageContext.request.contextPath}/cart">
            Cart
        </a>

        <details class="rf-account">

            <summary>

                ♙ My Account

                <span class="rf-arrow">▾</span>

            </summary>

            <div class="rf-account-dropdown">

                <div class="rf-account-heading">

                    <small>YOUR ROYAL ACCOUNT</small>

                    <strong>Royal Feast Customer</strong>

                </div>

                <a href="${pageContext.request.contextPath}/profile">
                    ♙ My Profile
                </a>

                <a href="${pageContext.request.contextPath}/my-orders">
                    ▤ My Orders
                </a>

                <a href="${pageContext.request.contextPath}/favourites">
                    ♡ My Favourites
                </a>

                <a href="${pageContext.request.contextPath}/my-reviews">
                    ★ My Reviews
                </a>

                <a href="${pageContext.request.contextPath}/payment-history">
                    ₹ Payment History
                </a>

            </div>

        </details>

        <form method="post"
              action="${pageContext.request.contextPath}/logout">

            <button type="submit"
                    class="logout-btn rf-logout">

                Logout

            </button>

        </form>

    </div>

</header>

<main class="coupon-container">

    <!-- ==========================================
     CINEMATIC ROYAL OFFERS BANNER
=========================================== -->

<section class="rf-offers-banner rf-pointer">

    <div class="rf-offers-image"
         aria-hidden="true"></div>

    <div class="rf-offers-overlay"
         aria-hidden="true"></div>

    <div class="rf-offers-light"
         aria-hidden="true"></div>

    <span class="rf-offers-particle rf-offers-left"
          aria-hidden="true">✦</span>

    <span class="rf-offers-particle rf-offers-right"
          aria-hidden="true">✧</span>

    <div class="rf-offers-content">

        <span class="coupon-eyebrow">

            ✦ YOUR EXCLUSIVE ROYAL PRIVILEGES ✦

        </span>

        <div class="rf-offers-crown">

            ♛

        </div>

        <h1>Royal Offers <span>&amp; Rewards</span></h1>

        <p class="coupon-subtitle">

            Exceptional flavours. Extraordinary savings.
            Discover exclusive privileges on every royal feast.

        </p>

        <div class="rf-offers-divider">

            ───── ♛ ─────

        </div>

        <a class="coupon-outline"
           href="${pageContext.request.contextPath}/checkout">

            ← Back to Checkout

        </a>

    </div>

    <span class="rf-offers-caption">

        MORE TASTE · MORE SAVINGS · MORE ROYAL

    </span>

</section>


<!-- AVAILABLE OFFERS HEADING -->

<div class="rf-offers-heading">

    <div>

        <span class="coupon-eyebrow">

            CURATED EXCLUSIVELY FOR YOU

        </span>

        <h2>Discover Royal Savings</h2>

        <p>

            Choose an offer and make your next feast
            even more rewarding.

        </p>

    </div>

    <span class="rf-offers-count">

        <%= coupons == null ? 0 : coupons.size() %>
        Offers Listed

    </span>

</div>

    <div class="coupon-grid">

        <% if (coupons != null &&
               !coupons.isEmpty()) {

            for (Coupon coupon : coupons) {
        %>

        <article class="royal-coupon rf-pointer">

            <div class="coupon-symbol">♛</div>

            <span class="coupon-eyebrow">

                EXCLUSIVE ROYAL OFFER

            </span>

            <h2>

                <% if ("PERCENTAGE".equals(
                        coupon.getDiscountType())) { %>

                    <%= coupon.getDiscountValue()
                        .stripTrailingZeros()
                        .toPlainString() %>% OFF

                <% } else { %>

                    ₹<%= coupon.getDiscountValue()
                        .stripTrailingZeros()
                        .toPlainString() %> OFF

                <% } %>

            </h2>

            <p>

                <%= CouponSecurity.escape(
                    coupon.getDescription()
                ) %>

            </p>

            <div class="coupon-terms">

                <p>

                    Minimum order:
                    ₹<%= coupon.getMinimumOrderAmount() %>

                </p>

                <p>

                    Maximum savings:
                    ₹<%= coupon.getMaximumDiscount() %>

                </p>

                <p>

                    Valid until:
                    <%= coupon.getExpiryDate()
                        .toLocalDateTime()
                        .toLocalDate() %>

                </p>

                <% if (coupon.isFirstOrderOnly()) { %>

                    <span class="coupon-special">

                        First order exclusive

                    </span>

                <% } %>

            </div>

            <div class="rf-coupon-code-row">

    <div class="coupon-code">

        <%= CouponSecurity.escape(
            coupon.getCouponCode()
        ) %>

    </div>

    <button type="button"
            class="rf-copy-coupon"
            data-code="<%= CouponSecurity.escape(
                coupon.getCouponCode()
            ) %>"
            aria-label="Copy coupon code">

        Copy Code

    </button>

</div>

            <form
                action="${pageContext.request.contextPath}/coupon-action"
                method="post">

                <input type="hidden"
                       name="csrfToken"
                       value="<%= token %>">

                <input type="hidden"
                       name="action"
                       value="apply">

                <input type="hidden"
                       name="couponCode"
                       value="<%= CouponSecurity.escape(
                           coupon.getCouponCode()
                       ) %>">

                <button class="coupon-gold"
                        type="submit">

                    Apply Coupon →

                </button>

            </form>

        </article>

        <% }
           } else { %>

            <div class="coupon-empty rf-pointer">
            
            <div class="rf-empty-coupon-icon">

    ♛

</div>

                <h2>No Offers Available</h2>

                <p>

                    New royal offers will be available soon.

                </p>

            </div>

        <% } %>

    </div>

    <p class="coupon-footer-note">

        ✦ EXCEPTIONAL TASTE · EXCLUSIVE SAVINGS ✦

    </p>

</main>

<footer class="footer rf-footer rf-pointer">

    <div class="rf-footer-decoration rf-decoration-left"
         aria-hidden="true">✧</div>

    <div class="rf-footer-decoration rf-decoration-right"
         aria-hidden="true">✧</div>

    <div class="rf-footer-divider">

        <span></span>

        ♛

        <span></span>

    </div>

    <div class="rf-footer-grid">

        <!-- BRAND INFORMATION -->

        <div class="rf-footer-brand">

            <a class="rf-footer-logo"
               href="${pageContext.request.contextPath}/home">

                ♛ ROYAL <strong>FEAST</strong>

            </a>

            <span class="rf-footer-subtitle">

                LUXURY DINING EXPERIENCE

            </span>

            <p>

                Bringing elegance, taste and happiness
                to every dining experience.

            </p>

            <p>Every meal deserves a royal touch.</p>

        </div>


        <!-- EXPLORE -->

        <div class="rf-footer-column">

            <h3>Explore</h3>

            <a href="${pageContext.request.contextPath}/home">
                Home
            </a>

            <a href="${pageContext.request.contextPath}/restaurants">
                Restaurants
            </a>

            <a href="${pageContext.request.contextPath}/menu">
                Our Menu
            </a>

            <a href="${pageContext.request.contextPath}/cart">
                My Cart
            </a>

        </div>


        <!-- CUSTOMER ACCOUNT -->

        <div class="rf-footer-column">

            <h3>My Account</h3>

            <a href="${pageContext.request.contextPath}/profile">
                My Profile
            </a>

            <a href="${pageContext.request.contextPath}/my-orders">
                My Orders
            </a>

            <a href="${pageContext.request.contextPath}/favourites">
                My Favourites
            </a>

            <a href="${pageContext.request.contextPath}/my-reviews">
                My Reviews
            </a>

            <a href="${pageContext.request.contextPath}/payment-history">
                Payment History
            </a>

        </div>


        <!-- ROYAL SIGNATURE -->

        <div class="rf-footer-signature rf-pointer">

            <span class="rf-signature-icon">♛</span>

            <span class="rf-footer-subtitle">

                EXCLUSIVE ROYAL PRIVILEGES

            </span>

            <h3>More Taste. More Savings.</h3>

            <p>

                Your favourite flavours deserve
                extraordinary rewards.

            </p>

            <a class="rf-footer-offer"
               href="${pageContext.request.contextPath}/menu">

                Explore Royal Menu →

            </a>

        </div>

    </div>

    <div class="rf-footer-bottom">

        <p>

            &copy; <%= java.time.Year.now().getValue() %>
            Royal Feast. All Rights Reserved.

        </p>

        <span>

            Crafted for your royal cravings ✦

        </span>

    </div>

</footer>

<script src="${pageContext.request.contextPath}/assets/js/royal-pointer.js"></script>

<script>

    document.querySelectorAll(".rf-copy-coupon")
        .forEach(function (button) {

            button.addEventListener("click", async function () {

                const code = button.dataset.code;

                try {

                    await navigator.clipboard.writeText(code);

                    button.textContent = "✓ Copied!";

                    button.classList.add("copied");

                    setTimeout(function () {

                        button.textContent = "Copy Code";

                        button.classList.remove("copied");

                    }, 2000);

                } catch (error) {

                    button.textContent = "Copy manually";

                    setTimeout(function () {

                        button.textContent = "Copy Code";

                    }, 2000);

                }

            });

        });

</script>

</body>
</html>