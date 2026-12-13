<%@ page language="java" contentType="text/html; charset=UTF-8"
	pageEncoding="UTF-8"%>

<%@ page import="java.util.List"%>
<%@ page import="java.util.Set"%>
<%@ page import="java.util.Collections"%>

<%@ page import="com.food.model.MenuItem"%>
<%@ page import="com.food.model.Category"%>
<%@ page import="com.food.model.Restaurant"%>
<%@ page import="com.food.model.User"%>

<%@ page import="java.util.Map"%>
<%@ page import="java.util.Locale"%>
<%@ page import="com.food.model.RatingSummary"%>


<%!// PREVENT HTML INJECTION

	private String escape(String value) {

		if (value == null) {

			return "";
		}

		return value.replace("&", "&amp;").replace("<", "&lt;").replace(">", "&gt;").replace("\"", "&quot;")
				.replace("'", "&#39;");
	}%>


<%
String contextPath = request.getContextPath();

// ==========================================
// CUSTOMER AUTHENTICATION
// ==========================================

User currentUser =

		(User) session.getAttribute("currentUser");

if (currentUser == null) {

	response.sendRedirect(contextPath + "/login");

	return;
}

// ==========================================
// MENU INFORMATION
// ==========================================

List<MenuItem> menuList =

		(List<MenuItem>) request.getAttribute("menuList");

List<Category> categoryList =

		(List<Category>) request.getAttribute("categoryList");

Restaurant selectedRestaurant =

		(Restaurant) request.getAttribute("selectedRestaurant");

Integer restaurantId =

		(Integer) request.getAttribute("restaurantId");

String selectedCategory =

		request.getParameter("category");

String selectedFoodType =

		request.getParameter("type");

String search =

		request.getParameter("search");

String menuUrl = contextPath + "/menu";

String resetUrl = menuUrl;

if (restaurantId != null) {

	resetUrl += "?restaurantId=" + restaurantId;
}

// ==========================================
// FAVOURITES MANAGEMENT
// ==========================================

Set<Integer> savedFoodIds =

		(Set<Integer>) request.getAttribute("favouriteFoodIds");

if (savedFoodIds == null) {

	savedFoodIds = Collections.emptySet();
}

String foodFavouriteToken =

		(String) request.getAttribute("favouriteToken");

boolean favouritesLoadFailed =

		Boolean.TRUE.equals(request.getAttribute("favouritesLoadFailed"));
%>


<%
Map<Integer, RatingSummary> foodRatings = (Map<Integer, RatingSummary>) request.getAttribute("foodRatings");

boolean ratingsLoadFailed = Boolean.TRUE.equals(request.getAttribute("ratingsLoadFailed"));
%>

<!DOCTYPE html>

<html lang="en">

<head>

<meta charset="UTF-8">

<meta name="viewport" content="width=device-width, initial-scale=1.0">

<title>Royal Feast | Food Menu</title>

<link rel="stylesheet" href="<%=contextPath%>/assets/css/menu.css">
<link rel="stylesheet"
	href="${pageContext.request.contextPath}/assets/css/royal-navigation.css">

</head>


<body>


	<!-- ==========================================
     NAVIGATION BAR
=========================================== -->

	<%
	boolean rfMenuPage = true;
	%>

	<header class="navbar rf-navbar rf-pointer">

		<!-- ROYAL LOGO -->

		<a href="${pageContext.request.contextPath}/home"
			class="brand rf-brand"> <span class="rf-crown">♛</span> <span
			class="rf-brand-text"> <span class="rf-brand-name">
					ROYAL <strong>FEAST</strong>
			</span> <small>LUXURY DINING EXPERIENCE</small>

		</span>

		</a>


		<!-- NAVIGATION LINKS -->

		<nav class="nav-links rf-nav-links" aria-label="Main navigation">

			<a href="${pageContext.request.contextPath}/home"> Home </a> <a
				href="${pageContext.request.contextPath}/restaurants"
				class="<%= !rfMenuPage ? "active" : "" %>"
				<%= !rfMenuPage ? "aria-current=\"page\"" : "" %>> Restaurants </a>

			<a href="${pageContext.request.contextPath}/menu"
				class="<%= rfMenuPage ? "active" : "" %>"
				<%= rfMenuPage ? "aria-current=\"page\"" : "" %>> Menu </a> <a
				href="${pageContext.request.contextPath}/favourites"> 
				Favourites </a> <a
				href="${pageContext.request.contextPath}/customer/dashboard">
				Dashboard </a>

		</nav>


		<!-- CUSTOMER ACTIONS -->

		<div class="user-actions rf-user-actions">

			<a class="rf-cart-link"
				href="${pageContext.request.contextPath}/cart"> Cart </a>

			<details class="rf-account">

				<summary>

					<span class="rf-user-icon">♙</span> <span class="rf-account-label">
						My Account </span> <span class="rf-arrow">▾</span>

				</summary>

				<div class="rf-account-dropdown">

					<div class="rf-account-heading">

						<small>WELCOME TO ROYAL FEAST</small> <strong> <%=escape(currentUser.getUsername())%>
						</strong>

					</div>

					<a href="${pageContext.request.contextPath}/profile"> ♙ My
						Profile </a> <a href="${pageContext.request.contextPath}/my-orders">
						▤ My Orders </a> <a
						href="${pageContext.request.contextPath}/favourites"> ♡ My
						Favourites </a> <a href="${pageContext.request.contextPath}/coupons">
						♛ Royal Offers </a> <a
						href="${pageContext.request.contextPath}/payment-history"> ₹
						Payment History </a> <a
						href="${pageContext.request.contextPath}/customer/dashboard">
						◈ Dashboard </a>

				</div>

			</details>


			<!-- LOGOUT -->

			<form action="${pageContext.request.contextPath}/logout"
				method="post" class="rf-logout-form">

				<button type="submit" class="logout-btn rf-logout">Logout</button>

			</form>

		</div>

	</header>

	<!-- ==========================================
     HERO SECTION
=========================================== -->
	<section class="hero menu-hero">

		<div class="hero-overlay"></div>

		<span class="hero-float hero-float-1">✦</span> <span
			class="hero-float hero-float-2">✧</span> <span
			class="hero-float hero-float-3">✦</span>

		<div class="hero-content">

			<span class="eyebrow"> ✦ EXQUISITE FLAVOURS · ROYAL EXPERIENCE
				✦ </span>

			<%
			if (selectedRestaurant != null) {
			%>

			<h1>
				<%=escape(selectedRestaurant.getName())%>
				<span>Menu</span>
			</h1>

			<p>
				<%=escape(selectedRestaurant.getCuisineType())%>
				&nbsp; · &nbsp; ★
				<%=selectedRestaurant.getRating()%>
				&nbsp; · &nbsp;
				<%=selectedRestaurant.getDeliveryTime()%>
				mins
			</p>

			<p class="hero-address">
				⚲
				<%=escape(selectedRestaurant.getAddress())%>
			</p>

			<%
			} else {
			%>

			<h1>
				Explore Our <span>Royal Menu</span>
			</h1>

			<p>Discover delicious dishes prepared with passion, served with
				elegance and delivered with care.</p>

			<%
			}
			%>

			<div class="hero-divider">───── ♛ ─────</div>

			<a href="<%=contextPath%>/restaurants" class="back-btn"> ← Back
				to Restaurants </a>

		</div>

		<span class="hero-caption"> CRAFTED WITH PASSION · CURATED FOR
			YOUR ROYAL TASTE </span>

	</section>
	<!-- ==========================================
     MAIN CONTENT
=========================================== -->

	<main class="main-container">


		<!-- FAVOURITES ERROR MESSAGE -->

		<%
		if (favouritesLoadFailed) {
		%>

		<div class="menu-favourite-notice" role="alert">

			<span>⚠</span>

			<div>

				<strong> Favourites Temporarily Unavailable </strong>

				<p>Unable to load your saved favourites. You can still explore
					the menu and order food.</p>

			</div>

		</div>

		<%
		}
		%>



		<!-- ======================================
         SEARCH AND FILTER SECTION
    ======================================= -->

		<section class="filter-panel">

			<form action="<%=menuUrl%>" method="get" class="filter-form">


				<!-- PRESERVE SELECTED RESTAURANT -->

				<%
				if (restaurantId != null) {
				%>

				<input type="hidden" name="restaurantId" value="<%=restaurantId%>">

				<%
				}
				%>



				<!-- SEARCH FOOD -->

				<div class="search-box">

					<label for="search"> Search Food </label>


					<div class="search-input">

						<span class="search-icon">⌕</span> <input type="search"
							id="search" name="search"
							placeholder="Search your favourite dish..."
							value="<%=escape(search)%>">

					</div>

				</div>



				<!-- CATEGORY FILTER -->

				<div class="filter-group">

					<label for="category"> Category </label> <select name="category"
						id="category">

						<option value="">All Categories</option>


						<%
						if (categoryList != null) {

							for (Category category : categoryList) {
						%>


						<option value="<%=category.getCategoryId()%>"
							<%=String.valueOf(category.getCategoryId()).equals(selectedCategory)

		? "selected"
		: ""%>>

							<%=escape(category.getCategoryName())%>

						</option>


						<%
						}

						}
						%>

					</select>

				</div>



				<!-- FOOD TYPE FILTER -->

				<div class="filter-group">

					<label for="type"> Food Type </label> <select name="type" id="type">

						<option value="">All Food Types</option>


						<option value="VEG"
							<%="VEG".equals(selectedFoodType)

		? "selected"
		: ""%>>

							Vegetarian</option>


						<option value="NON-VEG"
							<%="NON-VEG".equals(selectedFoodType)

		? "selected"
		: ""%>>

							Non-Vegetarian</option>

					</select>

				</div>



				<!-- FILTER BUTTONS -->

				<div class="filter-actions">

					<button type="submit" class="search-btn">Search</button>


					<a href="<%=resetUrl%>" class="reset-btn"> Reset </a>

				</div>

			</form>

		</section>



		<!-- ======================================
         SECTION HEADING
    ======================================= -->

		<section class="section-heading">

			<div>

				<span class="eyebrow"> CRAFTED WITH PASSION </span>


				<h2>Explore Our Delicacies</h2>


				<p>Exceptional taste in every bite.</p>

			</div>


			<div class="result-count">

				<span class="count-number"> <%=menuList == null ? 0 : menuList.size()%>

				</span> Dishes Found

			</div>

		</section>



		<!-- ======================================
         FOOD CARDS
    ======================================= -->

		<section class="food-grid">


			<%
			if (menuList != null && !menuList.isEmpty()) {

				for (MenuItem item : menuList) {

					// ==================================
					// FOOD IMAGE VALIDATION
					// ==================================

					String imagePath = item.getImagePath();

					if (imagePath == null || imagePath.trim().isEmpty()) {

				imagePath = "assets/images/menu-default.svg";

					} else {

				imagePath = imagePath.trim();

				if (imagePath.startsWith("/")) {

					imagePath = imagePath.substring(1);
				}

				if (!imagePath.startsWith("assets/")) {

					imagePath = "assets/" + imagePath;
				}

				if (application.getResource("/" + imagePath) == null) {

					imagePath = "assets/images/menu-default.svg";
				}
					}

					// FOOD TYPE

					String foodType = item.getFoodType();

					// ==================================
					// CHECK FAVOURITE STATUS
					// ==================================

					boolean foodSaved =

					savedFoodIds.contains(item.getMenuId());
			%>



			<article class="food-card">


				<!-- ==================================
                 FOOD IMAGE
            =================================== -->

				<div class="food-image">

					<img src="<%=contextPath%>/<%=escape(imagePath)%>"
						alt="<%=escape(item.getItemName())%>" loading="lazy">



					<!-- FOOD TYPE BADGE -->

					<%
					if ("VEG".equals(foodType)) {
					%>

					<span class="food-badge veg"> <span class="food-dot"></span>

						VEG

					</span>


					<%
					} else if ("NON-VEG".equals(foodType)) {
					%>

					<span class="food-badge non-veg"> <span class="food-dot"></span>

						NON-VEG

					</span>

					<%
					}
					%>



					<!-- AVAILABILITY BADGE -->

					<span class="availability-badge"> <%=item.isAvailable()

		? "Available"

		: "Unavailable"%>

					</span>



					<!-- ==============================
                     FAVOURITE HEART BUTTON
                =============================== -->

					<%
					if (foodFavouriteToken != null && !favouritesLoadFailed) {
					%>


					<form class="rf-favourite-form"
						action="<%=contextPath%>/favourite-action" method="post">


						<!-- CSRF SECURITY TOKEN -->

						<input type="hidden" name="csrfToken"
							value="<%=escape(foodFavouriteToken)%>">


						<!-- FOOD ID -->

						<input type="hidden" name="targetId"
							value="<%=item.getMenuId()%>">


						<!-- ADD OR REMOVE ACTION -->

						<input type="hidden" name="action"
							value="<%=foodSaved

		? "remove-food"

		: "add-food"%>">


						<!-- FAVOURITE HEART -->

						<button type="submit"
							class="rf-favourite-heart <%=foodSaved ? "saved" : ""%>"
							title="<%=foodSaved

		? "Remove from favourites"

		: "Add to favourites"%>"
							aria-label="<%=foodSaved

		? "Remove from favourites"

		: "Add to favourites"%>"
							<%=!foodSaved && !item.isAvailable()

		? "disabled"
		: ""%>>

							<%=foodSaved ? "♥" : "♡"%>

						</button>

					</form>


					<%
					}
					%>

				</div>



				<!-- ==================================
                 FOOD DETAILS
            =================================== -->

				<div class="card-content">

					<span class="dish-label"> ROYAL DELICACY </span>


					<h3>

						<%=escape(item.getItemName())%>

					</h3>


					<%
					RatingSummary foodRating = foodRatings == null ? null : foodRatings.get(item.getMenuId());
					%>

					<div class="rf-rating-strip">

						<%
						if (ratingsLoadFailed) {
						%>

						<span class="rf-no-rating"> Ratings temporarily unavailable
						</span>

						<%
						} else if (foodRating != null && foodRating.hasReviews()) {
						%>

						<span class="rf-rating-star">★</span> <strong
							class="rf-rating-value"> <%=String.format(Locale.US, "%.1f", foodRating.getAverageRating())%>

						</strong> <span class="rf-review-count"> (<%=foodRating.getTotalReviews()%>
							review(s))

						</span>

						<%
						} else {
						%>

						<span class="rf-rating-star">☆</span> <span class="rf-no-rating">
							Not rated yet </span>

						<%
						}
						%>

					</div>


					<p class="food-description">

						<%=escape(item.getDescription())%>

					</p>



					<!-- FAVOURITE STATUS LABEL -->

					<%
					if (foodSaved) {
					%>

					<div class="menu-saved-label">♥ Saved to your favourites</div>

					<%
					}
					%>


					<div class="card-divider"></div>



					<!-- ==================================
                     PRICE INFORMATION
                =================================== -->

					<div class="price-section">


						<div class="price-details">

							<span class="price-label"> PRICE </span> <span class="price">

								₹<%=item.getPrice()%>

							</span>

						</div>


						<span class="serving-label"> Per serving </span>

					</div>



					<!-- ==================================
                     ADD TO CART FORM
                =================================== -->

					<form method="post" action="<%=contextPath%>/cart">


						<input type="hidden" name="menuId" value="<%=item.getMenuId()%>">


						<button type="submit" class="cart-btn" name="action" value="add"
							<%=item.isAvailable()

		? ""
		: "disabled"%>>

							Add to Cart <span>+</span>

						</button>

						<a class="rf-view-reviews"
							href="${pageContext.request.contextPath}/public-reviews?type=FOOD&id=<%= item.getMenuId() %>">

							★ View Reviews → </a>

					</form>

				</div>

			</article>



			<%
			}

			} else {
			%>



			<!-- ==================================
             EMPTY STATE
        =================================== -->

			<div class="empty-state">


				<div class="empty-icon">♛</div>


				<h2>No Food Items Found</h2>


				<p>We couldn't find any dishes matching your search or selected
					filters.</p>


				<a href="<%=resetUrl%>" class="empty-btn"> Explore All Dishes
					→ </a>

			</div>


			<%
			}
			%>

		</section>

	</main>



	<!-- ==========================================
     FOOTER
=========================================== -->
	<!-- ==========================================
     PREMIUM ROYAL FEAST FOOTER
=========================================== -->

	<footer class="footer rf-footer rf-pointer">

		<div class="rf-footer-decoration rf-decoration-left"
			aria-hidden="true">✧</div>

		<div class="rf-footer-decoration rf-decoration-right"
			aria-hidden="true">✧</div>


		<!-- FOOTER HEADING -->

		<div class="rf-footer-divider" aria-hidden="true">

			<span></span> ♛ <span></span>

		</div>


		<div class="rf-footer-grid">


			<!-- BRAND INFORMATION -->

			<div class="rf-footer-brand">

				<a href="${pageContext.request.contextPath}/home"
					class="rf-footer-logo"> ♛ ROYAL <strong>FEAST</strong>

				</a> <span class="rf-footer-subtitle"> LUXURY DINING EXPERIENCE </span>

				<p>Bringing elegance, taste and happiness to every dining
					experience.</p>

				<p>Every meal deserves a royal touch.</p>

			</div>


			<!-- EXPLORE LINKS -->

			<div class="rf-footer-column">

				<h3>Explore</h3>

				<a href="${pageContext.request.contextPath}/home"> Home </a> <a
					href="${pageContext.request.contextPath}/restaurants">
					Restaurants </a> <a href="${pageContext.request.contextPath}/menu">
					Our Menu </a> <a href="${pageContext.request.contextPath}/cart"> My
					Cart </a>

			</div>


			<!-- CUSTOMER LINKS -->

			<div class="rf-footer-column">

				<h3>My Account</h3>

				<a href="${pageContext.request.contextPath}/customer/dashboard">
					Dashboard </a> <a href="${pageContext.request.contextPath}/profile">
					My Profile </a> <a href="${pageContext.request.contextPath}/my-orders">
					My Orders </a> <a href="${pageContext.request.contextPath}/favourites">
					My Favourites </a> <a
					href="${pageContext.request.contextPath}/payment-history">
					Payment History </a>

			</div>


			<!-- ROYAL OFFERS -->

			<div class="rf-footer-signature rf-pointer">

				<span class="rf-signature-icon">♛</span> <span
					class="rf-footer-subtitle"> YOUR EXCLUSIVE ROYAL SAVINGS </span>

				<h3>A Little More Royal.</h3>

				<p>Discover exclusive offers and enjoy extraordinary flavours
					with royal savings.</p>

				<a class="rf-footer-offer"
					href="${pageContext.request.contextPath}/coupons"> Explore
					Royal Offers → </a>

			</div>

		</div>


		<!-- COPYRIGHT -->

		<div class="rf-footer-bottom">

			<p>© 2026 Royal Feast. All Rights Reserved.</p>

			<span> Crafted for your royal cravings ✦ </span>

		</div>

	</footer>

	<script
		src="${pageContext.request.contextPath}/assets/js/royal-pointer.js"></script>

</body>

</html>