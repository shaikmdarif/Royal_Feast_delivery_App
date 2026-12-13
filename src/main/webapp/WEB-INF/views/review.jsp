<%@ page contentType="text/html; charset=UTF-8"
    pageEncoding="UTF-8"
    import="java.util.*,com.food.model.*,com.food.util.ReviewSecurity" %>

<%!
    String esc(String value) {
        return ReviewSecurity.escape(value);
    }
%>

<%
    List<ReviewTarget> restaurantTargets =
        (List<ReviewTarget>)
            request.getAttribute("restaurantTargets");

    List<ReviewTarget> foodTargets =
        (List<ReviewTarget>)
            request.getAttribute("foodTargets");

    if (restaurantTargets == null || foodTargets == null) {
        response.sendRedirect(
            request.getContextPath() + "/my-orders"
        );
        return;
    }

    String token =
        (String) request.getAttribute("reviewToken");

    int orderId =
        (Integer) request.getAttribute("orderId");

    String success =
        (String) request.getAttribute("reviewSuccess");

    String error =
        (String) request.getAttribute("reviewError");

    String context = request.getContextPath();

    List<ReviewTarget> targets = new ArrayList<>();

    targets.addAll(restaurantTargets);
    targets.addAll(foodTargets);
%>

<!DOCTYPE html>
<html lang="en">

<head>

    <meta charset="UTF-8">

    <meta name="viewport"
          content="width=device-width, initial-scale=1.0">

    <title>Royal Feast | Rate Your Order</title>

    <link rel="stylesheet"
          href="<%= context %>/assets/css/reviews.css">
          
          <link rel="stylesheet"
      href="<%= context %>/assets/css/royal-navigation.css">

</head>

<body class="rf-reviews-page rf-rate-order">

    <header class="navbar rf-navbar rf-pointer">

    <a class="brand rf-brand"
       href="<%= context %>/home">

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

        <a href="<%= context %>/home">
            Home
        </a>

        <a href="<%= context %>/restaurants">
            Restaurants
        </a>

        <a href="<%= context %>/menu">
            Menu
        </a>

        <a href="<%= context %>/my-orders">
            My Orders
        </a>

        <a href="<%= context %>/my-reviews"
           class="active">

            ★ My Reviews

        </a>

    </nav>

    <div class="user-actions rf-user-actions">

        <a class="rf-cart-link"
           href="<%= context %>/cart">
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

                <a href="<%= context %>/profile">
                    ♙ My Profile
                </a>

                <a href="<%= context %>/customer/dashboard">
                    ◈ Dashboard
                </a>

                <a href="<%= context %>/favourites">
                    ♡ My Favourites
                </a>

                <a href="<%= context %>/my-orders">
                    ▤ My Orders
                </a>

                <a href="<%= context %>/coupons">
                    ♛ Royal Offers
                </a>

                <a href="<%= context %>/payment-history">
                    ₹ Payment History
                </a>

            </div>

        </details>

        <form method="post"
              action="<%= context %>/logout">

            <button type="submit"
                    class="logout-btn rf-logout">

                Logout

            </button>

        </form>

    </div>

</header>


    <main class="review-container">

        <!-- ==========================================
     ROYAL RATING BANNER
=========================================== -->

<section class="review-page-heading rf-review-banner rf-pointer">

    <div class="rf-review-banner-image"
         aria-hidden="true"></div>

    <div class="rf-review-overlay"
         aria-hidden="true"></div>

    <div class="rf-review-light"
         aria-hidden="true"></div>

    <span class="rf-review-particle rf-review-left"
          aria-hidden="true">✦</span>

    <span class="rf-review-particle rf-review-right"
          aria-hidden="true">✧</span>

    <div class="rf-review-banner-content">

        <span class="review-eyebrow">

            ✦ YOUR VOICE · OUR ROYAL INSPIRATION ✦

        </span>

        <div class="rf-banner-stars"
             aria-hidden="true">

            <span>★</span>
            <span>★</span>
            <span>★</span>
            <span>★</span>
            <span>★</span>

        </div>

        <h1>Rate Your <span>Royal Feast</span></h1>

        <p>

            Every opinion helps us serve you better.
            Share your unforgettable dining experience.

        </p>

        <div class="rf-review-divider">

            ───── ♛ ─────

        </div>

        <a class="review-outline-button"
           href="<%= context %>/my-orders">

            ← Back to My Orders

        </a>

    </div>

    <span class="rf-review-caption">

        YOUR FEEDBACK · OUR INSPIRATION

    </span>

</section>


        <% if (success != null) { %>

            <div class="review-alert success-alert"
                 role="status">

                ✓ <%= esc(success) %>

            </div>

        <% } %>


        <% if (error != null) { %>

            <div class="review-alert error-alert"
                 role="alert">

                ⚠ <%= esc(error) %>

            </div>

        <% } %>


        <div class="verified-order-banner rf-pointer">

            <div class="verified-icon">✓</div>

            <div>

                <strong>Verified Delivered Order</strong>

                <p>
                    Order Reference:
                    #<%= String.format("RF-%04d", orderId) %>
                </p>

            </div>

        </div>


        <div class="review-layout">

            <div class="review-form-column">

                <%
                    for (int index = 0;
                         index < targets.size();
                         index++) {

                        ReviewTarget target =
                            targets.get(index);

                        boolean restaurant =
                            index < restaurantTargets.size();

                        String type = restaurant
                            ? "RESTAURANT"
                            : "FOOD";

                        String formId =
                            type + "-" + target.targetId();
                %>

                <section class="review-card rf-pointer"
         id="<%= formId %>">

                    <div class="review-card-heading">

                        <span class="review-eyebrow">

                            <%= restaurant
                                ? "01 — RESTAURANT EXPERIENCE"
                                : "02 — FOOD EXPERIENCE" %>

                        </span>

                        <% if (target.reviewed()) { %>

                            <span class="reviewed-label">
                                ✓ Reviewed
                            </span>

                        <% } %>

                    </div>


                    <div class="review-target">

                        <% if (target.imagePath() != null &&
                               !target.imagePath().isBlank()) { %>

                            <img
                                src="<%= context %>/<%= esc(target.imagePath()) %>"
                                alt="<%= esc(target.name()) %>"
                                class="review-target-image">

                        <% } else { %>

                            <div class="review-image-placeholder">
                                ♛
                            </div>

                        <% } %>

                        <div>

                            <h2><%= esc(target.name()) %></h2>

                            <p>

                                <%= restaurant
                                    ? "Restaurant Review"
                                    : esc(target.restaurantName()) %>

                            </p>

                            <small class="verified-text">
                                ✓ Verified purchase
                            </small>

                        </div>

                    </div>


                    <form action="<%= context %>/review"
                          method="post"
                          class="royal-review-form">

                        <input type="hidden"
                               name="reviewToken"
                               value="<%= esc(token) %>">

                        <input type="hidden"
                               name="orderId"
                               value="<%= orderId %>">

                        <input type="hidden"
                               name="targetId"
                               value="<%= target.targetId() %>">

                        <input type="hidden"
                               name="type"
                               value="<%= type %>">

                        <input type="hidden"
                               name="action"
                               value="<%= target.reviewed()
                                   ? "edit" : "add" %>">


                        <fieldset class="rating-fieldset">

                            <legend>

                                <%= restaurant
                                    ? "Rate your restaurant experience"
                                    : "Rate your food experience" %>

                            </legend>

                            <div class="star-rating">

                                <% for (int star = 5;
                                        star >= 1;
                                        star--) { %>

                                    <input
                                        type="radio"
                                        id="<%= formId %>-star-<%= star %>"
                                        name="rating"
                                        value="<%= star %>"
                                        <%= target.rating() == star
                                            ? "checked" : "" %>
                                        required>

                                    <label
                                        for="<%= formId %>-star-<%= star %>"
                                        title="<%= star %> out of 5">

                                        <span aria-hidden="true">★</span>

                                        <span class="sr-only">
                                            <%= star %> out of 5 stars
                                        </span>

                                    </label>

                                <% } %>

                            </div>

                            <div class="rating-scale">

                                <span>1 — Poor</span>

                                <span>5 — Excellent</span>

                            </div>
                            
                            <p class="rf-rating-feedback"
   aria-live="polite">

    Select your star rating

</p>

                        </fieldset>


                        <div class="review-input-group">

                            <label for="<%= formId %>-text">

                                Write Your Review

                                <small>(Optional)</small>

                            </label>

                            <textarea
                                id="<%= formId %>-text"
                                name="reviewText"
                                rows="5"
                                maxlength="1000"
                                placeholder="Tell us about your royal dining experience..."><%= esc(target.reviewText()) %></textarea>

                            <div class="rf-review-input-bottom">

    <p class="review-input-note">

        Maximum 1000 characters.

    </p>

    <span class="rf-character-count">

        0 / 1000

    </span>

</div>

                        </div>


                        <button type="submit"
                                class="review-gold-button">

                            <%= target.reviewed()
                                ? "Update My Review →"
                                : "Submit My Review →" %>

                        </button>

                    </form>

                </section>

                <% } %>

            </div>


            <aside class="review-sidebar">

<section class="review-card rf-pointer">

                    <span class="review-eyebrow">
                        ✦ YOUR ROYAL EXPERIENCE
                    </span>

                    <h2>Why Your Review Matters</h2>

                    <div class="review-guideline">

                        <span>★</span>

                        <div>

                            <strong>Share Honest Feedback</strong>

                            <p>
                                Tell us what you enjoyed
                                about your order.
                            </p>

                        </div>

                    </div>

                    <div class="review-guideline">

                        <span>✓</span>

                        <div>

                            <strong>Verified Reviews</strong>

                            <p>
                                Reviews are available only
                                for delivered purchases.
                            </p>

                        </div>

                    </div>

                    <div class="review-guideline">

                        <span>♛</span>

                        <div>

                            <strong>Improve Royal Feast</strong>

                            <p>
                                Your feedback helps us
                                improve your dining experience.
                            </p>

                        </div>

                    </div>

                    <a class="review-outline-button full-width"
                       href="<%= context %>/my-reviews">

                        View My Reviews →

                    </a>

                </section>

            </aside>

        </div>

        <p class="review-footer-note">
            ✦ EXCEPTIONAL TASTE · ROYAL EXPERIENCE ✦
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
               href="<%= context %>/home">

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

            <a href="<%= context %>/home">Home</a>

            <a href="<%= context %>/restaurants">
                Restaurants
            </a>

            <a href="<%= context %>/menu">
                Our Menu
            </a>

            <a href="<%= context %>/cart">
                My Cart
            </a>

        </div>


        <!-- MY ACCOUNT -->

        <div class="rf-footer-column">

            <h3>My Account</h3>

            <a href="<%= context %>/profile">
                My Profile
            </a>

            <a href="<%= context %>/my-orders">
                My Orders
            </a>

            <a href="<%= context %>/favourites">
                My Favourites
            </a>

            <a href="<%= context %>/my-reviews">
                My Reviews
            </a>

            <a href="<%= context %>/payment-history">
                Payment History
            </a>

        </div>


        <!-- ROYAL SIGNATURE -->

        <div class="rf-footer-signature rf-pointer">

            <span class="rf-signature-icon">★</span>

            <span class="rf-footer-subtitle">

                YOUR VOICE MATTERS

            </span>

            <h3>Every Review Inspires Us.</h3>

            <p>

                Your valuable feedback helps us make
                every royal feast more extraordinary.

            </p>

            <a class="rf-footer-offer"
               href="<%= context %>/my-orders">

                Explore My Orders →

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

<script src="<%= context %>/assets/js/royal-pointer.js"></script>

<script src="<%= context %>/assets/js/royal-reviews.js"></script>

</body>

</html>