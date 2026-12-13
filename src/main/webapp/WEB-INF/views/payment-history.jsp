<%@ page contentType="text/html; charset=UTF-8"
    pageEncoding="UTF-8"
    import="java.util.List,java.text.SimpleDateFormat,com.food.model.Payment" %>

<%!
    String esc(String value) {

        return value == null ? "" :

            value.replace("&", "&amp;")
                 .replace("<", "&lt;")
                 .replace(">", "&gt;")
                 .replace("\"", "&quot;")
                 .replace("'", "&#39;");
    }
%>

<%
    List<Payment> payments =
        (List<Payment>)
        request.getAttribute("payments");

    if (payments == null) {

        response.sendRedirect(
            request.getContextPath() + "/profile"
        );

        return;
    }

    int successCount = 0;
    int failedCount = 0;

    for (Payment payment : payments) {

        if ("SUCCESS".equals(
                payment.getPaymentStatus())) {

            successCount++;

        } else {

            failedCount++;
        }
    }

    SimpleDateFormat dateFormat =
        new SimpleDateFormat(
            "dd MMM yyyy, hh:mm a"
        );
%>

<!DOCTYPE html>
<html lang="en">

<head>

    <meta charset="UTF-8">

    <meta name="viewport"
          content="width=device-width, initial-scale=1.0">

    <title>Royal Feast | Payment History</title>

    <link rel="stylesheet"
          href="${pageContext.request.contextPath}/assets/css/payment.css">
          <link rel="stylesheet"
      href="${pageContext.request.contextPath}/assets/css/royal-navigation.css">

</head>

<body class="rf-payment-page rf-payment-history">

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
     ROYAL PAYMENT HISTORY BANNER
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

            ✦ YOUR ROYAL TRANSACTIONS ✦

        </span>

        <div class="rf-payment-crown">

            ▤

        </div>

        <h1>Royal <span>Payment History</span></h1>

        <p>

            Every transaction tells a royal story.
            Explore your simulated payment journey.

        </p>

        <div class="rf-payment-divider">

            ───── ♛ ─────

        </div>

        <a class="outline-button"
           href="${pageContext.request.contextPath}/profile">

            ← Back to My Profile

        </a>

    </div>

    <span class="rf-payment-caption">

        YOUR TRANSACTIONS · YOUR ROYAL EXPERIENCE

    </span>

</section>

<div class="payment-stats">

    <!-- TOTAL TRANSACTIONS -->

    <div class="stat-card rf-pointer">

        <div class="rf-stat-icon">▤</div>

        <span>Total Transactions</span>

        <strong>
            <%= payments.size() %>
        </strong>

    </div>


    <!-- SUCCESSFUL PAYMENTS -->

    <div class="stat-card rf-pointer">

        <div class="rf-stat-icon rf-stat-success">✓</div>

        <span>Successful Payments</span>

        <strong class="free-text">
            <%= successCount %>
        </strong>

    </div>


    <!-- FAILED PAYMENTS -->

    <div class="stat-card rf-pointer">

        <div class="rf-stat-icon rf-stat-failed">✕</div>

        <span>Failed Payments</span>

        <strong class="failed-text">
            <%= failedCount %>
        </strong>

    </div>

</div>
<section class="history-card rf-pointer">

        <h2>Your Royal Transactions</h2>

        <% if (payments.isEmpty()) { %>

            <div class="empty-history rf-pointer">

                <span>▤</span>

                <h2>No Payment Transactions</h2>

                <p>
                    Your simulated online payments
                    will appear here.
                </p>

                <a class="gold-button"
                   href="${pageContext.request.contextPath}/menu">

                    Explore Menu →

                </a>

            </div>

        <% } else { %>

            <div class="table-wrapper">

                <table class="payment-table">

                    <thead>

                        <tr>

                            <th>Transaction</th>
                            <th>Order</th>
                            <th>Method</th>
                            <th>Amount</th>
                            <th>Status</th>
                            <th>Details</th>

                        </tr>

                    </thead>

                    <tbody>

                    <% for (Payment p : payments) {

                        boolean success =
                            "SUCCESS".equals(
                                p.getPaymentStatus()
                            );

                    %>

                        <tr>

                            <td>

                                <strong class="transaction-id">

                                    <%= esc(p.getTransactionId()) %>

                                </strong>

                                <small>

                                    <%= p.getPaymentDate() == null
                                        ? "Not available"
                                        : dateFormat.format(
                                            p.getPaymentDate()
                                        ) %>

                                </small>

                            </td>

                            <td>

                                <%= p.getOrderId() == null
                                    ? "No order"
                                    : String.format(
                                        "#RF-%04d",
                                        p.getOrderId()
                                    ) %>

                            </td>

                            <td>

                                <%= esc(
                                    p.getPaymentMethod()
                                ).replace("_", " ") %>

                            </td>

                            <td class="amount-cell">

                                ₹<%= p.getAmount() %>

                            </td>

                            <td>

                                <span class="status-pill <%= success
                                    ? "status-success"
                                    : "status-failed" %>">

                                    <%= success
                                        ? "✓ SUCCESS"
                                        : "✕ FAILED" %>

                                </span>

                            </td>

                            <td>

                                <% if (p.getOrderId() != null) { %>

                                    <a class="history-link"
                                       href="${pageContext.request.contextPath}/order-details?orderId=<%= p.getOrderId() %>">

                                        View Order →

                                    </a>

                                <% } else { %>

                                    <small>

                                        <%= esc(
                                            p.getFailureReason()
                                        ) %>

                                    </small>

                                <% } %>

                            </td>

                        </tr>

                    <% } %>

                    </tbody>

                </table>

            </div>

        <% } %>

    </section>

    <p class="secure-text">

        ✦ ALL PAYMENTS SHOWN ARE SIMULATED ✦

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