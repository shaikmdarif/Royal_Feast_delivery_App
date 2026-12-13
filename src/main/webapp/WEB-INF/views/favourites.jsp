<%@ page contentType="text/html; charset=UTF-8"
    pageEncoding="UTF-8"
    import="java.util.*,com.food.model.*,com.food.util.FavouriteSecurity" %>

<%!
    String esc(String value) {

        return FavouriteSecurity.escape(value);
    }
%>

<%
    List<FavouriteFood> foods =

        (List<FavouriteFood>)
            request.getAttribute("favouriteFoods");

    List<FavouriteRestaurant> restaurants =

        (List<FavouriteRestaurant>)
            request.getAttribute("favouriteRestaurants");

    if (foods == null) {

        foods = Collections.emptyList();
    }

    if (restaurants == null) {

        restaurants = Collections.emptyList();
    }

    String activeTab =

        (String) request.getAttribute("activeTab");

    String token =

        (String) request.getAttribute("favouriteToken");

    String successMessage =

        (String) request.getAttribute("favouriteSuccess");

    String errorMessage =

        (String) request.getAttribute("favouriteError");
%>

<!DOCTYPE html>
<html lang="en">

<head>

    <meta charset="UTF-8">

    <meta name="viewport"
          content="width=device-width, initial-scale=1.0">

    <title>Royal Feast | My Favourites</title>

    <link rel="stylesheet"
          href="${pageContext.request.contextPath}/assets/css/favourites.css">
          
          <link rel="stylesheet"
      href="${pageContext.request.contextPath}/assets/css/royal-navigation.css">

</head>

<body class="rf-favourites-page">

    <!-- NAVIGATION BAR -->

   <!-- ==========================================
     PREMIUM ROYAL NAVIGATION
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

        <a href="${pageContext.request.contextPath}/favourites"
           class="active"
           aria-current="page">

            ♥ My Favourites

        </a>

        <a href="${pageContext.request.contextPath}/customer/dashboard">
            Dashboard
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


    <main class="fav-container">


        <!-- PAGE HEADING -->

        <!-- ==========================================
     CINEMATIC FAVOURITES BANNER
=========================================== -->

<section class="fav-page-heading rf-fav-banner rf-pointer"
         aria-labelledby="fav-title">

    <div class="rf-fav-banner-image"
         aria-hidden="true"></div>

    <div class="rf-fav-banner-overlay"
         aria-hidden="true"></div>

    <div class="rf-fav-banner-light"
         aria-hidden="true"></div>

    <span class="rf-fav-particle particle-one"
          aria-hidden="true">✦</span>

    <span class="rf-fav-particle particle-two"
          aria-hidden="true">♡</span>

    <span class="rf-fav-particle particle-three"
          aria-hidden="true">✧</span>

    <span class="rf-fav-particle particle-four"
          aria-hidden="true">✦</span>

    <div class="rf-fav-banner-content">

        <span class="fav-eyebrow">

            ✦ YOUR PERSONAL ROYAL COLLECTION ✦

        </span>

        <div class="rf-fav-hero-heart"
             aria-hidden="true">

            ♡

        </div>

        <h1 id="fav-title">

            My <span>Favourites</span>

        </h1>

        <p>

            Keep your favourite flavours close to your heart.
            Rediscover the dishes and destinations you love.

        </p>

        <div class="rf-fav-divider"
             aria-hidden="true">

            <span></span>

            ♛

            <span></span>

        </div>

        <div class="rf-fav-banner-buttons">

            <a href="${pageContext.request.contextPath}/menu">

                Explore Royal Menu →

            </a>

            <a href="${pageContext.request.contextPath}/restaurants">

                Discover Restaurants →

            </a>

        </div>

    </div>

    <span class="rf-fav-banner-caption">

        YOUR TASTE · YOUR COLLECTION · YOUR ROYAL EXPERIENCE

    </span>

</section>


        <!-- SUCCESS MESSAGE -->

        <% if (successMessage != null) { %>

            <div class="fav-alert fav-alert-success"
                 role="status">

                <span class="fav-alert-icon">✓</span>

                <div>

                    <strong>Royal Collection Updated!</strong>

                    <p><%= esc(successMessage) %></p>

                </div>

            </div>

        <% } %>


        <!-- ERROR MESSAGE -->

        <% if (errorMessage != null) { %>

            <div class="fav-alert fav-alert-error"
                 role="alert">

                <span class="fav-alert-icon">⚠</span>

                <div>

                    <strong>Attention Required</strong>

                    <p><%= esc(errorMessage) %></p>

                    <a href="${pageContext.request.contextPath}/cart">

                        Review My Cart →

                    </a>

                </div>

            </div>

        <% } %>


        <!-- STATISTICS -->

        <section class="fav-stats">

            <div class="fav-stat-card rf-pointer">

                <span class="fav-stat-icon">♡</span>

                <div>

                    <span>Favourite Foods</span>

                    <strong><%= foods.size() %></strong>

                </div>

            </div>

            <div class="fav-stat-card rf-pointer">

                <span class="fav-stat-icon">♜</span>

                <div>

                    <span>Favourite Restaurants</span>

                    <strong><%= restaurants.size() %></strong>

                </div>

            </div>

            <div class="fav-stat-card rf-pointer">

                <span class="fav-stat-icon">♛</span>

                <div>

                    <span>Total Saved</span>

                    <strong>

                        <%= foods.size() +
                            restaurants.size() %>

                    </strong>

                </div>

            </div>

        </section>


        <!-- FILTER TABS -->

        <nav class="fav-tabs"
             aria-label="Favourite categories">

            <a class="fav-tab
                <%= "foods".equals(activeTab)
                    ? "selected" : "" %>"

               href="${pageContext.request.contextPath}/favourites?tab=foods">

                ♡ Favourite Foods

            </a>

            <a class="fav-tab
                <%= "restaurants".equals(activeTab)
                    ? "selected" : "" %>"

               href="${pageContext.request.contextPath}/favourites?tab=restaurants">

                ♜ Favourite Restaurants

            </a>

        </nav>


        <!-- FAVOURITE FOODS -->

        <% if ("foods".equals(activeTab)) { %>

            <div class="fav-section-heading">

                <h2>Your Favourite Selections</h2>

                <span>

                    <%= foods.size() %> saved food(s)

                </span>

            </div>


            <% if (foods.isEmpty()) { %>

                <section class="fav-empty">

                    <div class="fav-empty-icon">♡</div>

                    <h2>Your Collection Awaits</h2>

                    <p>

                        You haven't saved any favourite food yet.
                        Explore our royal menu and discover
                        your next favourite dish.

                    </p>

                    <a class="fav-gold-button"
                       href="${pageContext.request.contextPath}/menu">

                        Explore Royal Menu →

                    </a>

                </section>

            <% } else { %>

                <section class="fav-grid">

                    <% for (FavouriteFood food : foods) { %>

                        <article class="fav-card">

                            <!-- FOOD IMAGE -->

                            <div class="fav-image-wrap">

                                <% if (food.getImagePath() != null &&
                                       !food.getImagePath().isBlank()) { %>

                                    <img class="fav-image"

                                         src="${pageContext.request.contextPath}/<%= esc(food.getImagePath()) %>"

                                         alt="<%= esc(food.getItemName()) %>">

                                <% } else { %>

                                    <div class="fav-image-placeholder">

                                        ♛

                                    </div>

                                <% } %>


                                <!-- REMOVE HEART -->

                                <form class="fav-heart-form"

                                      action="${pageContext.request.contextPath}/favourite-action"

                                      method="post">

                                    <input type="hidden"
                                           name="csrfToken"
                                           value="<%= esc(token) %>">

                                    <input type="hidden"
                                           name="action"
                                           value="remove-food">

                                    <input type="hidden"
                                           name="targetId"
                                           value="<%= food.getMenuId() %>">

                                    <button type="submit"
                                            class="fav-heart"
                                            title="Remove favourite food"
                                            aria-label="Remove favourite food">

                                        ♥ 

                                    </button>

                                </form>

                            </div>


                            <!-- FOOD INFORMATION -->

                            <div class="fav-card-content">

                                <span class="fav-eyebrow">

                                    ✦ ROYAL SELECTION

                                </span>

                                <h3>

                                    <%= esc(food.getItemName()) %>

                                </h3>

                                <p class="fav-restaurant-name">

                                    ♜ <%= esc(food.getRestaurantName()) %>

                                </p>

                                <div class="fav-price-row">

                                    <strong class="fav-price">

                                        ₹<%= food.getPrice() %>

                                    </strong>

                                    <% if (food.isOrderable()) { %>

                                        <span class="fav-availability available">

                                            ✓ Available

                                        </span>

                                    <% } else { %>

                                        <span class="fav-availability unavailable">

                                            Currently Unavailable

                                        </span>

                                    <% } %>

                                </div>


                                <!-- AVAILABILITY INFORMATION -->

                                <% if (!food.isRestaurantActive()) { %>

                                    <p class="fav-unavailable-note">

                                        This restaurant is currently
                                        unavailable for ordering.

                                    </p>

                                <% } else if (!food.isOrderable()) { %>

                                    <p class="fav-unavailable-note">

                                        This dish is temporarily unavailable.

                                    </p>

                                <% } %>


                                <!-- ADD TO CART FORM -->

                                <form

                                    action="${pageContext.request.contextPath}/favourite-cart"

                                    method="post">

                                    <input type="hidden"
                                           name="csrfToken"
                                           value="<%= esc(token) %>">

                                    <input type="hidden"
                                           name="menuId"
                                           value="<%= food.getMenuId() %>">

                                    <button type="submit"
                                            class="fav-gold-button"

                                            <%= food.isOrderable()
                                                ? "" : "disabled" %>>

                                        <%= food.isOrderable()
                                            ? "Add to Cart +"
                                            : "Currently Unavailable" %>

                                    </button>

                                </form>


                                <!-- EXPLORE RESTAURANT -->

                                <a class="fav-outline-button"

                                   href="${pageContext.request.contextPath}/menu?restaurantId=<%= food.getRestaurantId() %>">

                                    Explore Restaurant →

                                </a>

                            </div>

                        </article>

                    <% } %>

                </section>

            <% } %>


        <!-- FAVOURITE RESTAURANTS -->

        <% } else { %>

            <div class="fav-section-heading">

                <h2>Your Favourite Restaurants</h2>

                <span>

                    <%= restaurants.size() %> saved restaurant(s)

                </span>

            </div>


            <% if (restaurants.isEmpty()) { %>

                <section class="fav-empty">

                    <div class="fav-empty-icon">♜</div>

                    <h2>Discover Your Royal Destinations</h2>

                    <p>

                        Save your favourite restaurants
                        and enjoy your preferred dining
                        experience anytime.

                    </p>

                    <a class="fav-gold-button"
                       href="${pageContext.request.contextPath}/restaurants">

                        Discover Restaurants →

                    </a>

                </section>

            <% } else { %>

                <section class="fav-grid">

                    <% for (FavouriteRestaurant restaurant :
                            restaurants) { %>

                        <article class="fav-card">

                            <div class="fav-image-wrap">

                                <% if (restaurant.getImagePath() != null &&
                                       !restaurant.getImagePath().isBlank()) { %>

                                    <img class="fav-image"

                                         src="${pageContext.request.contextPath}/<%= esc(restaurant.getImagePath()) %>"

                                         alt="<%= esc(restaurant.getName()) %>">

                                <% } else { %>

                                    <div class="fav-image-placeholder">

                                        ♛

                                    </div>

                                <% } %>


                                <!-- REMOVE RESTAURANT -->

                                <form class="fav-heart-form"

                                      action="${pageContext.request.contextPath}/favourite-action"

                                      method="post">

                                    <input type="hidden"
                                           name="csrfToken"
                                           value="<%= esc(token) %>">

                                    <input type="hidden"
                                           name="action"
                                           value="remove-restaurant">

                                    <input type="hidden"
                                           name="targetId"
                                           value="<%= restaurant.getRestaurantId() %>">

                                    <button type="submit"
                                            class="fav-heart"
                                            title="Remove favourite restaurant"
                                            aria-label="Remove favourite restaurant">

                                        ♥

                                    </button>

                                </form>

                            </div>


                            <div class="fav-card-content">

                                <span class="fav-eyebrow">

                                    ✦ ROYAL DESTINATION

                                </span>

                                <h3>

                                    <%= esc(restaurant.getName()) %>

                                </h3>

                                <p class="fav-restaurant-name">

                                    <%= esc(restaurant.getCuisineType()) %>

                                </p>

                                <div class="fav-restaurant-meta">

                                    <span>

                                        ★ <%= restaurant.getRating() == null
                                            ? "Not rated"
                                            : restaurant.getRating() %>

                                    </span>

                                    <span>

                                        ◷ <%= restaurant.getDeliveryTime() %> min

                                    </span>

                                </div>

                                <p class="fav-address">

                                    ⌖ <%= esc(restaurant.getAddress()) %>

                                </p>


                                <% if (restaurant.isActive()) { %>

                                    <span class="fav-availability available">

                                        ✓ Available for Ordering

                                    </span>

                                    <a class="fav-gold-button"

                                       href="${pageContext.request.contextPath}/menu?restaurantId=<%= restaurant.getRestaurantId() %>">

                                        Explore Menu →

                                    </a>

                                <% } else { %>

                                    <span class="fav-availability unavailable">

                                        Currently Unavailable

                                    </span>

                                    <button class="fav-gold-button"
                                            type="button"
                                            disabled>

                                        Restaurant Unavailable

                                    </button>

                                <% } %>

                            </div>

                        </article>

                    <% } %>

                </section>

            <% } %>

        <% } %>


        <!-- ROYAL MESSAGE -->

        <div class="fav-royal-message">

            <span>♛</span>

            <div>

                <h3>Your Taste. Your Royal Collection.</h3>

                <p>

                    Every favourite tells a delicious story.
                    Discover extraordinary flavours with
                    Royal Feast.

                </p>

            </div>

        </div>


        <p class="fav-secure-note">

            ✦ FAVOURITE FOOD · ROYAL EXPERIENCE ✦

        </p>

    </main>


    <!-- FOOTER -->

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

            <p>Every favourite tells a delicious story.</p>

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

        <!-- ACCOUNT -->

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

            <a href="${pageContext.request.contextPath}/my-reviews">
                My Reviews
            </a>

            <a href="${pageContext.request.contextPath}/payment-history">
                Payment History
            </a>

        </div>

        <!-- ROYAL SIGNATURE -->

        <div class="rf-footer-signature rf-pointer">

            <span class="rf-signature-icon">♡</span>

            <span class="rf-footer-subtitle">

                MADE FOR YOUR ROYAL TASTE

            </span>

            <h3>Love Every Bite.</h3>

            <p>

                Enjoy your favourite dishes
                with exclusive royal savings.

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