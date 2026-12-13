
<%@ page language="java"
    contentType="text/html; charset=UTF-8"
    pageEncoding="UTF-8" %>

<%@ page import="java.util.List" %>
<%@ page import="com.food.model.Restaurant" %>
<%@ page import="com.food.model.User" %>

<%@ page import="java.util.Map" %>
<%@ page import="java.util.Locale" %>
<%@ page import="com.food.model.RatingSummary" %>

<%!
    // Escape text before displaying it in HTML
    private String escape(String value) {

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
    User currentUser =
        (User) session.getAttribute("currentUser");

    if (currentUser == null) {

        response.sendRedirect(
            request.getContextPath() + "/login"
        );

        return;
    }

    List<Restaurant> restaurants =
        (List<Restaurant>) request.getAttribute("restaurants");

    String keyword =
        (String) request.getAttribute("keyword");

    String selectedCuisine =
        (String) request.getAttribute("selectedCuisine");

    String contextPath = request.getContextPath();
%>

<%@ page import="java.util.Set,java.util.Collections" %>

<%
    Set<Integer> savedRestaurantIds =

        (Set<Integer>)
            request.getAttribute("favouriteRestaurantIds");

    if (savedRestaurantIds == null) {

        savedRestaurantIds = Collections.emptySet();
    }

    String restaurantFavouriteToken =

        (String) request.getAttribute("favouriteToken");
%>

<%
    Map<Integer, RatingSummary> restaurantRatings =
        (Map<Integer, RatingSummary>)
            request.getAttribute("restaurantRatings");

    boolean ratingsLoadFailed =
        Boolean.TRUE.equals(
            request.getAttribute("ratingsLoadFailed")
        );
%>

<!DOCTYPE html>
<html lang="en">

<head>

    <meta charset="UTF-8">

    <meta name="viewport"
          content="width=device-width, initial-scale=1.0">

    <title>Royal Feast | Restaurants</title>

    <link rel="stylesheet"
          href="${pageContext.request.contextPath}/assets/css/restaurants.css">
          
          <link rel="stylesheet"
      href="${pageContext.request.contextPath}/assets/css/royal-navigation.css">

</head>

<body>

<!-- ================= NAVIGATION ================= -->
<% boolean rfMenuPage = false; %>

<header class="navbar rf-navbar rf-pointer">

    <!-- ROYAL LOGO -->

    <a href="${pageContext.request.contextPath}/home"
       class="brand rf-brand">

        <span class="rf-crown">♛</span>

        <span class="rf-brand-text">

            <span class="rf-brand-name">
                ROYAL <strong>FEAST</strong>
            </span>

            <small>LUXURY DINING EXPERIENCE</small>

        </span>

    </a>


    <!-- NAVIGATION LINKS -->

    <nav class="nav-links rf-nav-links"
         aria-label="Main navigation">

        <a href="${pageContext.request.contextPath}/home">
            Home
        </a>

        <a href="${pageContext.request.contextPath}/restaurants"
           class="<%= !rfMenuPage ? "active" : "" %>"
           <%= !rfMenuPage ? "aria-current=\"page\"" : "" %>>
            Restaurants
        </a>

        <a href="${pageContext.request.contextPath}/menu"
           class="<%= rfMenuPage ? "active" : "" %>"
           <%= rfMenuPage ? "aria-current=\"page\"" : "" %>>
            Menu
        </a>

        <a href="${pageContext.request.contextPath}/favourites">
             Favourites
        </a>

        <a href="${pageContext.request.contextPath}/customer/dashboard">
            Dashboard
        </a>

    </nav>


    <!-- CUSTOMER ACTIONS -->

    <div class="user-actions rf-user-actions">

        <a class="rf-cart-link"
           href="${pageContext.request.contextPath}/cart">
            Cart
        </a>

        <details class="rf-account">

            <summary>

                <span class="rf-user-icon">♙</span>

                <span class="rf-account-label">
                    My Account
                </span>

                <span class="rf-arrow">▾</span>

            </summary>

            <div class="rf-account-dropdown">

                <div class="rf-account-heading">

                    <small>WELCOME TO ROYAL FEAST</small>

                    <strong>
                        <%= escape(currentUser.getUsername()) %>
                    </strong>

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

                <a href="${pageContext.request.contextPath}/coupons">
                    ♛ Royal Offers
                </a>

                <a href="${pageContext.request.contextPath}/payment-history">
                    ₹ Payment History
                </a>

                <a href="${pageContext.request.contextPath}/customer/dashboard">
                    ◈ Dashboard
                </a>

            </div>

        </details>


        <!-- LOGOUT -->

        <form action="${pageContext.request.contextPath}/logout"
              method="post"
              class="rf-logout-form">

            <button type="submit"
                    class="logout-btn rf-logout">
                Logout
            </button>

        </form>

    </div>

</header>

<!-- ================= HERO SECTION ================= -->
<section class="hero restaurant-hero">

    <div class="hero-overlay"></div>

    <span class="hero-float hero-float-1">✦</span>
    <span class="hero-float hero-float-2">✧</span>
    <span class="hero-float hero-float-3">✦</span>

    <div class="hero-content">

        <span class="eyebrow">
            ✦ A ROYAL CULINARY EXPERIENCE ✦
        </span>

        <h1>
            Discover <span>Royal Dining</span>
        </h1>

        <p>
            Exceptional flavours, exquisite cuisines and
            unforgettable dining experiences delivered to you.
        </p>

        <div class="hero-divider">
            ───── ♛ ─────
        </div>

    </div>

    <span class="hero-caption">
        EXCEPTIONAL TASTE · ROYAL DINING · PREMIUM EXPERIENCE
    </span>

</section>


<!-- ================= MAIN CONTENT ================= -->

<main class="main-container">

    <!-- SEARCH AND FILTER -->

    <section class="search-section">

        <form action="${pageContext.request.contextPath}/restaurants"
              method="get"
              class="search-form">

            <div class="search-input">

                <span>⌕</span>

                <input type="search"
                       name="keyword"
                       placeholder="Search restaurants or cuisines..."
                       value="<%= escape(keyword) %>">

            </div>

            <select name="cuisine"
                    aria-label="Filter by cuisine">

                <option value="">
                    All Cuisines
                </option>

                <option value="North Indian"
                    <%= "North Indian".equals(selectedCuisine)
                        ? "selected" : "" %>>
                    North Indian
                </option>

                <option value="South Indian"
                    <%= "South Indian".equals(selectedCuisine)
                        ? "selected" : "" %>>
                    South Indian
                </option>

                <option value="Italian"
                    <%= "Italian".equals(selectedCuisine)
                        ? "selected" : "" %>>
                    Italian
                </option>

                <option value="Healthy Food"
                    <%= "Healthy Food".equals(selectedCuisine)
                        ? "selected" : "" %>>
                    Healthy Food
                </option>

            </select>

            <button type="submit" class="search-btn">
                Search
            </button>

            <a href="${pageContext.request.contextPath}/restaurants"
               class="reset-btn">

                Reset

            </a>

        </form>

    </section>


    <!-- CUISINE QUICK FILTERS -->

    <section class="cuisine-filters">

        <a href="${pageContext.request.contextPath}/restaurants"
           class="filter-chip <%= selectedCuisine == null ||
                selectedCuisine.isEmpty() ? "selected" : "" %>">

            All Restaurants

        </a>

        <a href="${pageContext.request.contextPath}/restaurants?cuisine=North+Indian"
           class="filter-chip <%= "North Indian".equals(selectedCuisine)
                ? "selected" : "" %>">

            North Indian

        </a>

        <a href="${pageContext.request.contextPath}/restaurants?cuisine=South+Indian"
           class="filter-chip <%= "South Indian".equals(selectedCuisine)
                ? "selected" : "" %>">

            South Indian

        </a>

        <a href="${pageContext.request.contextPath}/restaurants?cuisine=Italian"
           class="filter-chip <%= "Italian".equals(selectedCuisine)
                ? "selected" : "" %>">

            Italian

        </a>

        <a href="${pageContext.request.contextPath}/restaurants?cuisine=Healthy+Food"
           class="filter-chip <%= "Healthy Food".equals(selectedCuisine)
                ? "selected" : "" %>">

            Healthy Food

        </a>

    </section>


    <!-- SECTION HEADING -->

    <section class="section-heading">

        <div>

            <span class="eyebrow">
                CURATED FOR YOUR TASTE
            </span>

            <h2>Featured Restaurants</h2>

        </div>

        <span class="restaurant-count">

            <%= restaurants == null ? 0 : restaurants.size() %>
            Restaurants Found

        </span>

    </section>


    <!-- ================= RESTAURANT CARDS ================= -->

    <section class="restaurant-grid">

        <% if (restaurants != null &&
               !restaurants.isEmpty()) {

            for (Restaurant restaurant : restaurants) {

            	String imagePath = restaurant.getImagePath();

            	if (imagePath == null || imagePath.trim().isEmpty()) {

            	    imagePath = "assets/images/restaurant-default.svg";

            	} else {

            	    imagePath = imagePath.trim();

            	    if (imagePath.startsWith("/")) {
            	        imagePath = imagePath.substring(1);
            	    }

            	    if (!imagePath.startsWith("assets/")) {
            	        imagePath = "assets/" + imagePath;
            	    }

            	    if (application.getResource("/" + imagePath) == null) {
            	        imagePath = "assets/images/restaurant-default.svg";
            	    }
            	}
        %>

        <article class="restaurant-card">

            <div class="restaurant-image">

                <img src="<%= contextPath %>/<%= escape(imagePath) %>"
     alt="<%= escape(restaurant.getName()) %>"
     loading="lazy">

                <span class="open-badge">
                    ● Available
                </span>

                <span class="rating-badge">

                    ★ <%= restaurant.getRating() %>

                </span>

            </div>
            
            <%
    boolean restaurantSaved =

        savedRestaurantIds.contains(
            restaurant.getRestaurantId()
        );
%>

<% if (restaurantFavouriteToken != null) { %>

    <form class="rf-favourite-form"

          action="${pageContext.request.contextPath}/favourite-action"

          method="post">

        <input type="hidden"

               name="csrfToken"

               value="<%= com.food.util.FavouriteSecurity.escape(restaurantFavouriteToken) %>">

        <input type="hidden"

               name="targetId"

               value="<%= restaurant.getRestaurantId() %>">

        <input type="hidden"

               name="action"

               value="<%= restaurantSaved
                   ? "remove-restaurant"
                   : "add-restaurant" %>">

        <button type="submit"

                class="rf-favourite-heart
                       <%= restaurantSaved ? "saved" : "" %>"

                title="<%= restaurantSaved
                    ? "Remove favourite restaurant"
                    : "Save favourite restaurant" %>"

                aria-label="<%= restaurantSaved
                    ? "Remove favourite restaurant"
                    : "Save favourite restaurant" %>">

            <%= restaurantSaved ? "♥" : "♡" %>

        </button>

    </form>

<% } else if (session.getAttribute("currentUser") == null) { %>

    <a class="rf-favourite-form rf-favourite-heart"

       href="${pageContext.request.contextPath}/login"

       title="Sign in to save restaurants"

       aria-label="Sign in to save restaurants">

        ♡

    </a>

<% } %>

            <div class="card-content">

                <span class="cuisine-label">

                    <%= escape(restaurant.getCuisineType()) %>

                </span>

                <h3>

                    <%= escape(restaurant.getName()) %>

                </h3>
                
                <%
    RatingSummary restaurantRating =
        restaurantRatings == null
            ? null
            : restaurantRatings.get(
                restaurant.getRestaurantId()
            );
%>

<div class="rf-rating-strip">

    <% if (ratingsLoadFailed) { %>

        <span class="rf-no-rating">
            Ratings temporarily unavailable
        </span>

    <% } else if (
        restaurantRating != null &&
        restaurantRating.hasReviews()
    ) { %>

        <span class="rf-rating-star">★</span>

        <strong class="rf-rating-value">

            <%= String.format(
                Locale.US,
                "%.1f",
                restaurantRating.getAverageRating()
            ) %>

        </strong>

        <span class="rf-review-count">

            (<%= restaurantRating.getTotalReviews() %>
            review(s))

        </span>

    <% } else { %>

        <span class="rf-rating-star">☆</span>

        <span class="rf-no-rating">
            Not rated yet
        </span>

    <% } %>

</div>

                <div class="restaurant-meta">

                    <span>

                        ◷ <%= restaurant.getDeliveryTime() %> mins

                    </span>

                    <span class="meta-divider"></span>

                    <span>Premium Dining</span>

                </div>

                <p class="restaurant-address">

                    ⚲ <%= escape(restaurant.getAddress()) %>

                </p>

                <div class="card-divider"></div>

                <a href="<%= contextPath %>/menu?restaurantId=<%= restaurant.getRestaurantId() %>"
                   class="menu-btn">

                    Explore Menu

                    <span>→</span>

                </a>
                
                <a class="rf-view-reviews"
   href="${pageContext.request.contextPath}/public-reviews?type=RESTAURANT&id=<%= restaurant.getRestaurantId() %>">

    ★ View Restaurant Reviews →

</a>

            </div>

        </article>

        <%  }

           } else { %>

        <!-- NO RESULTS -->

        <div class="empty-state">

            <div class="empty-icon">♛</div>

            <h2>No Restaurants Found</h2>

            <p>
                Try searching with another keyword
                or select a different cuisine.
            </p>

            <a href="${pageContext.request.contextPath}/restaurants"
               class="menu-btn">

                Explore All Restaurants →

            </a>

        </div>

        <% } %>

    </section>

</main>


<!-- ================= FOOTER ================= -->
<!-- ==========================================
     PREMIUM ROYAL FEAST FOOTER
=========================================== -->

<footer class="footer rf-footer rf-pointer">

    <div class="rf-footer-decoration rf-decoration-left"
         aria-hidden="true">
        ✧
    </div>

    <div class="rf-footer-decoration rf-decoration-right"
         aria-hidden="true">
        ✧
    </div>


    <!-- FOOTER HEADING -->

    <div class="rf-footer-divider"
         aria-hidden="true">

        <span></span>

        ♛

        <span></span>

    </div>


    <div class="rf-footer-grid">


        <!-- BRAND INFORMATION -->

        <div class="rf-footer-brand">

            <a href="${pageContext.request.contextPath}/home"
               class="rf-footer-logo">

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


        <!-- EXPLORE LINKS -->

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


        <!-- CUSTOMER LINKS -->

        <div class="rf-footer-column">

            <h3>My Account</h3>

            <a href="${pageContext.request.contextPath}/customer/dashboard">
                Dashboard
            </a>

            <a href="${pageContext.request.contextPath}/profile">
                My Profile
            </a>

            <a href="${pageContext.request.contextPath}/my-orders">
                My Orders
            </a>

            <a href="${pageContext.request.contextPath}/favourites">
                My Favourites
            </a>

            <a href="${pageContext.request.contextPath}/payment-history">
                Payment History
            </a>

        </div>


        <!-- ROYAL OFFERS -->

        <div class="rf-footer-signature rf-pointer">

            <span class="rf-signature-icon">♛</span>

            <span class="rf-footer-subtitle">
                YOUR EXCLUSIVE ROYAL SAVINGS
            </span>

            <h3>A Little More Royal.</h3>

            <p>
                Discover exclusive offers and enjoy
                extraordinary flavours with royal savings.
            </p>

            <a class="rf-footer-offer"
               href="${pageContext.request.contextPath}/coupons">

                Explore Royal Offers →

            </a>

        </div>

    </div>


    <!-- COPYRIGHT -->

    <div class="rf-footer-bottom">

        <p>
            © 2026 Royal Feast. All Rights Reserved.
        </p>

        <span>
            Crafted for your royal cravings ✦
        </span>

    </div>

</footer>

<script src="${pageContext.request.contextPath}/assets/js/royal-pointer.js"></script>


</body>
</html>
