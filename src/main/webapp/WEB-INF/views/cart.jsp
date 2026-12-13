
<%@ page language="java"
    contentType="text/html; charset=UTF-8"
    pageEncoding="UTF-8"
    import="java.util.*,java.math.BigDecimal,com.food.model.MenuItem" %>

<%!
    private String esc(String value) {
        if (value == null) {
            return "";
        }

        return value.replace("&", "&amp;")
                    .replace("<", "&lt;")
                    .replace(">", "&gt;")
                    .replace("\"", "&quot;")
                    .replace("'", "&#39;");
    }
%>

<%
    Map<Integer, MenuItem> items =
        (Map<Integer, MenuItem>) request.getAttribute("items");

    Map<Integer, Integer> quantities =
        (Map<Integer, Integer>) request.getAttribute("quantities");

    BigDecimal total =
        (BigDecimal) request.getAttribute("total");

    if (items == null) {
        items = Collections.emptyMap();
    }

    if (quantities == null) {
        quantities = Collections.emptyMap();
    }

    if (total == null) {
        total = BigDecimal.ZERO;
    }

    int totalQuantity = 0;

    for (Integer quantity : quantities.values()) {
        totalQuantity += quantity;
    }

    String contextPath = request.getContextPath();

    boolean hasError =
        request.getParameter("error") != null
        || request.getParameter("conflict") != null
        || request.getAttribute("errorMessage") != null
        || session.getAttribute("cartError") != null;

    String errorMessage = null;

    if (request.getAttribute("errorMessage") != null) {
        errorMessage =
            request.getAttribute("errorMessage").toString();
    } else if (session.getAttribute("cartError") != null) {
        errorMessage =
            session.getAttribute("cartError").toString();

        session.removeAttribute("cartError");
    }
%>

<!DOCTYPE html>
<html lang="en">

<head>

    <meta charset="UTF-8">

    <meta name="viewport"
          content="width=device-width, initial-scale=1.0">

    <title>Royal Feast | Your Cart</title>

    <link rel="stylesheet"
          href="<%= contextPath %>/assets/css/cart.css">
          <link rel="stylesheet"
      href="<%= contextPath %>/assets/css/royal-navigation.css">

</head>

<body class="rf-cart-page">

    <!-- NAVIGATION BAR -->

    <header class="navbar rf-navbar rf-pointer">

    <a class="brand rf-brand"
       href="<%= contextPath %>/home">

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

        <a href="<%= contextPath %>/home">
            Home
        </a>

        <a href="<%= contextPath %>/restaurants">
            Restaurants
        </a>

        <a href="<%= contextPath %>/menu">
            Menu
        </a>

        <a href="<%= contextPath %>/customer/dashboard">
            Dashboard
        </a>

        <a href="<%= contextPath %>/cart"
           class="active"
           aria-current="page">

            My Cart (<%= totalQuantity %>)

        </a>

    </nav>

    <div class="user-actions rf-user-actions">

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

                <a href="<%= contextPath %>/profile">
                    ♙ My Profile
                </a>

                <a href="<%= contextPath %>/favourites">
                    ♡ My Favourites
                </a>

                <a href="<%= contextPath %>/my-orders">
                    ▤ My Orders
                </a>

                <a href="<%= contextPath %>/my-reviews">
                    ★ My Reviews
                </a>

                <a href="<%= contextPath %>/coupons">
                    ♛ Royal Offers
                </a>

                <a href="<%= contextPath %>/payment-history">
                    ₹ Payment History
                </a>

            </div>

        </details>

        <form method="post"
              action="<%= contextPath %>/logout">

            <button type="submit"
                    class="logout-btn rf-logout">

                Logout

            </button>

        </form>

    </div>

</header>

    <!-- MAIN CART SECTION -->

    <main class="cart-container">

        <section class="cart-heading rf-cart-banner rf-pointer">

    <div class="rf-cart-banner-image"
         aria-hidden="true"></div>

    <div class="rf-cart-banner-overlay"
         aria-hidden="true"></div>

    <div class="rf-cart-banner-light"
         aria-hidden="true"></div>

    <span class="rf-cart-particle rf-cart-left"
          aria-hidden="true">✦</span>

    <span class="rf-cart-particle rf-cart-right"
          aria-hidden="true">✧</span>

    <div class="rf-cart-hero-icon">
        ♛
    </div>

            <span class="eyebrow">

                ✦ YOUR DINING EXPERIENCE

            </span>

            <h1>Your Royal <span>Cart</span></h1>

            <p>
    Exceptional flavours, just a step away.
    Your royal dining experience awaits.
</p>

<div class="rf-cart-banner-divider">
    ───── ♛ ─────
</div>

<a class="rf-cart-shopping"
   href="<%= contextPath %>/menu">

    ← Continue Shopping

</a>
            
            <%

    String reorderSuccess =

        (String)
            session.getAttribute("reorderSuccess");

    if (reorderSuccess != null) {

        session.removeAttribute(
            "reorderSuccess"
        );

%>

    <div class="reorder-success-alert">

        <span class="reorder-success-icon">

            ✓

        </span>

        <div>

            <strong>

                Items Added Successfully!

            </strong>

            <p>

                Your previous order items have been
                added to your royal cart.

                Review your selections and proceed
                to checkout.

            </p>

        </div>

    </div>

<% } %>

        </section>



<!-- ADD NEW VALIDATION MESSAGES HERE -->

<% if ("1".equals(request.getParameter("unavailable"))) { %>

    <p style="color:#e8cb89; margin-bottom:20px;">
        Please remove unavailable food items before checkout.
    </p>

<% } %>

<% if ("1".equals(request.getParameter("addressRequired"))) { %>

    <p style="color:#e8cb89; margin-bottom:20px;">
        A registered delivery address is required.
    </p>

<% } %>

<% if ("1".equals(request.getParameter("changed"))) { %>

    <p style="color:#e8cb89; margin-bottom:20px;">
        Your cart has changed. Please review it again.
    </p>

<% } %>

<!-- END OF NEW VALIDATION MESSAGES -->


        <!-- RESTAURANT CONFLICT WARNING -->

        <% if (hasError) { %>

            <div class="cart-warning">

                <div class="warning-icon">⚠</div>

                <div>

                    <h3>Unable to Add Item</h3>

                    <p>
                        <%= errorMessage != null
                            ? esc(errorMessage)
                            : "Your cart contains unavailable items or items from another restaurant. Please remove them first." %>
                    </p>

                    <p>
                        You can order food from only
                        one restaurant at a time.
                    </p>

                </div>

            </div>

        <% } %>


        <!-- EMPTY CART -->

        <% if (quantities.isEmpty()) { %>

            <section class="empty-cart rf-pointer">

                <div class="empty-icon">🛒</div>

                <span class="eyebrow">
                    YOUR NEXT FEAST AWAITS
                </span>

                <h2>Your Cart Is Empty</h2>

                <p>
                    Discover our delicious dishes and
                    add your favourites to the cart.
                </p>

                <a href="<%= contextPath %>/menu"
                   class="gold-btn">

                    Explore Menu →

                </a>

            </section>

        <% } else { %>


        <!-- CART GRID -->

        <div class="cart-layout">

            <!-- LEFT SIDE: FOOD ITEMS -->

            <section class="cart-items">

                <div class="items-heading">

                    <h2>Your Selections</h2>

                    <span>
                        <%= totalQuantity %> item(s)
                    </span>

                </div>


                <% for (Map.Entry<Integer, Integer> entry
                        : quantities.entrySet()) {

                    int menuId = entry.getKey();

                    int quantity = entry.getValue();

                    MenuItem item = items.get(menuId);

                    BigDecimal itemTotal =
                        item == null
                        ? BigDecimal.ZERO
                        : item.getPrice().multiply(
                            BigDecimal.valueOf(quantity));

                    String imagePath =
                        item == null
                        ? null
                        : item.getImagePath();
                %>


                <article class="cart-item rf-pointer">

                    <div class="item-main">


                        <!-- FOOD IMAGE -->

                        <div class="food-image-wrapper">

                            <div class="image-placeholder">

                                <span>♛</span>

                                <small>ROYAL FEAST</small>

                            </div>

                            <% if (imagePath != null
                                   && !imagePath.trim().isEmpty()) { %>

                                <img
                                    src="<%= esc(contextPath + "/" + imagePath) %>"
                                    alt="<%= esc(item.getItemName()) %>"
                                    class="food-image"
                                    loading="lazy">

                            <% } %>

                        </div>


                        <!-- FOOD INFORMATION -->

                        <div class="item-details">

                            <span class="item-label">

                                ✦ ROYAL SELECTION

                            </span>

                            <h3>

                                <%= item == null
                                    ? "Unavailable Item"
                                    : esc(item.getItemName()) %>

                            </h3>

                            <% if (item != null) { %>

                                <p class="unit-price">

                                    ₹<%= item.getPrice() %>
                                    <span>per item</span>

                                </p>

                                <p class="item-quantity">

                                    Quantity:
                                    <%= quantity %>

                                </p>

                                <div class="item-total">

                                    <span>Item Total</span>

                                    <strong>
                                        ₹<%= itemTotal %>
                                    </strong>

                                </div>

                            <% } else { %>

                                <p class="unavailable-text">

                                    This dish is currently
                                    unavailable. Please remove it.

                                </p>

                            <% } %>

                        </div>

                    </div>


                    <!-- QUANTITY AND REMOVE BUTTONS -->

                    <form action="<%= contextPath %>/cart"
                          method="post"
                          class="cart-actions">

                        <input type="hidden"
                               name="menuId"
                               value="<%= menuId %>">

                        <div class="quantity-control">

                            <button type="submit"
                                    name="action"
                                    value="decrease"
                                    class="quantity-btn"
                                    aria-label="Decrease quantity">

                                −

                            </button>

                            <span class="quantity-number">

                                <%= quantity %>

                            </span>

                            <% if (item != null) { %>

                                <button type="submit"
                                        name="action"
                                        value="add"
                                        class="quantity-btn"
                                        aria-label="Increase quantity"
                                        <%= quantity >= 99
                                            ? "disabled" : "" %>>

                                    +

                                </button>

                            <% } %>

                        </div>


                        <button type="submit"
                                name="action"
                                value="remove"
                                class="remove-btn">

                            Remove

                        </button>

                    </form>

                </article>

                <% } %>

            </section>


            <!-- RIGHT SIDE: ORDER SUMMARY -->

            <aside class="order-summary rf-pointer">

                <span class="eyebrow">

                    ✦ ROYAL CHECKOUT

                </span>

                <h2>Order Summary</h2>

                <div class="summary-divider"></div>


                <div class="summary-row">

                    <span>Total Quantity</span>

                    <strong>
                        <%= totalQuantity %>
                    </strong>

                </div>


                <div class="summary-row">

                    <span>Subtotal</span>

                    <strong>
                        ₹<%= total %>
                    </strong>

                </div>


                <div class="summary-divider dashed"></div>


                <div class="summary-total">

                    <span>Total Amount</span>

                    <strong>
                        ₹<%= total %>
                    </strong>

                </div>


                <div class="checkout-note">

                    <span>♛</span>

                    <p>
                        Your royal feast is almost ready.
                        Proceed to checkout to complete your order.
                    </p>

                </div>


                <a href="<%= contextPath %>/checkout"
   class="gold-btn summary-btn">
    Proceed to Checkout →
</a>


                <div class="secure-note">

                    ✦ FRESH FOOD · ROYAL EXPERIENCE ✦

                </div>

            </aside>

        </div>

        <% } %>

    </main>


    <!-- FOOTER -->

    <!-- PREMIUM ROYAL FEAST FOOTER -->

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
               href="<%= contextPath %>/home">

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
                Every meal deserves a royal touch.
            </p>

        </div>


        <!-- EXPLORE -->

        <div class="rf-footer-column">

            <h3>Explore</h3>

            <a href="<%= contextPath %>/home">
                Home
            </a>

            <a href="<%= contextPath %>/restaurants">
                Restaurants
            </a>

            <a href="<%= contextPath %>/menu">
                Our Menu
            </a>

            <a href="<%= contextPath %>/cart">
                My Cart
            </a>

        </div>


        <!-- CUSTOMER ACCOUNT -->

        <div class="rf-footer-column">

            <h3>My Account</h3>

            <a href="<%= contextPath %>/profile">
                My Profile
            </a>

            <a href="<%= contextPath %>/my-orders">
                My Orders
            </a>

            <a href="<%= contextPath %>/favourites">
                My Favourites
            </a>

            <a href="<%= contextPath %>/my-reviews">
                My Reviews
            </a>

            <a href="<%= contextPath %>/payment-history">
                Payment History
            </a>

        </div>


        <!-- ROYAL OFFERS -->

        <div class="rf-footer-signature rf-pointer">

            <span class="rf-signature-icon">♛</span>

            <span class="rf-footer-subtitle">

                EXCLUSIVE ROYAL SAVINGS

            </span>

            <h3>More Taste. More Savings.</h3>

            <p>
                Make your royal dining experience
                even more special with exclusive offers.
            </p>

            <a class="rf-footer-offer"
               href="<%= contextPath %>/coupons">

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

<script src="<%= contextPath %>/assets/js/royal-pointer.js"></script>
</body>

</html>
