<%@ page language="java"
    contentType="text/html; charset=UTF-8"
    pageEncoding="UTF-8"
    import="com.food.model.*,java.util.*" %>

<%!
    String esc(String s) {
        return s == null ? "" :
            s.replace("&", "&amp;")
             .replace("<", "&lt;")
             .replace(">", "&gt;")
             .replace("\"", "&quot;")
             .replace("'", "&#39;");
    }
%>

<%
    List<Restaurant> restaurants =
        (List<Restaurant>) request.getAttribute("restaurants");

    List<MenuItem> items =
        (List<MenuItem>) request.getAttribute("items");

    List<Category> categories =
        (List<Category>) request.getAttribute("categories");

    if (restaurants == null)
        restaurants = Collections.emptyList();

    if (items == null)
        items = Collections.emptyList();

    if (categories == null)
        categories = Collections.emptyList();

    User loggedInUser =
        (User) session.getAttribute("currentUser");

    boolean customer = loggedInUser != null &&
        "CUSTOMER".equals(loggedInUser.getRole());
%>

<!DOCTYPE html>
<html lang="en">

<head>

    <meta charset="UTF-8">

    <meta name="viewport"
          content="width=device-width, initial-scale=1.0">

    <title>Royal Feast | Luxury Food Delivery</title>

    <link rel="stylesheet"
          href="${pageContext.request.contextPath}/assets/css/style.css">

    <link rel="stylesheet"
          href="${pageContext.request.contextPath}/assets/css/home.css">

</head>

<body class="royal-home">

<!-- ======================================
     PREMIUM NAVIGATION BAR
======================================= -->

<header class="navbar home-navbar rf-pointer">

    <a href="${pageContext.request.contextPath}/home"
       class="logo home-logo">

        <span class="logo-icon">♛</span>

        <span>
            ROYAL <b>FEAST</b>
            <small>LUXURY DINING EXPERIENCE</small>
        </span>

    </a>

    <nav class="nav-links home-nav"
         aria-label="Main navigation">

        <a href="#home" class="active">Home</a>

        <a href="#restaurants">Restaurants</a>

        <a href="#specialties">Specialties</a>

        <a href="#about">About</a>

        <% if (customer) { %>

            <a href="${pageContext.request.contextPath}/favourites">
                 Favourites
            </a>

            <a href="${pageContext.request.contextPath}/my-orders">
                My Orders
            </a>

        <% } %>

    </nav>

    <div class="home-actions">

        <% if (loggedInUser == null) { %>

            <a class="secondary-btn"
               href="${pageContext.request.contextPath}/login">
                Sign In
            </a>

            <a class="primary-btn"
               href="${pageContext.request.contextPath}/register">
                Join Us
            </a>

        <% } else { %>

            <% if (customer) { %>

                <a class="home-cart"
                   href="${pageContext.request.contextPath}/cart">
                    Cart
                </a>

                <details class="home-account">

                    <summary>
                        My Account <span>▾</span>
                    </summary>

                    <div class="home-account-links">

                        <a href="${pageContext.request.contextPath}/customer/dashboard">
                            Dashboard
                        </a>

                        <a href="${pageContext.request.contextPath}/profile">
                            My Profile
                        </a>

                        <a href="${pageContext.request.contextPath}/coupons">
                            Royal Offers
                        </a>

                        <a href="${pageContext.request.contextPath}/payment-history">
                            Payment History
                        </a>

                    </div>

                </details>

            <% } %>

            <form action="${pageContext.request.contextPath}/logout"
                  method="post">

                <button type="submit" class="logout-btn">
                    Logout
                </button>

            </form>

        <% } %>

    </div>

</header>


<main>

<!-- ======================================
     CINEMATIC HERO SECTION
======================================= -->

<section class="hero rf-pointer" id="home">

    <div class="home-hero-image"
         aria-hidden="true"></div>

    <div class="hero-overlay"
         aria-hidden="true"></div>

    <div class="home-hero-spot"
         aria-hidden="true"></div>

    <div class="hero-content">

        <span class="eyebrow">
            ✦ A ROYAL DINING EXPERIENCE ✦
        </span>

        <h1>
            Taste The Art<br>
            Of <span>Royal Dining.</span>
        </h1>

        <p>
            Discover extraordinary flavours, exquisite dishes
            and unforgettable dining experiences.
            Delivered with elegance, right to your doorstep.
        </p>

        <div class="hero-buttons">

            <a href="#specialties" class="primary-btn">
                Explore Menu <span>→</span>
            </a>

            <a href="#restaurants" class="secondary-btn">
                Discover Restaurants
            </a>

        </div>

        <div class="hero-features">

            <div>
                <strong><%= restaurants.size() %></strong>
                <span>Restaurants</span>
            </div>

            <div>
                <strong><%= items.size() %></strong>
                <span>Delicacies</span>
            </div>

            <div>
                <strong>Fresh</strong>
                <span>Food choices</span>
            </div>

        </div>

    </div>

    <div class="hero-caption">
        <span></span>
        CRAFTED FOR THE LOVE OF FOOD
    </div>

    <a class="home-scroll"
       href="#about"
       aria-label="Explore the Royal Promise">
        ↓
    </a>

</section>


<!-- ======================================
     ANIMATED GOLDEN TEXT STRIP
======================================= -->

<div class="royal-ribbon"
     aria-label="Fresh flavours, royal taste, exceptional experience">

    <div aria-hidden="true">

        <span>
            ✦ FRESH FLAVOURS　　
            ✦ ROYAL TASTE　　
            ✦ EXCEPTIONAL EXPERIENCE　　
            ✦ CRAFTED WITH CARE　　
        </span>

        <span>
            ✦ FRESH FLAVOURS　　
            ✦ ROYAL TASTE　　
            ✦ EXCEPTIONAL EXPERIENCE　　
            ✦ CRAFTED WITH CARE　　
        </span>

    </div>

</div>


<!-- ======================================
     MORE THAN FOOD SECTION
======================================= -->

<section class="intro-section rf-pointer" id="about">

    <div class="home-ornament ornament-left"
         aria-hidden="true">✧</div>

    <div class="home-ornament ornament-right"
         aria-hidden="true">✧</div>

    <div class="section-heading">

        <span class="section-subtitle">
            ✦ THE ROYAL PROMISE ✦
        </span>

        <h2>
            More Than Food.
            <span>It's An Experience.</span>
        </h2>

        <div class="home-divider" aria-hidden="true">
            ──── ◆ ────
        </div>

        <p>
            Every meal tells a story. We bring together exceptional
            restaurants, authentic flavours and premium service
            to make every moment special.
        </p>

    </div>

    <div class="promise-grid">

        <div class="promise-card rf-pointer">

            <span class="promise-number">01</span>

            <div class="promise-icon">♛</div>

            <h3>Royal Quality</h3>

            <p>
                Exceptional food and carefully selected restaurants.
            </p>

        </div>

        <div class="promise-card rf-pointer">

            <span class="promise-number">02</span>

            <div class="promise-icon">✦</div>

            <h3>Fresh Flavours</h3>

            <p>
                Enjoy delicious meals prepared with care and passion.
            </p>

        </div>

        <div class="promise-card rf-pointer">

            <span class="promise-number">03</span>

            <div class="promise-icon">♨</div>

            <h3>Food Choices</h3>

            <p>
                Your favourite dishes delivered to your doorstep.
            </p>

        </div>

    </div>

</section>


<!-- ======================================
     FEATURED RESTAURANTS
======================================= -->

<section class="restaurants-section" id="restaurants">

    <div class="section-top">

        <div>

            <span class="section-subtitle">
                HANDPICKED FOR YOU
            </span>

            <h2>Featured <span>Restaurants</span></h2>

        </div>

        <a href="${pageContext.request.contextPath}/restaurants"
           class="view-link">
            Explore More →
        </a>

    </div>

    <div class="restaurant-grid">

        <% for (Restaurant r : restaurants) { %>

            <article class="restaurant-card">

                <div class="restaurant-image">

                    <img loading="lazy"
                         src="${pageContext.request.contextPath}/<%= esc(r.getImagePath()) %>"
                         alt="<%= esc(r.getName()) %>">

                </div>

                <div class="restaurant-info">

                    <h3><%= esc(r.getName()) %></h3>

                    <p><%= esc(r.getCuisineType()) %></p>

                    <div class="restaurant-meta">

                        <span>★ <%= r.getRating() %></span>

                        <span><%= r.getDeliveryTime() %> min</span>

                    </div>

                    <a class="view-link"
                       href="${pageContext.request.contextPath}/menu?restaurantId=<%= r.getRestaurantId() %>">
                        Explore Menu →
                    </a>

                </div>

            </article>

        <% } %>

        <% if (restaurants.isEmpty()) { %>

            <p>No restaurants available.</p>

        <% } %>

    </div>

</section>


<!-- ======================================
     SIGNATURE DELICACIES
======================================= -->

<section class="specialties-section rf-pointer"
         id="specialties">

    <div class="section-heading">

        <span class="section-subtitle">
            EXPLORE OUR COLLECTION
        </span>

        <h2>Our Signature <span>Delicacies</span></h2>

        <p>Find something special for every craving.</p>

    </div>

    <div class="category-filter">

        <a class="filter-btn"
           href="${pageContext.request.contextPath}/menu">
            All
        </a>

        <% for (Category c : categories) { %>

            <a class="filter-btn"
               href="${pageContext.request.contextPath}/menu?category=<%= c.getCategoryId() %>">

                <%= esc(c.getCategoryName()) %>

            </a>

        <% } %>

    </div>

    <div class="food-grid">

        <% for (MenuItem i : items) { %>

            <article class="food-card">

                <div class="home-food-image">

                    <img loading="lazy"
                         src="${pageContext.request.contextPath}/<%= esc(i.getImagePath()) %>"
                         alt="<%= esc(i.getItemName()) %>">

                </div>

                <div class="food-details">

                    <span><%= esc(i.getFoodType()) %></span>

                    <h3><%= esc(i.getItemName()) %></h3>

                    <div class="food-bottom">

                        <strong>₹<%= i.getPrice() %></strong>

                        <a href="${pageContext.request.contextPath}/menu?restaurantId=<%= i.getRestaurantId() %>">
                            View menu →
                        </a>

                    </div>

                </div>

            </article>

        <% } %>

        <% if (items.isEmpty()) { %>

            <p>No dishes available.</p>

        <% } %>

    </div>

</section>


<!-- ======================================
     DYNAMIC ROYAL OFFER SECTION
======================================= -->

<section class="offer-section rf-pointer">

    <div class="offer-content">

        <% if (customer) { %>

            <span>✦ EXCLUSIVE ROYAL SAVINGS ✦</span>

            <h2>
                Your Next Royal<br>
                Feast Awaits!
            </h2>

            <p>
                Discover available coupons and enjoy extraordinary
                flavours with royal savings.
            </p>

            <a href="${pageContext.request.contextPath}/coupons"
               class="primary-btn">
                Explore Royal Offers →
            </a>

        <% } else if (loggedInUser == null) { %>

            <span>✦ A SPECIAL INVITATION ✦</span>

            <h2>
                Your First Royal<br>
                Feast Awaits!
            </h2>

            <p>
                Join our food-loving family and discover
                a world of extraordinary flavours.
            </p>

            <a href="${pageContext.request.contextPath}/register"
               class="primary-btn">
                Become A Member →
            </a>

        <% } else { %>

            <span>✦ THE ROYAL COLLECTION ✦</span>

            <h2>Explore Royal Flavours.</h2>

            <a href="${pageContext.request.contextPath}/menu"
               class="primary-btn">
                Explore Menu →
            </a>

        <% } %>

    </div>

</section>

</main>


<!-- ======================================
     PREMIUM ROYAL FOOTER
======================================= -->

<footer class="footer home-footer rf-pointer">

    <div class="footer-main">

        <div class="footer-brand">

            <a href="#home" class="logo home-logo">

                <span class="logo-icon">♛</span>

                <span>
                    ROYAL <b>FEAST</b>
                    <small>LUXURY DINING EXPERIENCE</small>
                </span>

            </a>

            <p>
                Bringing elegance, taste and happiness
                to every dining experience.
            </p>

        </div>

        <div>

            <h3>Explore</h3>

            <a href="#home">Home</a>

            <a href="${pageContext.request.contextPath}/restaurants">
                Restaurants
            </a>

            <a href="${pageContext.request.contextPath}/menu">
                Our Menu
            </a>

            <a href="#about">About Us</a>

        </div>

        <div>

            <h3>Account</h3>

            <% if (customer) { %>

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

                <a href="${pageContext.request.contextPath}/coupons">
                    Royal Offers
                </a>

            <% } else if (loggedInUser == null) { %>

                <a href="${pageContext.request.contextPath}/login">
                    Sign In
                </a>

                <a href="${pageContext.request.contextPath}/register">
                    Register
                </a>

            <% } %>

        </div>

        <div class="home-footer-signature">

            <h3>Royal Signature</h3>

            <p>
                Fresh flavours · Premium quality ·
                Memorable experience
            </p>
            
            <p>Contact us : </p>

            <p>shaikmdarif2626@gmail.com</p>
            <p>+91 9553837487</p>

            <p>Porumamilla</p>

        </div>

    </div>

    <div class="footer-bottom">

        <p>© 2026 Royal Feast. All Rights Reserved.</p>

        <span>Crafted for your royal cravings ✦</span>

    </div>

</footer>


<!-- ======================================
     MOUSE POINTER TRACKING AND PARALLAX
======================================= -->

<script>

(function () {

    const motionAllowed = window.matchMedia(
        "(prefers-reduced-motion: no-preference) and " +
        "(hover: hover) and (pointer: fine)"
    );

    if (!motionAllowed.matches) {
        return;
    }

    document.querySelectorAll(".rf-pointer").forEach(function (element) {

        let frame = null;
        let mouseX = 0;
        let mouseY = 0;

        element.addEventListener("pointermove", function (event) {

            if (event.pointerType !== "mouse") {
                return;
            }

            mouseX = event.clientX;
            mouseY = event.clientY;

            if (frame !== null) {
                return;
            }

            frame = requestAnimationFrame(function () {

                const rect = element.getBoundingClientRect();

                if (rect.width > 0 && rect.height > 0) {

                    const x = Math.max(0, Math.min(
                        1, (mouseX - rect.left) / rect.width
                    ));

                    const y = Math.max(0, Math.min(
                        1, (mouseY - rect.top) / rect.height
                    ));

                    element.style.setProperty(
                        "--mx", (x * 100) + "%"
                    );

                    element.style.setProperty(
                        "--my", (y * 100) + "%"
                    );

                    element.style.setProperty(
                        "--px", ((0.5 - x) * 24) + "px"
                    );

                    element.style.setProperty(
                        "--py", ((0.5 - y) * 16) + "px"
                    );

                }

                frame = null;

            });

        }, { passive: true });

        element.addEventListener("pointerleave", function () {

            if (frame !== null) {
                cancelAnimationFrame(frame);
                frame = null;
            }

            element.style.setProperty("--mx", "50%");
            element.style.setProperty("--my", "50%");
            element.style.setProperty("--px", "0px");
            element.style.setProperty("--py", "0px");

        });

    });

})();

</script>

</body>
</html>