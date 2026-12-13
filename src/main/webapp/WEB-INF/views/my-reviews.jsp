<%@ page contentType="text/html; charset=UTF-8"
    pageEncoding="UTF-8"
    import="java.util.*,com.food.model.*,com.food.util.ReviewSecurity" %>

<%!
    // Prevent HTML injection
    String esc(String value) {

        return ReviewSecurity.escape(value);
    }


    // Generate star rating
    String stars(int rating) {

        int safeRating = Math.max(
            0, Math.min(5, rating)
        );

        return "★".repeat(safeRating)
             + "☆".repeat(5 - safeRating);
    }
%>

<%
    // ==========================================
    // RETRIEVE RESTAURANT AND FOOD REVIEWS
    // ==========================================

    List<RestaurantReview> restaurantReviews =

        (List<RestaurantReview>)
            request.getAttribute("restaurantReviews");


    List<FoodReview> foodReviews =

        (List<FoodReview>)
            request.getAttribute("foodReviews");


    if (restaurantReviews == null ||
        foodReviews == null) {

        response.sendRedirect(

            request.getContextPath() + "/profile"

        );

        return;
    }


    String context = request.getContextPath();


    // ==========================================
    // PART A SUCCESS MESSAGE
    // ==========================================

    String success =

        (String) request.getAttribute("reviewSuccess");


    // ==========================================
    // PART B EDIT AND DELETE SUCCESS MESSAGE
    // ==========================================

    String managementSuccess =

        (String) session.getAttribute(
            "reviewManagementSuccess"
        );


    if (managementSuccess != null) {

        session.removeAttribute(
            "reviewManagementSuccess"
        );

        success = managementSuccess;
    }
%>

<!DOCTYPE html>

<html lang="en">

<head>

    <meta charset="UTF-8">

    <meta name="viewport"
          content="width=device-width, initial-scale=1.0">

    <title>Royal Feast | My Reviews</title>

    <link rel="stylesheet"
          href="<%= context %>/assets/css/reviews.css">
          <link rel="stylesheet"
      href="<%= context %>/assets/css/royal-navigation.css">

</head>

<body class="rf-reviews-page rf-my-reviews">

    <!-- =====================================
         NAVIGATION BAR
    ====================================== -->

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


    <!-- =====================================
         MAIN REVIEW CONTAINER
    ====================================== -->

    <main class="review-container">


        <!-- PAGE HEADING -->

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

            ✦ YOUR ROYAL EXPERIENCES ✦

        </span>

        <div class="rf-banner-stars"
             aria-hidden="true">

            <span>★</span>
            <span>★</span>
            <span>★</span>
            <span>★</span>
            <span>★</span>

        </div>

        <h1>My Ratings <span>&amp; Reviews</span></h1>

        <p>

            Every review tells a royal story.
            Explore and manage your memorable
            dining experiences.

        </p>

        <div class="rf-review-divider">

            ───── ♛ ─────

        </div>

        <a class="review-outline-button"
           href="<%= context %>/profile">

            ← Back to My Profile

        </a>

        <a class="review-gold-button"
           href="<%= context %>/my-orders">

            Rate More Orders →

        </a>

    </div>

    <span class="rf-review-caption">

        YOUR VOICE · YOUR ROYAL EXPERIENCE

    </span>

</section>


        <!-- =====================================
             SUCCESS NOTIFICATION
        ====================================== -->

        <% if (success != null) { %>

            <div class="review-alert success-alert"
                 role="status">

                ✓ <%= esc(success) %>

            </div>

        <% } %>


        <!-- =====================================
             REVIEW STATISTICS
        ====================================== -->

        <div class="review-stat-grid">


            <!-- TOTAL REVIEWS -->

            <div 
"class=""review-card""">

                <span class="review-stat-icon">

                    ★

                </span>

                <div>

                    <p>Total Reviews</p>

                    <strong>

                        <%= restaurantReviews.size()
                            + foodReviews.size() %>

                    </strong>

                </div>

            </div>


            <!-- RESTAURANT REVIEW COUNT -->

            <div class="review-stat">

                <span class="review-stat-icon">

                    ♜

                </span>

                <div>

                    <p>Restaurant Reviews</p>

                    <strong>

                        <%= restaurantReviews.size() %>

                    </strong>

                </div>

            </div>


            <!-- FOOD REVIEW COUNT -->

            <div class="review-stat">

                <span class="review-stat-icon">

                    ♛

                </span>

                <div>

                    <p>Food Reviews</p>

                    <strong>

                        <%= foodReviews.size() %>

                    </strong>

                </div>

            </div>

        </div>


        <!-- =====================================
             REVIEW NAVIGATION
        ====================================== -->

        <div class="review-navigation rf-pointer">

            <a class="review-outline-button"
               href="#restaurant-reviews">

                Restaurant Reviews

            </a>

            <a class="review-outline-button"
               href="#food-reviews">

                Food Reviews

            </a>

            <a class="review-gold-button"
               href="<%= context %>/my-orders">

                Rate More Orders →

            </a>

        </div>


        <!-- =====================================
             RESTAURANT REVIEWS SECTION
        ====================================== -->

        <section id="restaurant-reviews"
                 class="reviews-section">

            <h2>Your Restaurant Reviews</h2>


            <!-- EMPTY RESTAURANT REVIEWS -->

            <% if (restaurantReviews.isEmpty()) { %>

                <div class="review-empty">

                    <span>☆</span>

                    <h3>No Restaurant Reviews Yet</h3>

                    <p>

                        Rate a restaurant from your
                        delivered orders.

                    </p>

                    <a class="review-outline-button review-empty-action"
                       href="<%= context %>/my-orders">

                        Explore My Orders →

                    </a>

                </div>


            <% } else { %>

                <div class="review-history-grid">


                    <!-- RESTAURANT REVIEW LOOP -->

                    <% for (RestaurantReview review :
                            restaurantReviews) { %>


                        <article class="review-card rf-pointer">


                            <!-- REVIEW TYPE AND VERIFIED LABEL -->

                            <div class="review-card-heading">

                                <span class="review-eyebrow">

                                    RESTAURANT REVIEW

                                </span>

                                <span class="reviewed-label">

                                    ✓ Verified

                                </span>

                            </div>


                            <!-- RESTAURANT NAME -->

                            <h2>

                                <%= esc(
                                    review.restaurantName()
                                ) %>

                            </h2>


                            <!-- ORDER REFERENCE -->

                            <p class="review-order-reference">

                                #<%= String.format(
                                    "RF-%04d",
                                    review.orderId()
                                ) %>

                            </p>


                            <!-- SAVED STAR RATING -->

                            <div class="saved-stars"
                                 aria-label="<%= review.rating() %> out of 5 stars">

                                <%= stars(review.rating()) %>

                                <small>

                                    <%= review.rating() %>/5

                                </small>

                            </div>


                            <!-- SAVED REVIEW TEXT -->

                            <p class="saved-review-text"><%=

                                review.reviewText() == null ||

                                review.reviewText().isBlank()

                                ? "Rating submitted without a comment."

                                : esc(review.reviewText())

                            %></p>


                            <!-- REVIEW DATE -->

                            <p class="review-date">

                                Reviewed:

                                <%= review.createdDate() %>

                            </p>


                            <!-- =================================
                                 PART B PUBLIC RESTAURANT REVIEWS
                            ================================== -->

                            <a class="review-public-link"

                               href="<%= context %>/public-reviews?type=RESTAURANT&amp;id=<%= review.restaurantId() %>">

                                ★ View Restaurant Reviews →

                            </a>


                            <!-- =================================
                                 PART B EDIT AND DELETE ACTIONS
                            ================================== -->

                            <div class="review-actions">


                                <!-- EDIT RESTAURANT REVIEW -->

                                <a class="review-outline-button"

                                   href="<%= context %>/edit-review?type=RESTAURANT&amp;reviewId=<%= review.reviewId() %>">

                                    ✎ Edit Review

                                </a>


                                <!-- DELETE RESTAURANT REVIEW -->

                                <a class="review-danger-button"

                                   href="<%= context %>/delete-review?type=RESTAURANT&amp;reviewId=<%= review.reviewId() %>">

                                    × Delete Review

                                </a>

                            </div>

                        </article>

                    <% } %>

                </div>

            <% } %>

        </section>


        <!-- =====================================
             FOOD REVIEWS SECTION
        ====================================== -->

        <section id="food-reviews"
                 class="reviews-section">

            <h2>Your Food Reviews</h2>


            <!-- EMPTY FOOD REVIEWS -->

            <% if (foodReviews.isEmpty()) { %>

                <div class="review-empty rf-pointer">

                    <span>☆</span>

                    <h3>No Food Reviews Yet</h3>

                    <p>

                        Share your experience with
                        your favourite delicacies.

                    </p>

                    <a class="review-outline-button review-empty-action"

                       href="<%= context %>/my-orders">

                        Explore My Orders →

                    </a>

                </div>


            <% } else { %>

                <div class="review-history-grid">


                    <!-- FOOD REVIEW LOOP -->

                    <% for (FoodReview review :
                            foodReviews) { %>


                        <article class="review-card">


                            <!-- REVIEW TYPE AND VERIFIED LABEL -->

                            <div class="review-card-heading">

                                <span class="review-eyebrow">

                                    FOOD REVIEW

                                </span>

                                <span class="reviewed-label">

                                    ✓ Verified

                                </span>

                            </div>


                            <!-- FOOD ITEM NAME -->

                            <h2>

                                <%= esc(review.itemName()) %>

                            </h2>


                            <!-- RESTAURANT AND ORDER REFERENCE -->

                            <p class="review-order-reference">

                                <%= esc(
                                    review.restaurantName()
                                ) %>

                                · #<%= String.format(

                                    "RF-%04d",
                                    review.orderId()

                                ) %>

                            </p>


                            <!-- SAVED FOOD RATING -->

                            <div class="saved-stars"

                                 aria-label="<%= review.rating() %> out of 5 stars">

                                <%= stars(review.rating()) %>

                                <small>

                                    <%= review.rating() %>/5

                                </small>

                            </div>


                            <!-- SAVED FOOD REVIEW TEXT -->

                            <p class="saved-review-text"><%=

                                review.reviewText() == null ||

                                review.reviewText().isBlank()

                                ? "Rating submitted without a comment."

                                : esc(review.reviewText())

                            %></p>


                            <!-- REVIEW DATE -->

                            <p class="review-date">

                                Reviewed:

                                <%= review.createdDate() %>

                            </p>


                            <!-- =================================
                                 PART B PUBLIC FOOD REVIEWS
                            ================================== -->

                            <a class="review-public-link"

                               href="<%= context %>/public-reviews?type=FOOD&amp;id=<%= review.menuId() %>">

                                ★ View Food Reviews →

                            </a>


                            <!-- =================================
                                 PART B EDIT AND DELETE ACTIONS
                            ================================== -->

                            <div class="review-actions">


                                <!-- EDIT FOOD REVIEW -->

                                <a class="review-outline-button"

                                   href="<%= context %>/edit-review?type=FOOD&amp;reviewId=<%= review.reviewId() %>">

                                    ✎ Edit Review

                                </a>


                                <!-- DELETE FOOD REVIEW -->

                                <a class="review-danger-button"

                                   href="<%= context %>/delete-review?type=FOOD&amp;reviewId=<%= review.reviewId() %>">

                                    × Delete Review

                                </a>

                            </div>

                        </article>

                    <% } %>

                </div>

            <% } %>

        </section>


        <!-- =====================================
             FOOTER NOTE
        ====================================== -->

        <p class="review-footer-note">

            ✦ YOUR FEEDBACK · OUR INSPIRATION ✦

        </p>

    </main>


    <!-- =====================================
         FOOTER
    ====================================== -->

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

</body>

</html>