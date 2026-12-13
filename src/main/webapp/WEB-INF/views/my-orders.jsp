<%@ page contentType="text/html; charset=UTF-8"
    pageEncoding="UTF-8"
    import="java.util.*,java.text.SimpleDateFormat,com.food.model.*,java.math.BigDecimal,java.math.RoundingMode" %>
<%!
    String money(BigDecimal value) {
        return value == null ? "Not available"
            : value.setScale(2, RoundingMode.HALF_UP).toPlainString();
    }

    String esc(String value) {
        return value == null ? "" :
            value.replace("&", "&amp;")
                 .replace("<", "&lt;")
                 .replace(">", "&gt;")
                 .replace("\"", "&quot;")
                 .replace("'", "&#39;");
    }
    String statusLabel(String status) {
        if ("PENDING".equals(status))
            return "Order Received";
        if ("CONFIRMED".equals(status))
            return "Confirmed";
        if ("PREPARING".equals(status))
            return "Preparing";
        if ("OUT_FOR_DELIVERY".equals(status))
            return "Out for Delivery";
        if ("DELIVERED".equals(status))
            return "Delivered";
        if ("CANCELLED".equals(status))
            return "Cancelled";
        return "Status Unavailable";
    }
    String statusClass(String status) {
        if ("DELIVERED".equals(status))
            return "delivered";
        if ("CANCELLED".equals(status))
            return "cancelled";
        if ("OUT_FOR_DELIVERY".equals(status))
            return "dispatch";
        if ("PREPARING".equals(status))
            return "preparing";
        return "pending";
    }
%>
<%
    List<OrderHistory> orders =
        (List<OrderHistory>)
            request.getAttribute("orders");
    if (orders == null) {
        orders = Collections.emptyList();
    }
    String selectedFilter =
        (String) request.getAttribute(
            "selectedFilter"
        );
    SimpleDateFormat dateFormat =
        new SimpleDateFormat(
            "dd MMM yyyy, hh:mm a",
            Locale.ENGLISH
        );
    String[] filters = {
        "ALL",
        "ACTIVE",
        "DELIVERED",
        "CANCELLED"
    };
    String[] filterLabels = {
        "All Orders",
        "Active Orders",
        "Delivered",
        "Cancelled"
    };
%>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport"
          content="width=device-width, initial-scale=1.0">
    <title>Royal Feast | My Orders</title>
    <link rel="stylesheet"
          href="${pageContext.request.contextPath}/assets/css/my-orders.css">
    <link rel="stylesheet" href="${pageContext.request.contextPath}/assets/css/order-coupons.css">
    <link rel="stylesheet"
      href="${pageContext.request.contextPath}/assets/css/royal-navigation.css">
</head>
<body class="rf-orders-page">
    <!-- NAVIGATION BAR -->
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

        <a href="${pageContext.request.contextPath}/my-orders"
           class="active">
            ▤ My Orders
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

                <a href="${pageContext.request.contextPath}/favourites">
                    ♡ My Favourites
                </a>

                <a href="${pageContext.request.contextPath}/my-orders">
                    ▤ My Orders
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
    <main class="orders-container">
        <!-- PAGE HEADING -->
        <section class="page-heading rf-orders-banner rf-pointer">

    <div class="rf-order-banner-image"
         aria-hidden="true"></div>

    <div class="rf-order-banner-overlay"
         aria-hidden="true"></div>

    <div class="rf-order-banner-light"
         aria-hidden="true"></div>

    <span class="rf-order-particle rf-particle-left"
          aria-hidden="true">✦</span>

    <span class="rf-order-particle rf-particle-right"
          aria-hidden="true">✧</span>

    <div class="rf-order-hero-icon">
        ♛
    </div>
            <span class="eyebrow">
                ✦ YOUR ROYAL JOURNEY ✦
            </span>
            <h1>My Royal <span>Orders</span></h1>
            <%
    String cancelSuccess = (String)
        session.getAttribute("orderCancelSuccess");
    String cancelError = (String)
        session.getAttribute("orderCancelError");
    session.removeAttribute("orderCancelSuccess");
    session.removeAttribute("orderCancelError");
%>
<% if (cancelSuccess != null) { %>
    <div class="order-alert-success">
        ✓ <%= esc(cancelSuccess) %>
    </div>
<% } %>
<% if (cancelError != null) { %>
    <div class="order-alert-error">
        ✕ <%= esc(cancelError) %>
    </div>
<% } %>
            <p>
    Every order tells a delicious story.
    Relive your favourite moments and track
    your next royal feast.
</p>

<div class="rf-order-banner-divider">
    ───── ♛ ─────
</div>

<a class="rf-order-banner-button"
   href="${pageContext.request.contextPath}/menu">

    Explore Royal Menu →

</a>
        </section>
        <!-- ORDER STATISTICS -->
        <section class="stats-grid">
            <div class="stat-card rf-pointer">
                <span class="stat-icon">▤</span>
                <div>
                    <span>Total Orders</span>
                    <strong>${totalOrders}</strong>
                </div>
            </div>
            <div class="stat-card rf-pointer">
                <span class="stat-icon">◷</span>
                <div>
                    <span>Active Orders</span>
                    <strong>${activeCount}</strong>
                </div>
            </div>
            <div class="stat-card">
                <span class="stat-icon">✓</span>
                <div>
                    <span>Delivered</span>
                    <strong>${deliveredCount}</strong>
                </div>
            </div>
            <div class="stat-card">
                <span class="stat-icon">✕</span>
                <div>
                    <span>Cancelled</span>
                    <strong>${cancelledCount}</strong>
                </div>
            </div>
        </section>
        <!-- ORDER FILTERS -->
        <nav class="filter-bar"
             aria-label="Filter orders">
            <% for (int i = 0;
                    i < filters.length;
                    i++) { %>
                <a class="filter-link
                    <%= filters[i].equals(selectedFilter)
                        ? "selected" : "" %>"
                   href="${pageContext.request.contextPath}/my-orders?filter=<%= filters[i] %>"
                   <% if (filters[i].equals(selectedFilter)) { %>
                       aria-current="page"
                   <% } %>>
                    <%= filterLabels[i] %>
                </a>
            <% } %>
        </nav>
        <!-- EMPTY ORDER HISTORY -->

<% if (orders.isEmpty()) { %>

    <section class="empty-orders rf-pointer">

        <div class="empty-icon">
            ♛
        </div>

        <span class="eyebrow">
            ✦ A NEW ROYAL JOURNEY ✦
        </span>

        <h2>No Orders Found</h2>

        <p>

            <% if ("ALL".equals(selectedFilter)) { %>

                Your royal dining journey
                is waiting to begin.
                Explore our delicious menu
                and place your first order.

            <% } else { %>

                There are no orders matching
                the selected filter.

            <% } %>

        </p>

        <a class="gold-button"
           href="${pageContext.request.contextPath}/home">

            Explore Royal Feast →

        </a>

    </section>

<% } else { %>
            <!-- ORDERS LIST -->
            <div class="orders-heading">
                <h2>Your Royal Selections</h2>
                <span>
                    <%= orders.size() %> order(s)
                </span>
            </div>
            <section class="orders-list">
                <% for (OrderHistory history : orders) {
                    Order order = history.getOrder();
                    String status = order.getStatus();
                    boolean finished =
                        "DELIVERED".equals(status) ||
                        "CANCELLED".equals(status);
                    String formattedId =
                        String.format(
                            "RF-%04d",
                            order.getOrderId()
                        );
                %>
                    <article class="order-card rf-pointer">
                        <!-- ORDER HEADER -->
                        <div class="order-header">
                            <div class="order-identity">
                                <span class="eyebrow">
                                    ✦ ROYAL ORDER
                                </span>
                                <h2>
                                    #<%= formattedId %>
                                </h2>
                                <p class="restaurant-name">
                                    ♜ <%= esc(
                                        history.getRestaurantName()
                                    ) %>
                                </p>
                                <p class="order-date">
                                    <%= order.getOrderDate() == null
                                        ? "Date unavailable"
                                        : dateFormat.format(
                                            order.getOrderDate()
                                        ) %>
                                </p>
                            </div>
                            <!-- STATUS BADGE -->
                            <span class="status-badge
                                <%= statusClass(status) %>">
                                <span class="status-dot"></span>
                                <%= statusLabel(status) %>
                            </span>
                        </div>
                        <!-- FOOD ITEMS -->
                        <div class="order-items">
                            <% for (OrderHistoryItem item :
                                    history.getItems()) { %>
                                <div class="food-item">
                                    <% if (item.getImagePath() != null &&
                                           !item.getImagePath().trim().isEmpty()) { %>
                                        <img class="food-image"
                                             src="${pageContext.request.contextPath}/<%= esc(item.getImagePath()) %>"
                                             alt="<%= esc(item.getItemName()) %>"
                                             loading="lazy">
                                    <% } else { %>
                                        <div class="food-placeholder">
                                            ♛
                                        </div>
                                    <% } %>
                                    <div class="food-info">
                                        <h3>
                                            <%= esc(
                                                item.getItemName()
                                            ) %>
                                        </h3>
                                        <p>
                                            Quantity:
                                            <%= item.getQuantity() %>
                                        </p>
                                    </div>
                                    <strong class="item-price">
                                        ₹<%= money(item.getItemTotal()) %>
                                    </strong>
                                </div>
                            <% } %>
                        </div>
                        <!-- SAVED COUPON INFORMATION -->
                        <% if (order.getDiscountAmount() != null &&
                               order.getDiscountAmount().signum() > 0) { %>
                            <div class="rf-history-coupon">
                                <div class="rf-history-line">
                                    <span>Applied Coupon</span>
                                    <strong class="rf-history-coupon-code"><%= esc(order.getCouponCode()) %></strong>
                                </div>
                                <div class="rf-history-line">
                                    <span>Original Subtotal</span>
                                    <strong>₹<%= money(order.getSubtotal()) %></strong>
                                </div>
                                <div class="rf-history-line">
                                    <span>Coupon Discount</span>
                                    <strong class="rf-history-discount">− ₹<%= money(order.getDiscountAmount()) %></strong>
                                </div>
                                <% if (!"CANCELLED".equals(status)) { %>
                                    <div class="rf-history-savings">✦ You saved ₹<%= money(order.getDiscountAmount()) %></div>
                                <% } %>
                            </div>
                        <% } %>

                        <!-- ORDER SUMMARY -->
                        <div class="order-summary">
                            <div class="summary-info">
                                <span>Payment Method</span>
                                <strong>
                                    <%= "COD".equals(
                                            order.getPaymentMethod()
                                        )
                                        ? "Cash on Delivery"
                                        : "Online Payment" %>
                                </strong>
                                <small>
                                    <%= history.getTotalQuantity() %>
                                    item(s)
                                </small>
                            </div>
                            <div class="summary-total">
                                <span>Total Amount</span>
                                <strong>
                                    ₹<%= money(order.getTotalAmount()) %>
                                </strong>
                            </div>
                        </div>
                        <!-- =====================================
     ORDER ACTIONS
\====================================== -->
<div class="order-actions">
    <!-- VIEW ORDER DETAILS / TRACK ORDER -->
    <a class="gold-button"
       href="${pageContext.request.contextPath}/order-details?orderId=<%= order.getOrderId() %>">
        <%= finished
            ? "View Order Details"
            : "Track Order" %> →
    </a>
</div>
<!-- =====================================
     REORDER AND REVIEW BUTTONS
     ONLY FOR DELIVERED ORDERS
\====================================== -->
<% if ("DELIVERED".equals(status)) { %>
    <!-- ORDER AGAIN -->
    <a class="reorder-button"
       href="${pageContext.request.contextPath}/reorder?orderId=<%= order.getOrderId() %>">
        ↻ Order Again
    </a>
    <!-- RATE AND REVIEW ORDER -->
    <a class="rate-order-button"
       href="${pageContext.request.contextPath}/review?orderId=<%= order.getOrderId() %>">
        ★ Rate &amp; Review Order →
    </a>
<% } %>
<!-- =====================================
     CANCEL ORDER
     ONLY FOR PENDING AND CONFIRMED
\====================================== -->
<% if ("PENDING".equals(status) ||
       "CONFIRMED".equals(status)) { %>
    <a class="cancel-order-link"
       href="${pageContext.request.contextPath}/cancel-order?orderId=<%= order.getOrderId() %>">
        ✕ Cancel Order
    </a>
<% } %>
                    </article>
                <% } %>
            </section>
        <% } %>
    </main>
    <!-- FOOTER -->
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

            <p>
                Every order tells a royal story.
            </p>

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

        <!-- ACCOUNT LINKS -->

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

        <!-- ROYAL OFFERS -->

        <div class="rf-footer-signature rf-pointer">

            <span class="rf-signature-icon">♛</span>

            <span class="rf-footer-subtitle">

                YOUR NEXT ROYAL FEAST

            </span>

            <h3>Another Royal Experience.</h3>

            <p>

                Discover exclusive savings
                on your next delicious order.

            </p>

            <a class="rf-footer-offer"
               href="${pageContext.request.contextPath}/coupons">

                Explore Royal Offers →

            </a>

        </div>

    </div>

    <div class="rf-footer-bottom">

        <p>© 2026 Royal Feast. All Rights Reserved.</p>

        <span>Crafted for your royal cravings ✦</span>

    </div>

</footer>

<script src="${pageContext.request.contextPath}/assets/js/royal-pointer.js"></script>
</body>
</html>
