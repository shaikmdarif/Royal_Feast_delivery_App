
<%@ page contentType="text/html; charset=UTF-8"
    pageEncoding="UTF-8"
    import="com.food.model.User,
            java.sql.Timestamp,
            java.time.format.DateTimeFormatter,
            java.util.Locale" %>

<%!

    // Prevent HTML injection

    String esc(String value) {

        return value == null ? "" :

            value.replace("&", "&amp;")
                 .replace("<", "&lt;")
                 .replace(">", "&gt;")
                 .replace("\"", "&quot;")
                 .replace("'", "&#39;");
    }


    // Display empty information safely

    String displayValue(String value) {

        return value == null || value.trim().isEmpty()

            ? "Not provided"

            : esc(value);
    }


    // Format database dates

    String formatDate(Timestamp date) {

        if (date == null) {

            return "Not available";
        }

        return date.toLocalDateTime().format(
            DateTimeFormatter.ofPattern(
                "dd MMM yyyy, hh:mm a",
                Locale.ENGLISH
            )
        );
    }

%>

<%

    User profileUser =
        (User) request.getAttribute("profileUser");

    if (profileUser == null) {

        response.sendRedirect(
            request.getContextPath() + "/profile"
        );

        return;
    }


    // Generate dynamic profile avatar

    String username = profileUser.getUsername();

    String initial = "R";

    if (username != null &&
        !username.trim().isEmpty()) {

        initial = username.trim()
                          .substring(0, 1)
                          .toUpperCase(Locale.ROOT);
    }

%>

<!DOCTYPE html>

<html lang="en">

<head>

    <meta charset="UTF-8">

    <meta name="viewport"
          content="width=device-width, initial-scale=1.0">

    <title>Royal Feast | My Profile</title>

    <link rel="stylesheet"
          href="${pageContext.request.contextPath}/assets/css/profile.css">
          
          <link rel="stylesheet"
      href="${pageContext.request.contextPath}/assets/css/royal-navigation.css">

</head>

<body class="rf-profile-page">


    <!-- =====================================
         NAVIGATION BAR
    ====================================== -->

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

        <a href="${pageContext.request.contextPath}/profile"
           class="active"
           aria-current="page">

            ♙ My Profile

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

                    <strong>
                        <%= displayValue(username) %>
                    </strong>

                </div>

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

                <a href="${pageContext.request.contextPath}/edit-profile">
                    ✎ Edit Profile
                </a>

                <a href="${pageContext.request.contextPath}/change-password">
                    ⚿ Change Password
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


    <!-- =====================================
         MAIN PROFILE CONTAINER
    ====================================== -->

    <main class="profile-container">


        <!-- PAGE HEADING -->

        <!-- =====================================
     CINEMATIC PROFILE BANNER
====================================== -->

<section class="profile-heading rf-profile-banner rf-pointer">

    <div class="rf-profile-banner-image"
         aria-hidden="true"></div>

    <div class="rf-profile-banner-overlay"
         aria-hidden="true"></div>

    <div class="rf-profile-banner-light"
         aria-hidden="true"></div>

    <span class="rf-profile-star rf-star-one"
          aria-hidden="true">✦</span>

    <span class="rf-profile-star rf-star-two"
          aria-hidden="true">✧</span>

    <span class="rf-profile-star rf-star-three"
          aria-hidden="true">✦</span>

    <div class="rf-profile-banner-content">

        <span class="eyebrow">

            ✦ YOUR ROYAL IDENTITY ✦

        </span>

        <h1>My Royal <span>Profile</span></h1>

        <p>

            Manage your personal information,
            discover exclusive privileges and enjoy
            your royal dining experience.

        </p>

        <div class="rf-profile-banner-divider">

            ───── ♛ ─────

        </div>

        <a class="rf-profile-banner-btn"
           href="${pageContext.request.contextPath}/customer/dashboard">

            ← Back to Dashboard

        </a>

    </div>

    <span class="rf-profile-banner-caption">

        EXCEPTIONAL TASTE · PERSONAL EXPERIENCE

    </span>

</section>

<%
    String profileSuccess =
        (String) request.getAttribute("profileSuccess");

    if (profileSuccess != null) {
%>

    <div class="rf-profile-success" role="status">

        ✓ <%= esc(profileSuccess) %>

    </div>

<% } %>


        <!-- =====================================
             CUSTOMER PROFILE CARD
        ====================================== -->

        <section class="profile-card rf-pointer"
         id="personal-information">

            <div class="profile-card-header">


                <!-- DYNAMIC AVATAR -->

                <div class="profile-avatar">

                    <%= esc(initial) %>

                    <span class="avatar-crown">

                        ♛

                    </span>

                </div>


                <!-- CUSTOMER NAME -->

                <div class="profile-identity">

                    <span class="identity-eyebrow">

                        YOUR ROYAL ACCOUNT

                    </span>

                    <h2>

                        Welcome,
                        <%= displayValue(username) %>

                    </h2>

                    <p>Royal Feast Customer</p>

                    <span class="account-badge">

                        <span class="active-dot"></span>

                        Active Session

                    </span>

                </div>

            </div>


            <div class="profile-divider"></div>


            <!-- PERSONAL INFORMATION -->

            <div class="information-grid">


                <!-- FULL NAME -->

                <div class="information-field">

                    <span class="field-label">

                        Full Name

                    </span>

                    <div class="field-value">

                        <%= displayValue(
                            profileUser.getUsername()
                        ) %>

                    </div>

                </div>


                <!-- EMAIL ADDRESS -->

                <div class="information-field">

                    <span class="field-label">

                        Email Address

                    </span>

                    <div class="field-value">

                        <%= displayValue(
                            profileUser.getEmail()
                        ) %>

                    </div>

                </div>


                <!-- ACCOUNT ROLE -->

                <div class="information-field">

                    <span class="field-label">

                        Account Role

                    </span>

                    <div class="field-value">

                        <span class="role-crown">♛</span>

                        Customer

                    </div>

                </div>


                <!-- DELIVERY ADDRESS -->

                <div class="information-field"
                     id="delivery-address">

                    <span class="field-label">

                        Delivery Address

                    </span>

                    <div class="field-value address-value">

                        <%= displayValue(
                            profileUser.getAddress()
                        ) %>

                    </div>

                </div>

            </div>


            <!-- PROFILE ACTIONS -->

            <div class="profile-actions">

                <a class="rf-profile-edit-button"
   href="${pageContext.request.contextPath}/edit-profile">
    Edit My Profile →
</a>

               <a class="rf-change-password-button"
   href="${pageContext.request.contextPath}/change-password">

    Change Password →

</a>

            </div>

        </section>


        <!-- =====================================
             ACCOUNT MANAGEMENT SECTION
        ====================================== -->

        <section class="management-section rf-pointer">

            <div class="section-heading">

                <span class="eyebrow">

                    ✦ YOUR ACCOUNT PREFERENCES

                </span>

                <h2>Manage Your Royal Account</h2>

                <p>

                    Everything you need for a seamless
                    Royal Feast experience.

                </p>

            </div>


            <div class="management-grid">


                <!-- PERSONAL INFORMATION -->

                <a class="management-card"
                   href="#personal-information">

                    <div class="management-icon">

                        ♙

                    </div>

                    <div class="management-content">

                        <h3>Personal Information</h3>

                        <p>View your account details.</p>

                    </div>

                    <span class="card-arrow">→</span>

                </a>


                <!-- EDIT PROFILE -->

				<a class="rf-profile-edit-tile"
					href="${pageContext.request.contextPath}/edit-profile"> <span
					class="rf-profile-tile-icon"> ✎ </span>

					<div>

						<strong>Edit Profile</strong> <small> Update your personal
							information. </small>

					</div> <span class="rf-profile-tile-arrow"> → </span>

				</a>


				<!-- DELIVERY ADDRESS -->

                <a class="management-card"
                   href="#delivery-address">

                    <div class="management-icon">

                        ⌖

                    </div>

                    <div class="management-content">

                        <h3>Delivery Address</h3>

                        <p>View your saved delivery address.</p>

                    </div>

                    <span class="card-arrow">→</span>

                </a>


                <!-- CHANGE PASSWORD -->

                <a class="rf-password-feature"
   href="${pageContext.request.contextPath}/change-password">

    <div class="rf-password-feature-icon">

        ⚿

    </div>

    <div class="rf-password-feature-content">

        <h3>Change Password</h3>

        <p>Secure your royal account.</p>

    </div>

    <span class="rf-password-feature-arrow">

        →

    </span>

</a>


<a class="royal-favourite-profile-card"

   href="${pageContext.request.contextPath}/favourites">

    <span class="royal-favourite-profile-icon">

        ♡

    </span>

    <div>

        <h3>My Favourites</h3>

        <p>

            Explore your saved food and restaurants.

        </p>

    </div>

    <span class="royal-favourite-profile-arrow">

        →

    </span>

</a>


                <!-- MY ORDERS -->

                <a class="management-card"
                   href="${pageContext.request.contextPath}/my-orders">

                    <div class="management-icon">

                        ▤

                    </div>

                    <div class="management-content">

                        <h3>My Orders</h3>

                        <p>Explore your royal dining journey.</p>

                    </div>

                    <span class="card-arrow">→</span>

                </a>

                  <!-- MY REVIEWS -->
				<a class="management-card"
                   href="${pageContext.request.contextPath}/my-reviews">

                    <div class="management-icon">

                        ★

                    </div>

                    <div class="management-content">

                        <h3>My Reviews</h3>

                        <p>Manage your ratings and feedback.</p>

                    </div>

                    <span class="card-arrow">→</span>

                </a>
				

                <!-- ACCOUNT SECURITY -->

                <a class="management-card"
                   href="#account-security">

                    <div class="management-icon">

                        ◈

                    </div>

                    <div class="management-content">

                        <h3>Account Security</h3>

                        <p>View your account activity.</p>

                    </div>

                    <span class="card-arrow">→</span>

                </a>
                
                
                <a class="payment-profile-link"
   href="${pageContext.request.contextPath}/payment-history">

    <span class="payment-profile-icon">

        ₹

    </span>

    <div>

        <h3>Payment History</h3>

        <p>
            View your online payment transactions.
        </p>

    </div>

    <span class="payment-profile-arrow">

        →

    </span>
    
    <!-- ROYAL OFFERS -->

<a class="management-card rf-profile-offers rf-pointer"
   href="${pageContext.request.contextPath}/coupons">

    <div class="management-icon">

        ♛

    </div>

    <div class="management-content">

        <h3>Royal Offers</h3>

        <p>

            Discover exclusive coupons,
            discounts and royal savings.

        </p>

    </div>

    <span class="card-arrow">→</span>

</a>

</a>

            </div>

        </section>


        <!-- =====================================
             ACCOUNT ACTIVITY
        ====================================== -->

        <section class="activity-card rf-pointer"
         id="account-security">
            <div class="activity-heading">

                <div class="management-icon">

                    ◈

                </div>

                <div>

                    <span class="eyebrow">

                        YOUR ROYAL MEMBERSHIP

                    </span>

                    <h2>Account Activity</h2>

                </div>

            </div>


            <div class="profile-divider"></div>


            <!-- CUSTOMER ID -->

            <div class="activity-row">

                <span>Customer ID</span>

                <strong>

                    #RFC-<%= String.format(
                        "%04d",
                        profileUser.getUserId()
                    ) %>

                </strong>

            </div>


            <!-- MEMBER SINCE -->

            <div class="activity-row">

                <span>Member Since</span>

                <strong>

                    <%= formatDate(
                        profileUser.getCreatedDate()
                    ) %>

                </strong>

            </div>


            <!-- LAST LOGIN -->

            <div class="activity-row">

                <span>Last Login</span>

                <strong>

                    <%= formatDate(
                        profileUser.getLastLoginDate()
                    ) %>

                </strong>

            </div>


            <!-- SESSION STATUS -->

            <div class="activity-row">

                <span>Session Status</span>

                <strong class="active-status">

                    ● Authenticated

                </strong>

            </div>

        </section>


        <!-- =====================================
             ROYAL CUSTOMER MESSAGE
        ====================================== -->

		<div class="royal-message rf-pointer">

            <span>♛</span>

            <div>

                <h3>You Are Part of Our Royal Family</h3>

                <p>

                    Every meal deserves a royal touch.

                    Thank you for being a valued
                    Royal Feast customer.

                </p>

            </div>

        </div>


        <p class="secure-note">

            ✦ EXCEPTIONAL TASTE · ROYAL EXPERIENCE ✦

        </p>

    </main>


    <!-- =====================================
         FOOTER
    ====================================== -->
    
    
  <!--  -->  <footer class="footer rf-footer rf-pointer">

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

        <!-- BRAND -->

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

        <!-- MY ACCOUNT -->

        <div class="rf-footer-column">

            <h3>My Account</h3>

            <a href="${pageContext.request.contextPath}/customer/dashboard">
                Dashboard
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

            <h3>A Little More Royal.</h3>

            <p>

                Enjoy extraordinary flavours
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
