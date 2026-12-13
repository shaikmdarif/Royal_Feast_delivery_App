<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"
    import="java.math.BigDecimal,java.math.RoundingMode,com.food.model.PaymentRequest,com.food.model.Payment" %>
<%!
    String esc(String value) {
        return value == null ? "" : value.replace("&", "&amp;")
            .replace("<", "&lt;").replace(">", "&gt;")
            .replace("\"", "&quot;").replace("'", "&#39;");
    }
    String money(BigDecimal value) {
        return value.setScale(2, RoundingMode.HALF_UP).toPlainString();
    }
%>
<%
    PaymentRequest data = (PaymentRequest) request.getAttribute("paymentRequest");
    String csrfToken = (String) request.getAttribute("csrfToken");
    String attemptToken = (String) request.getAttribute("attemptToken");
    if (data == null || data.getSubtotal() == null || data.getDiscountAmount() == null
        || data.getPayableAmount() == null || csrfToken == null || attemptToken == null
        || data.getSubtotal().signum() <= 0 || data.getDiscountAmount().signum() < 0
        || data.getPayableAmount().signum() < 0
        || data.getSubtotal().subtract(data.getDiscountAmount()).compareTo(data.getPayableAmount()) != 0) {
        response.sendRedirect(request.getContextPath() + "/checkout");
        return;
    }
    Payment failedPayment = (Payment) request.getAttribute("failedPayment");
    String paymentError = (String) request.getAttribute("paymentError");
    boolean hasCoupon = data.hasCoupon() && data.hasDiscount();
%>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Royal Feast | Royal Payment</title>
    <link rel="stylesheet" href="${pageContext.request.contextPath}/assets/css/payment.css">
    <link rel="stylesheet"
      href="${pageContext.request.contextPath}/assets/css/royal-navigation.css">
</head>
<body class="rf-payment-page rf-mock-payment">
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

        <a href="${pageContext.request.contextPath}/payment-history"
           class="active">

            ₹ Payments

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

                <a href="${pageContext.request.contextPath}/coupons">
                    ♛ Royal Offers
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
<main class="payment-container">
    <!-- ==========================================
     ROYAL PAYMENT BANNER
=========================================== -->

<section class="payment-heading rf-payment-banner rf-pointer">

    <div class="rf-payment-banner-image"
         aria-hidden="true"></div>

    <div class="rf-payment-overlay"
         aria-hidden="true"></div>

    <div class="rf-payment-light"
         aria-hidden="true"></div>

    <span class="rf-payment-particle rf-payment-left"
          aria-hidden="true">✦</span>

    <span class="rf-payment-particle rf-payment-right"
          aria-hidden="true">✧</span>

    <div class="rf-payment-banner-content">

        <span class="eyebrow">

            ✦ THE FINAL ROYAL TOUCH ✦

        </span>

        <div class="rf-payment-crown">

            ₹

        </div>

        <h1>Royal <span>Payment Gateway</span></h1>

        <p>

            Complete your royal feast with a seamless
            payment experience.

        </p>

        <div class="rf-payment-divider">

            ───── ♛ ─────

        </div>

        <a class="outline-button"
           href="${pageContext.request.contextPath}/checkout">

            ← Back to Checkout

        </a>

    </div>

    <span class="rf-payment-caption">

        ROYAL EXPERIENCE · SIMULATED PAYMENT

    </span>

</section>
    <div class="demo-notice rf-pointer">
        <span>ⓘ</span>
        <div>
            <strong>Demonstration Mode</strong>
            <p>This is a simulated payment gateway. No real money will be transferred. Do not enter any banking credentials.</p>
        </div>
    </div>
    <% if (paymentError != null) { %>
        <div class="payment-alert" role="alert">
            <strong>Unable to Process Payment</strong>
            <p><%= esc(paymentError) %></p>
        </div>
    <% } %>
    <% if (failedPayment != null) { %>
        <div class="payment-alert" role="alert">
            <span class="failure-icon">✕</span>
            <h2>Payment Failed</h2>
            <p>Your simulated payment was unsuccessful. No money has been deducted.</p>
            <p>Transaction: <%= esc(failedPayment.getTransactionId()) %></p>
            <p>Your cart is safe. Please try again.</p>
        </div>
    <% } %>
    <form class="payment-layout" action="${pageContext.request.contextPath}/mock-payment" method="post">
        <input type="hidden" name="csrfToken" value="<%= esc(csrfToken) %>">
        <input type="hidden" name="attemptToken" value="<%= esc(attemptToken) %>">
        <section class="payment-card rf-pointer">
            <span class="eyebrow">01 — YOUR PREFERRED METHOD</span>
            <h2>Select Payment Method</h2>
            <label class="payment-option rf-pointer">
                <input type="radio" name="paymentMethod" value="UPI" required checked>
                <span class="method-icon">▣</span>
                <span class="method-content">
                    <strong>UPI Payment</strong>
                    <small>Google Pay · PhonePe · Paytm</small>
                    <span class="method-note">Simulated UPI transaction</span>
                </span>
            </label>
            <label class="payment-option rf-pointer">
                <input type="radio" name="paymentMethod" value="CARD" required>
                <span class="method-icon">▤</span>
                <span class="method-content">
                    <strong>Debit / Credit Card</strong>
                    <small>Visa · Mastercard · RuPay</small>
                    <span class="method-note">No real card details required</span>
                </span>
            </label>
            <label class="payment-option rf-pointer">
                <input type="radio" name="paymentMethod" value="NET_BANKING" required>
                <span class="method-icon">▥</span>
                <span class="method-content">
                    <strong>Net Banking</strong>
                    <small>Simulated bank transaction</small>
                    <span class="method-note">No bank login required</span>
                </span>
            </label>
            <div class="security-note">♛ Your payment is a demonstration. No card numbers, CVV, UPI PINs or bank passwords are collected.</div>
        </section>
        <aside class="payment-summary rf-pointer">
            <span class="eyebrow">✦ ROYAL TRANSACTION</span>
            <h2>Payment Summary</h2>
            <div class="summary-divider"></div>
            <div class="summary-row">
                <span>Receiver</span><strong><%= esc(data.getReceiverName()) %></strong>
            </div>
            <div class="summary-row">
                <span>Subtotal</span><strong>₹<%= money(data.getSubtotal()) %></strong>
            </div>
            <div class="summary-row">
                <span>Delivery Fee</span><strong class="free-text">FREE</strong>
            </div>
            <% if (hasCoupon) { %>
                <div class="applied-coupon-card">
                    <span aria-hidden="true">♛</span>
                    <div><strong><%= esc(data.getCouponCode()) %></strong><small>Royal coupon applied</small></div>
                </div>
            <% } %>
            <div class="summary-row coupon-discount-row">
                <span>Coupon Discount</span><strong>− ₹<%= money(data.getDiscountAmount()) %></strong>
            </div>
            <div class="total-row">
                <span>Amount Payable</span><strong>₹<%= money(data.getPayableAmount()) %></strong>
            </div>
            <% if (hasCoupon) { %>
                <div class="payment-savings">✦ You saved ₹<%= money(data.getDiscountAmount()) %> on your royal feast!</div>
            <% } %>
            <button type="submit" name="outcome" value="SUCCESS" class="gold-button">Simulate Successful Payment →</button>
            <button type="submit" name="outcome" value="FAILED" class="failure-button">Simulate Failed Payment</button>
            <a class="history-link" href="${pageContext.request.contextPath}/payment-history">View Payment History →</a>
            <p class="secure-text">✦ DEMO MODE · NO REAL MONEY ✦</p>
        </aside>
    </form>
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

                YOUR ROYAL PRIVILEGES

            </span>

            <h3>More Taste. More Savings.</h3>

            <p>

                Enjoy extraordinary flavours
                with exclusive royal offers.

            </p>

            <a class="rf-footer-offer"
               href="${pageContext.request.contextPath}/coupons">

                Explore Royal Offers →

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
</body>
</html>
