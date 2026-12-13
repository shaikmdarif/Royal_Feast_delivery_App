<%@ page contentType="text/html; charset=UTF-8"
    pageEncoding="UTF-8"
    import="com.food.model.*,java.math.BigDecimal,java.math.RoundingMode" %>
<%!
    String money(BigDecimal value) {
        return value == null ? "Not available"
            : value.setScale(2, RoundingMode.HALF_UP).toPlainString();
    }

    // Prevent HTML injection
    String esc(String value) {
        return value == null ? "" :
            value.replace("&", "&amp;")
                 .replace("<", "&lt;")
                 .replace(">", "&gt;")
                 .replace("\"", "&quot;")
                 .replace("'", "&#39;");
    }
    String displayValue(String value) {
        return value == null || value.trim().isEmpty()
            ? "Not provided"
            : esc(value);
    }
%>
<%
    Order order =
        (Order) request.getAttribute("order");
Payment orderPayment =
(Payment)
request.getAttribute("orderPayment");
    if (order == null) {
        response.sendRedirect(
            request.getContextPath() + "/home"
        );
        return;
    }
    String currentStatus = order.getStatus();
    boolean isCancelled =
        "CANCELLED".equals(currentStatus);
    boolean isDelivered =
        "DELIVERED".equals(currentStatus);
    boolean historyView =
        Boolean.TRUE.equals(
            request.getAttribute("historyView")
        );
    String paymentLabel =
        "COD".equals(order.getPaymentMethod())
        ? "Cash on Delivery"
        : "ONLINE".equals(order.getPaymentMethod())
            ? "Online Payment"
            : "Not available";
    String formattedOrderId =
        String.format("RF-%04d", order.getOrderId());
    OrderHistory history =
        (OrderHistory)
            request.getAttribute("orderHistory");
    // ==========================================
    // ORDER TRACKING SYSTEM LOGIC
    // ==========================================
    String[] trackingStatuses = {
        "PENDING",
        "CONFIRMED",
        "PREPARING",
        "OUT_FOR_DELIVERY",
        "DELIVERED"
    };
    String[] trackingTitles = {
        "Order Received",
        "Order Confirmed",
        "Preparing Your Food",
        "Out for Delivery",
        "Successfully Delivered"
    };
    String[] trackingDescriptions = {
        "Your order has been received successfully.",
        "The restaurant has confirmed your order.",
        "Our chefs are preparing your delicious food.",
        "Your food is on its way to your doorstep.",
        "Your royal feast has arrived!"
    };
    String[] trackingIcons = {
        "📋",
        "✓",
        "👨‍🍳",
        "🛵",
        "📦"
    };
    int currentStep = -1;
    for (int i = 0; i < trackingStatuses.length; i++) {
        if (trackingStatuses[i].equals(currentStatus)) {
            currentStep = i;
            break;
        }
    }
    String currentStatusLabel = "Status unavailable";
    if (currentStep >= 0) {
        currentStatusLabel =
            trackingTitles[currentStep];
    } else if (isCancelled) {
        currentStatusLabel = "Order Cancelled";
    }
    // ==========================================
    // DYNAMIC PAGE HEADING
    // ==========================================
    String pageHeading;
    String pageEyebrow;
    String pageDescription;
    String pageIcon;
    if (isCancelled) {
        pageHeading = "Order Cancelled";
        pageEyebrow = "✦ YOUR ORDER UPDATE ✦";
        pageDescription =
            "Your royal order has been cancelled. "
            + "No further delivery updates are available.";
        pageIcon = "✕";
    } else if (isDelivered) {
        pageHeading = "Order Delivered Successfully!";
        pageEyebrow = "✦ A ROYAL EXPERIENCE ✦";
        pageDescription =
            "Your royal feast has arrived. "
            + "Thank you for dining with Royal Feast.";
        pageIcon = "✓";
    } else if (historyView) {
        pageHeading = "Your Royal Order";
        pageEyebrow = "✦ YOUR ROYAL JOURNEY ✦";
        pageDescription =
            "View your order information, delivery details "
            + "and the latest order tracking updates.";
        pageIcon = "✓";
    } else {
        pageHeading = "Order Placed Successfully!";
        pageEyebrow = "✦ A ROYAL CELEBRATION ✦";
        pageDescription =
            "Thank you for choosing Royal Feast. "
            + "Your order has been received. "
            + "Get ready to enjoy an exceptional "
            + "dining experience.";
        pageIcon = "✓";
    }
%>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport"
          content="width=device-width, initial-scale=1.0">
    <title>Royal Feast | <%= esc(pageHeading) %></title>
    <link rel="stylesheet"
          href="${pageContext.request.contextPath}/assets/css/checkout.css">
    <link rel="stylesheet" href="${pageContext.request.contextPath}/assets/css/order-coupons.css">
    <link rel="stylesheet"
      href="${pageContext.request.contextPath}/assets/css/royal-navigation.css">
</head>
<body class="rf-order-success-page">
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
    <!-- MAIN CONTAINER -->
    <main class="success-container">
        <section class="success-card
            <%= isCancelled ? "cancelled-order-card" : "" %>">
            
            <!-- CINEMATIC ORDER STATUS BANNER -->

<div class="rf-confirmation-banner rf-pointer
     <%= isCancelled ? "rf-cancelled-banner" : "" %>">

    <div class="rf-confirmation-image"
         aria-hidden="true"></div>

    <div class="rf-confirmation-overlay"
         aria-hidden="true"></div>

    <div class="rf-confirmation-light"
         aria-hidden="true"></div>

    <div class="rf-confirmation-content">

        <span class="rf-confirmation-crown"
              aria-hidden="true">

            <%= isCancelled ? "✕" : "♛" %>

        </span>

        <span class="eyebrow">

            <%= esc(pageEyebrow) %>

        </span>

        <h2>

            <%= isCancelled
                ? "Your Order Update"
                : isDelivered
                    ? "A Royal Experience"
                    : "Your Royal Feast" %>

        </h2>

        <p>

            Order Reference:
            #<%= formattedOrderId %>

        </p>

        <div class="rf-confirmation-ornament">

            ───── ◆ ─────

        </div>

    </div>

</div>
            
            <!-- DYNAMIC STATUS ICON -->
            <div class="success-icon
                <%= isCancelled ? "cancelled-order-icon" : "" %>">
                <span class="success-check">
                    <%= pageIcon %>
                </span>
            </div>
            <!-- DYNAMIC EYEBROW -->
            <span class="eyebrow">
                <%= pageEyebrow %>
            </span>
            <!-- DYNAMIC HEADING -->
            <h1 class="<%= isCancelled
                ? "cancelled-order-heading" : "" %>">
                <%= pageHeading %>
            </h1>
            <!-- DYNAMIC DESCRIPTION -->
            <p class="success-description">
                <%= pageDescription %>
            </p>
            <!-- ORDER STATUS BADGE -->
            <div class="order-status-badge
                <%= isCancelled
                    ? "cancelled-status-badge" : "" %>">
                <span class="status-dot"></span>
                <%= currentStatusLabel %> ·
                <%= esc(currentStatus) %>
            </div>
            <!-- ORDER INFORMATION -->
            <div class="confirmation-grid">
<div class="confirmation-box rf-pointer">
                    <span>ORDER ID</span>
                    <strong>
                        #<%= formattedOrderId %>
                    </strong>
                </div>
                <div class="confirmation-box">
                    <span>TOTAL AMOUNT</span>
                    <strong>
                        ₹<%= money(order.getTotalAmount()) %>
                    </strong>
                </div>
            </div>
            <!-- ORDERED ITEMS -->
            <% if (history != null) { %>
                <section class="confirmation-section rf-pointer">
                    <div class="confirmation-heading">
                        <span class="confirmation-icon">
                            ♛
                        </span>
                        <h2>Ordered Items</h2>
                    </div>
                    <div class="confirmation-divider"></div>
                    <p class="history-restaurant">
                        <%= esc(history.getRestaurantName()) %>
                    </p>
                    <% if (history.getItems() != null) {
                        for (OrderHistoryItem item :
                             history.getItems()) {
                    %>
                        <div class="history-food-row">
                            <% if (item.getImagePath() != null &&
                                   !item.getImagePath()
                                        .trim().isEmpty()) { %>
                                <img
                                    src="${pageContext.request.contextPath}/<%= esc(item.getImagePath()) %>"
                                    alt="<%= esc(item.getItemName()) %>">
                            <% } %>
                            <div class="history-food-info">
                                <strong>
                                    <%= esc(item.getItemName()) %>
                                </strong>
                                <small>
                                    Quantity:
                                    <%= item.getQuantity() %>
                                </small>
                            </div>
                            <strong class="history-food-price">
                                ₹<%= money(item.getItemTotal()) %>
                            </strong>
                        </div>
                    <% }
                    } %>
                </section>
            <% } %>
            <!-- DELIVERY DETAILS -->
            <section class="confirmation-section">
                <div class="confirmation-heading">
                    <span class="confirmation-icon">⌖</span>
                    <h2>Delivery Details</h2>
                </div>
                <div class="confirmation-divider"></div>
                <!-- RECEIVER NAME -->
                <div class="detail-row">
                    <span class="detail-icon">♙</span>
                    <div class="detail-content">
                        <span>Receiver Name</span>
                        <strong>
                            <%= displayValue(
                                order.getReceiverName()
                            ) %>
                        </strong>
                    </div>
                </div>
                <!-- MOBILE NUMBER -->
                <div class="detail-row">
                    <span class="detail-icon">☎</span>
                    <div class="detail-content">
                        <span>Mobile Number</span>
                        <strong>
                            <%= displayValue(
                                order.getPhoneNumber()
                            ) %>
                        </strong>
                    </div>
                </div>
                <!-- DELIVERY ADDRESS -->
                <div class="detail-row">
                    <span class="detail-icon">⌖</span>
                    <div class="detail-content">
                        <span>Delivery Address</span>
                        <strong class="delivery-address-value"><%= displayValue(
                            order.getDeliveryAddress()
                        ) %></strong>
                    </div>
                </div>
                <!-- LANDMARK -->
                <div class="detail-row">
                    <span class="detail-icon">⚑</span>
                    <div class="detail-content">
                        <span>Landmark</span>
                        <strong>
                            <%= displayValue(
                                order.getLandmark()
                            ) %>
                        </strong>
                    </div>
                </div>
                <!-- ADDRESS TYPE -->
                <div class="detail-row">
                    <span class="detail-icon">⌂</span>
                    <div class="detail-content">
                        <span>Address Type</span>
                        <strong class="address-type-value">
                            <%= displayValue(
                                order.getAddressType()
                            ) %>
                        </strong>
                    </div>
                </div>
            </section>
            <!-- =====================================
                 ORDER TRACKING SYSTEM
            \====================================== -->
            <section class="royal-tracking-card rf-pointer
    <%= isCancelled ? "cancelled-tracking-card" : "" %>">
                <!-- TRACKING HEADING -->
                <div class="tracking-heading">
                    <span class="tracking-heading-icon">
                        <%= isCancelled ? "✕" : "⌖" %>
                    </span>
                    <div>
                        <span class="tracking-eyebrow">
                            ✦ YOUR FEAST JOURNEY
                        </span>
                        <h2>
                            <%= isCancelled
                                ? "Cancellation Status"
                                : "Track Your Royal Order" %>
                        </h2>
                    </div>
                </div>
                <!-- CANCELLED ORDER DESIGN -->
                <% if (isCancelled) { %>
                    <div class="cancelled-tracking-panel">
                        <div class="cancelled-tracking-symbol">
                            ✕
                        </div>
                        <span class="cancelled-tracking-label">
                            ORDER CANCELLED
                        </span>
                        <h3>Your Order Is No Longer Active</h3>
                        <p>
                            This order has been cancelled.
                            No further preparation or delivery
                            updates will be displayed.
                        </p>
                        <div class="cancelled-tracking-divider"></div>
                        <span class="cancelled-tracking-reference">
                            Order Reference:
                            #<%= formattedOrderId %>
                        </span>
                    </div>
                <!-- UNKNOWN STATUS -->
                <% } else if (currentStep == -1) { %>
                    <p class="tracking-note">
                        Order status is currently unavailable.
                    </p>
                <!-- NORMAL ORDER TRACKING -->
                <% } else { %>
                    <div class="tracking-timeline">
                        <%
                            for (int i = 0;
                                 i < trackingStatuses.length;
                                 i++) {
                                String stepClass = "waiting";
                                if (i < currentStep ||
                                    (i == currentStep &&
                                     isDelivered)) {
                                    stepClass = "completed";
                                } else if (i == currentStep) {
                                    stepClass = "active";
                                }
                        %>
                        <div class="tracking-step <%= stepClass %>"
                            <% if ("active".equals(stepClass)) { %>
                                aria-current="step"
                            <% } %>>
                            <!-- TRACKING ICON -->
                            <div class="tracking-icon">
                                <%= "completed".equals(stepClass)
                                    ? "✓"
                                    : trackingIcons[i] %>
                            </div>
                            <!-- TRACKING CONTENT -->
                            <div class="tracking-content">
                                <h3>
                                    <%= trackingTitles[i] %>
                                </h3>
                                <p>
                                    <%= i <= currentStep
                                        ? trackingDescriptions[i]
                                        : "Awaiting update" %>
                                </p>
                                <!-- COMPLETED -->
                                <% if ("completed".equals(stepClass)) { %>
                                    <span class="tracking-completed">
                                        ✓ COMPLETED
                                    </span>
                                <!-- ACTIVE -->
                                <% } else if ("active".equals(stepClass)) { %>
                                    <span class="tracking-current">
                                        ● CURRENT STATUS
                                    </span>
                                <!-- WAITING -->
                                <% } else { %>
                                    <span class="tracking-waiting">
                                        <%= trackingStatuses[i] %>
                                    </span>
                                <% } %>
                            </div>
                        </div>
                        <% } %>
                    </div>
                <% } %>
                <!-- TRACKING INFORMATION -->
                <p class="tracking-note">
                    <% if (isCancelled) { %>
                        This order remains available
                        in your order history.
                    <% } else if (isDelivered) { %>
                        Thank you for dining with Royal Feast!
                    <% } else if (currentStep >= 0) { %>
                        Follow your royal feast from our
                        kitchen to your doorstep.
                    <% } %>
                </p>
                <!-- REFRESH STATUS BUTTON -->
                <% if (!isCancelled && !isDelivered) { %>
                    <a class="refresh-status-button"
                       href="${pageContext.request.contextPath}/order-details?orderId=<%= order.getOrderId() %>">
                        ↻ Refresh Order Status
                    </a>
                <% } %>
            </section>
            <!-- PAYMENT DETAILS -->
            <section class="confirmation-section">
                <div class="confirmation-heading">
                    <span class="confirmation-icon">₹</span>
                    <h2>Payment Details</h2>
                </div>
                <div class="confirmation-divider"></div>
                <!-- PAYMENT METHOD -->
                <div class="confirmation-payment-row">
                    <span>Payment Method</span>
                    <strong>
                        <%= paymentLabel %>
                    </strong>
                </div>
                <!-- COD PAYMENT STATUS -->
                <% if ("COD".equals(order.getPaymentMethod())) { %>
                    <div class="confirmation-payment-row">
                        <span>Payment Status</span>
                        <strong class="<%= isCancelled
                            ? "cancelled-payment-status"
                            : "payment-pending" %>">
                            <% if (isCancelled) { %>
                                Order Cancelled
                            <% } else if (isDelivered) { %>
                                Collection Not Verified
                            <% } else { %>
                                Pay on Delivery
                            <% } %>
                        </strong>
                    </div>
                <% } else if (
                    "ONLINE".equals(order.getPaymentMethod())
                    && isCancelled) { %>
                    <div class="confirmation-payment-row">
                        <span>Refund Status</span>
                        <strong class="payment-pending">
                            Not Verified
                        </strong>
                    </div>
                <% } %>
                <% if ("ONLINE".equals(
        order.getPaymentMethod())) { %>
    <div class="confirmation-payment-row">
        <span>Payment Status</span>
        <strong class="mock-payment-success">
            <%= orderPayment != null
                ? "✓ Simulated Payment Successful"
                : "Payment Not Verified" %>
        </strong>
    </div>
    <% if (orderPayment != null) { %>
        <div class="confirmation-payment-row">
            <span>Payment Channel</span>
            <strong>
                <%= esc(
                    orderPayment.getPaymentMethod()
                ).replace("_", " ") %>
            </strong>
        </div>
        <div class="confirmation-payment-row">
            <span>Transaction ID</span>
            <strong class="mock-transaction-id">
                <%= esc(
                    orderPayment.getTransactionId()
                ) %>
            </strong>
        </div>
        <div class="confirmation-payment-row">
            <span>Payment Mode</span>
            <strong>Demonstration Only</strong>
        </div>
    <% } %>
<% } %>
<% if (order.getDiscountAmount() != null &&
       order.getDiscountAmount().signum() > 0) { %>
    <div class="confirmation-payment-row">
        <span>Original Subtotal</span>
        <strong>₹<%= money(order.getSubtotal()) %></strong>
    </div>
    <div class="confirmation-payment-row">
        <span>Applied Coupon</span>
        <strong class="rf-history-coupon-code"><%= displayValue(order.getCouponCode()) %></strong>
    </div>
    <div class="confirmation-payment-row">
        <span>Coupon Discount</span>
        <strong class="rf-history-discount">− ₹<%= money(order.getDiscountAmount()) %></strong>
    </div>
    <% if (!isCancelled) { %>
        <div class="rf-history-savings">✦ You saved ₹<%= money(order.getDiscountAmount()) %> on this royal order!</div>
    <% } %>
<% } %>

                <!-- TOTAL AMOUNT -->
                <div class="confirmation-total">
                    <span>
                        <%= isCancelled
                            ? "Cancelled Order Total"
                            : "Total Amount" %>
                    </span>
                    <strong>
                        ₹<%= money(order.getTotalAmount()) %>
                    </strong>
                </div>
            </section>
            <!-- CUSTOMER INFORMATION -->
            <div class="royal-message
                <%= isCancelled
                    ? "cancelled-royal-message" : "" %>">
                <span>
                    <%= isCancelled ? "ⓘ" : "♛" %>
                </span>
                <p>
                    <% if (isCancelled) { %>
                        Your order has been cancelled.
                        You can explore our restaurants
                        and place a new order anytime.
                    <% } else if (isDelivered) { %>
                        Your order has been delivered successfully.
                        We hope you enjoyed your royal
                        dining experience.
                    <% } else { %>
                        Your order has been received successfully.
                        Please keep your mobile number available
                        for delivery communication.
                    <% } %>
                </p>
            </div>
            <!-- ACTION BUTTONS -->
            <div class="success-actions">
    <% if ("DELIVERED".equals(
            order.getStatus())) { %>
        <a class="gold-button"
           href="${pageContext.request.contextPath}/reorder?orderId=<%= order.getOrderId() %>">
            ↻ Order Again
        </a>
        <a class="history-home-button"
           href="${pageContext.request.contextPath}/my-orders">
            View My Orders →
        </a>
    <% } else { %>
        <a class="gold-button"
           href="${pageContext.request.contextPath}/my-orders">
            View My Orders →
        </a>
    <% } %>
    <a class="history-home-button"
       href="${pageContext.request.contextPath}/home">
        Continue Exploring →
    </a>
</div>
            <p class="secure-note">
                ✦ FRESH FOOD · ROYAL EXPERIENCE ✦
            </p>
        </section>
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
