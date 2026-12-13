<%@ page contentType="text/html; charset=UTF-8"
    pageEncoding="UTF-8"
    import="java.util.*,
            java.math.BigDecimal,
            java.math.RoundingMode,
            com.food.model.*,
            com.food.util.CouponSecurity" %>

<%!

    String esc(String s) {

        return s == null ? "" :

            s.replace("&", "&amp;")
             .replace("<", "&lt;")
             .replace(">", "&gt;")
             .replace("\"", "&quot;")
             .replace("'", "&#39;");
    }

    String money(BigDecimal amount) {

        return amount == null ? "0.00" :

            amount.setScale(
                2, RoundingMode.HALF_UP
            ).toPlainString();
    }

%>

<%

    // ==========================================
    // CUSTOMER AND CART DETAILS
    // ==========================================

    User customer =
        (User) request.getAttribute("customer");

    Map<Integer, MenuItem> items =
        (Map<Integer, MenuItem>)
            request.getAttribute("items");

    Map<Integer, Integer> quantities =
        (Map<Integer, Integer>)
            request.getAttribute("quantities");


    String orderError =
        (String) session.getAttribute("orderError");

    session.removeAttribute("orderError");


    // ==========================================
    // RESTORE DELIVERY DETAILS
    // ==========================================

    Map<String, String> deliveryForm =
        (Map<String, String>)
            request.getAttribute("deliveryForm");

    String receiverName = customer.getUsername();

    String phoneNumber = "";

    String deliveryAddress = customer.getAddress();

    String landmark = "";

    String addressType = "Home";

    String paymentMethod = "COD";


    if (deliveryForm != null) {

        receiverName = deliveryForm.get("receiverName");

        phoneNumber = deliveryForm.get("phoneNumber");

        deliveryAddress =
            deliveryForm.get("deliveryAddress");

        landmark = deliveryForm.get("landmark");

        addressType = deliveryForm.get("addressType");

        if ("ONLINE".equals(
                deliveryForm.get("paymentMethod"))) {

            paymentMethod = "ONLINE";
        }
    }


    // ==========================================
    // COUPON AND DISCOUNT DETAILS
    // ==========================================

    CouponResult couponResult =
        (CouponResult)
            request.getAttribute("couponResult");


    BigDecimal subtotal = BigDecimal.ZERO;

    Object originalTotal =
        request.getAttribute("total");

    if (originalTotal != null) {

        subtotal = new BigDecimal(
            originalTotal.toString()
        );
    }


    BigDecimal discountAmount = BigDecimal.ZERO;

    BigDecimal payableAmount = subtotal;


    boolean couponApplied = false;

    String appliedCouponCode = "";


    if (couponResult != null &&
        couponResult.isValid()) {

        couponApplied = true;

        subtotal = couponResult.getSubtotal();

        discountAmount = couponResult.getDiscount();

        payableAmount = couponResult.getFinalAmount();

        appliedCouponCode =
            couponResult.getCoupon().getCouponCode();
    }


    // Ensure CheckoutServlet has prepared coupon data.

    boolean couponReady =
        request.getAttribute("couponToken") != null;


    // IMPORTANT:
    // Keep discounted order submission disabled
    // until OrderDAO and Mock Payment integration
    // are completed.

    boolean couponOrderIntegrationReady = true;

%>


<!DOCTYPE html>

<html lang="en">

<head>

    <meta charset="UTF-8">

    <meta name="viewport"
          content="width=device-width, initial-scale=1.0">

    <title>Royal Feast | Checkout</title>


    <!-- EXISTING CHECKOUT CSS -->

    <link rel="stylesheet"
          href="${pageContext.request.contextPath}/assets/css/checkout.css">


    <!-- NEW COUPON CSS -->

    <link rel="stylesheet"
          href="${pageContext.request.contextPath}/assets/css/coupons.css">
          
          <link rel="stylesheet"
      href="${pageContext.request.contextPath}/assets/css/royal-navigation.css">


</head>


<body class="rf-checkout-page">


<!-- ==========================================
     NAVIGATION BAR
=========================================== -->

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

        <a href="${pageContext.request.contextPath}/cart">
            My Cart
        </a>

        <a href="${pageContext.request.contextPath}/checkout"
           class="active"
           aria-current="page">

            Checkout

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

                    <strong>
                        <%= esc(customer.getUsername()) %>
                    </strong>

                </div>

                <a href="${pageContext.request.contextPath}/profile">
                    ♙ My Profile
                </a>

                <a href="${pageContext.request.contextPath}/customer/dashboard">
                    ◈ Dashboard
                </a>

                <a href="${pageContext.request.contextPath}/my-orders">
                    ▤ My Orders
                </a>

                <a href="${pageContext.request.contextPath}/favourites">
                    ♡ My Favourites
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


<!-- ==========================================
     MAIN CHECKOUT CONTAINER
=========================================== -->

<main class="checkout-container">


    <!-- PAGE HEADING -->

    <!-- ==========================================
     ROYAL CHECKOUT BANNER
=========================================== -->

<section class="page-heading rf-checkout-banner rf-pointer">

    <div class="rf-checkout-banner-image"
         aria-hidden="true"></div>

    <div class="rf-checkout-banner-overlay"
         aria-hidden="true"></div>

    <div class="rf-checkout-banner-light"
         aria-hidden="true"></div>

    <span class="rf-checkout-particle rf-checkout-left"
          aria-hidden="true">✦</span>

    <span class="rf-checkout-particle rf-checkout-right"
          aria-hidden="true">✧</span>

    <div class="rf-checkout-banner-content">

        <span class="eyebrow">

            ✦ YOUR ROYAL FEAST AWAITS ✦

        </span>

        <div class="rf-checkout-hero-icon">

            ♛

        </div>

        <h1>Royal <span>Checkout</span></h1>

        <p>

            One final step towards an extraordinary
            dining experience.

        </p>

        <div class="rf-checkout-banner-divider">

            ───── ♛ ─────

        </div>

        <a class="rf-checkout-back"
           href="${pageContext.request.contextPath}/cart">

            ← Back to Cart

        </a>

    </div>

    <span class="rf-checkout-banner-caption">

        EXCEPTIONAL TASTE · ROYAL EXPERIENCE

    </span>

</section>

<!-- CHECKOUT PROGRESS INDICATOR -->

<nav class="rf-checkout-progress rf-pointer"
     aria-label="Checkout progress">

    <a class="rf-checkout-step completed"
       href="${pageContext.request.contextPath}/cart">

        <span class="rf-step-number">✓</span>

        <span class="rf-step-text">

            <strong>My Cart</strong>

            <small>Review selections</small>

        </span>

    </a>

    <span class="rf-step-line completed"
          aria-hidden="true"></span>

    <div class="rf-checkout-step active"
         aria-current="step">

        <span class="rf-step-number">2</span>

        <span class="rf-step-text">

            <strong>Checkout</strong>

            <small>Delivery &amp; payment</small>

        </span>

    </div>

    <span class="rf-step-line"
          aria-hidden="true"></span>

    <div class="rf-checkout-step waiting">

        <span class="rf-step-number">3</span>

        <span class="rf-step-text">

            <strong>Confirmation</strong>

            <small>Enjoy your feast</small>

        </span>

    </div>

</nav>

    <!-- ORDER ERROR MESSAGE -->

    <% if (orderError != null) { %>

        <div class="error-message" role="alert">

            <%= esc(orderError) %>

        </div>

    <% } %>


    <!-- ======================================
         MAIN ORDER FORM

         Delivery fields and payment selection
         are connected using form="placeOrderForm".
    ======================================= -->

    <form id="placeOrderForm"
          action="${pageContext.request.contextPath}/place-order"
          method="post">

        <input type="hidden"
               name="checkoutToken"
               value="<%= esc(String.valueOf(
                   request.getAttribute("checkoutToken") == null
                   ? ""
                   : request.getAttribute("checkoutToken")
               )) %>">

    </form>


    <div class="checkout-layout">


        <!-- ==================================
             LEFT SIDE CHECKOUT DETAILS
        =================================== -->

        <div class="checkout-details">


            <!-- ==============================
                 DELIVERY DETAILS
            =============================== -->

            <section class="checkout-card rf-pointer">

                <span class="eyebrow">

                    01 — YOUR DESTINATION

                </span>

                <h2>Delivery Details</h2>

                <p class="delivery-intro">

                    Send a royal feast to yourself,

                    friends or your loved ones.

                </p>


                <div class="delivery-fields">


                    <!-- RECEIVER NAME -->

                    <div class="input-group">

                        <label for="receiverName">

                            Receiver Name

                            <span class="required-star">

                                *

                            </span>

                        </label>


                        <input type="text"
                               id="receiverName"
                               name="receiverName"
                               form="placeOrderForm"
                               value="<%= esc(receiverName) %>"
                               placeholder="Enter receiver name"
                               maxlength="100"
                               required>

                    </div>


                    <!-- MOBILE NUMBER -->

                    <div class="input-group">

                        <label for="phoneNumber">

                            Mobile Number

                            <span class="required-star">

                                *

                            </span>

                        </label>


                        <input type="tel"
                               id="phoneNumber"
                               name="phoneNumber"
                               form="placeOrderForm"
                               value="<%= esc(phoneNumber) %>"
                               placeholder="Enter mobile number"
                               pattern="(\+91)?[6-9][0-9]{9}"
                               maxlength="13"
                               autocomplete="tel"
                               title="Enter a valid Indian mobile number, optionally starting with +91"
                               required>

                    </div>

                </div>


                <!-- REGISTERED EMAIL -->

                <div class="input-group">

                    <label for="email">

                        Registered Email

                    </label>

                    <input type="email"
                           id="email"
                           value="<%= esc(customer.getEmail()) %>"
                           readonly>

                </div>


                <!-- DELIVERY ADDRESS -->

                <div class="input-group">

                    <label for="deliveryAddress">

                        Delivery Address

                        <span class="required-star">

                            *

                        </span>

                    </label>


                    <textarea id="deliveryAddress"
                              name="deliveryAddress"
                              form="placeOrderForm"
                              rows="4"
                              maxlength="2000"
                              placeholder="House number, street, area, city and PIN code"
                              required><%= esc(deliveryAddress) %></textarea>

                </div>


                <!-- LANDMARK -->

                <div class="input-group">

                    <label for="landmark">

                        Landmark

                        <span class="optional-text">

                            (Optional)

                        </span>

                    </label>


                    <input type="text"
                           id="landmark"
                           name="landmark"
                           form="placeOrderForm"
                           value="<%= esc(landmark) %>"
                           placeholder="Nearby building or landmark"
                           maxlength="150">

                </div>


                <!-- ADDRESS TYPE -->

                <fieldset class="address-type-group">

                    <legend>

                        Address Type

                        <span class="required-star">

                            *

                        </span>

                    </legend>


                    <div class="address-options">


                        <!-- HOME -->

                        <label class="address-option rf-pointer">

                            <input type="radio"
                                   name="addressType"
                                   form="placeOrderForm"
                                   value="Home"

                                   <%= "Home".equals(addressType)
                                       ? "checked" : "" %>

                                   required>

                            <span class="address-icon">

                                ⌂

                            </span>

                            <span>Home</span>

                        </label>


                        <!-- WORK -->

                        <label class="address-option rf-pointer">

                            <input type="radio"
                                   name="addressType"
                                   form="placeOrderForm"
                                   value="Work"

                                   <%= "Work".equals(addressType)
                                       ? "checked" : "" %>>

                            <span class="address-icon">

                                ▣

                            </span>

                            <span>Work</span>

                        </label>


                        <!-- OTHER -->

                        <label class="address-option rf-pointer">

                            <input type="radio"
                                   name="addressType"
                                   form="placeOrderForm"
                                   value="Other"

                                   <%= "Other".equals(addressType)
                                       ? "checked" : "" %>>

                            <span class="address-icon">

                                ◎

                            </span>

                            <span>Other</span>

                        </label>

                    </div>

                </fieldset>


                <!-- DELIVERY NOTICE -->

                <div class="delivery-note">

                    <span class="note-icon">

                        ♛

                    </span>

                    <p>

                        These delivery details apply only

                        to this order. Your registered

                        profile will remain unchanged.

                    </p>

                </div>

            </section>


            <!-- ==============================
                 PAYMENT METHOD
            =============================== -->

            <section class="checkout-card rf-pointer">


                <span class="eyebrow">

                    02 — PAYMENT

                </span>

                <h2>Payment Method</h2>


                <!-- CASH ON DELIVERY -->

                <label class="payment-option rf-pointer">

                    <input type="radio"
                           name="paymentMethod"
                           form="placeOrderForm"
                           value="COD"

                           <%= "COD".equals(paymentMethod)
                               ? "checked" : "" %>

                           required>


                    <span class="payment-icon">

                        ₹

                    </span>


                    <span>

                        <strong>

                            Cash on Delivery

                        </strong>

                        <small>

                            Pay when your food arrives.

                        </small>

                    </span>

                </label>


                <!-- ONLINE PAYMENT -->

                <label class="payment-option rf-pointer">

                    <input type="radio"
                           name="paymentMethod"
                           form="placeOrderForm"
                           value="ONLINE"

                           <%= "ONLINE".equals(paymentMethod)
                               ? "checked" : "" %>

                           required>


                    <span class="payment-icon">

                        ▣

                    </span>


                    <span>

                        <strong>

                            Online Payment

                        </strong>

                        <small>

                            UPI, Card and Net Banking

                        </small>

                        <small>

                            Demo mode — No real money

                        </small>

                    </span>

                </label>

            </section>


            <!-- ==============================
                 COUPON MANAGEMENT SECTION
            =============================== -->

            <% if (couponReady) { %>

                <jsp:include page="coupon-section.jsp"/>

            <% } %>


        </div>


        <!-- ==================================
             RIGHT SIDE ORDER SUMMARY
        =================================== -->

        <aside class="order-summary rf-pointer">


            <span class="eyebrow">

                ✦ ROYAL SELECTION

            </span>


            <h2>Order Summary</h2>


            <!-- ==============================
                 CART ITEMS
            =============================== -->

            <div class="summary-items">

                <%

                    if (items != null &&
                        quantities != null) {

                        for (Map.Entry<Integer, Integer> entry :
                                quantities.entrySet()) {

                            MenuItem item =
                                items.get(entry.getKey());

                            if (item == null) {

                                continue;
                            }


                            BigDecimal itemTotal =
                                item.getPrice().multiply(

                                    BigDecimal.valueOf(
                                        entry.getValue()
                                    )
                                );

                %>


                    <div class="summary-item">


                        <img src="${pageContext.request.contextPath}/<%= esc(item.getImagePath()) %>"
                             alt="<%= esc(item.getItemName()) %>">


                        <div class="item-info">

                            <h3>

                                <%= esc(item.getItemName()) %>

                            </h3>

                            <p>

                                Qty: <%= entry.getValue() %>

                            </p>

                        </div>


                        <strong>

                            ₹<%= money(itemTotal) %>

                        </strong>


                    </div>


                <%

                        }

                    }

                %>

            </div>


            <!-- ==============================
                 TOTAL QUANTITY
            =============================== -->

            <div class="summary-row">

                <span>Total Quantity</span>

                <strong>${totalQuantity}</strong>

            </div>


            <!-- ORIGINAL SUBTOTAL -->

            <div class="summary-row">

                <span>Subtotal</span>

                <strong>

                    ₹<%= money(subtotal) %>

                </strong>

            </div>


            <!-- DELIVERY FEE -->

            <div class="summary-row">

                <span>Delivery Fee</span>

                <strong class="free">

                    FREE

                </strong>

            </div>


            <!-- ==============================
                 COUPON DISCOUNT
            =============================== -->

            <div class="summary-row rf-discount-row">

                <span>Coupon Discount</span>

                <strong class="rf-discount-amount">

                    − ₹<%= money(discountAmount) %>

                </strong>

            </div>


            <!-- APPLIED COUPON CODE -->

            <% if (couponApplied) { %>


                <div class="rf-summary-coupon">

                    <span class="rf-summary-coupon-icon">

                        ♛

                    </span>


                    <div>

                        <strong>

                            <%= esc(appliedCouponCode) %>

                        </strong>

                        <small>

                            Coupon applied successfully

                        </small>

                    </div>


                    <span class="rf-coupon-check">

                        ✓

                    </span>

                </div>


            <% } %>


            <!-- ==============================
                 FINAL PAYABLE AMOUNT
            =============================== -->

            <div class="total-row">

                <span>Amount Payable</span>

                <strong>

                    ₹<%= money(payableAmount) %>

                </strong>

            </div>


            <!-- TOTAL SAVINGS -->

            <% if (couponApplied) { %>


                <div class="rf-checkout-savings">

                    <span>✦</span>

                    <p>

                        You saved

                        <strong>

                            ₹<%= money(discountAmount) %>

                        </strong>

                        on your royal feast!

                    </p>

                </div>


            <% } %>


            <!-- ==============================
                 CONTINUE WITH ORDER
            =============================== -->

            <button type="submit"
                    form="placeOrderForm"
                    class="gold-button"

                    <%= couponApplied &&
                        !couponOrderIntegrationReady
                            ? "disabled" : "" %>>

                Continue With Order →

            </button>


            <% if (couponApplied &&
                   !couponOrderIntegrationReady) { %>

                <div class="rf-coupon-error">

                    Discounted order placement is currently
                    under integration. Remove the coupon
                    to continue with a normal order.

                </div>

            <% } %>


            <p class="secure-note">

                ✦ FRESH FOOD · ROYAL EXPERIENCE ✦

            </p>


        </aside>


    </div>


</main>

<!-- ==========================================
     PREMIUM ROYAL FEAST FOOTER
=========================================== -->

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

                Every meal deserves a royal touch.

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


        <!-- MY ACCOUNT -->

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

                EXCLUSIVE ROYAL PRIVILEGES

            </span>

            <h3>A Feast Worth Celebrating.</h3>

            <p>

                Discover exclusive offers and make
                every royal experience more rewarding.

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