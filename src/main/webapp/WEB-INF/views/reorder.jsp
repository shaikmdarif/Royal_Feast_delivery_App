<%@ page contentType="text/html; charset=UTF-8"
    pageEncoding="UTF-8"
    import="com.food.model.ReorderDetails,
            com.food.model.ReorderItem" %>

<%!

    String esc(String value) {

        return value == null ? "" :

            value.replace("&", "&amp;")
                 .replace("<", "&lt;")
                 .replace(">", "&gt;")
                 .replace("\"", "&quot;")
                 .replace("'", "&#39;");
    }

%>

<%

    ReorderDetails details =

        (ReorderDetails)
            request.getAttribute("reorderDetails");

    if (details == null) {

        response.sendRedirect(
            request.getContextPath() + "/my-orders"
        );

        return;
    }

    boolean cartConflict =

        Boolean.TRUE.equals(
            request.getAttribute("cartConflict")
        );

    boolean hasExistingCart =

        Boolean.TRUE.equals(
            request.getAttribute("hasExistingCart")
        );

    String error =

        (String)
            request.getAttribute("reorderError");

    String formattedOrderId =

        String.format(
            "RF-%04d",
            details.getOrderId()
        );

%>

<!DOCTYPE html>
<html lang="en">

<head>

    <meta charset="UTF-8">

    <meta name="viewport"
          content="width=device-width, initial-scale=1.0">

    <title>Royal Feast | Order Again</title>

    <link rel="stylesheet"
          href="${pageContext.request.contextPath}/assets/css/reorder.css">

</head>

<body>

    <!-- NAVIGATION BAR -->

    <header class="navbar">

        <a class="brand"
           href="${pageContext.request.contextPath}/home">

            ♛ ROYAL FEAST

        </a>

        <a class="back-link"
           href="${pageContext.request.contextPath}/my-orders">

            ← My Orders

        </a>

    </header>


    <main class="reorder-container">

        <!-- PAGE HEADING -->

        <section class="page-heading">

            <span class="eyebrow">

                ✦ YOUR FAVOURITE FLAVOURS ✦

            </span>

            <h1>Order Again</h1>

            <p>

                Relive your favourite flavours.
                Your next royal feast awaits.

            </p>

        </section>


        <!-- ERROR MESSAGE -->

        <% if (error != null) { %>

            <div class="notice error-notice"
                 role="alert">

                <span class="notice-icon">⚠</span>

                <div>

                    <strong>Unable to Reorder</strong>

                    <p><%= esc(error) %></p>

                </div>

            </div>

        <% } %>


        <!-- PRICE CHANGE NOTICE -->

        <% if (details.hasPriceChanges()) { %>

            <div class="notice warning-notice">

                <span class="notice-icon">₹</span>

                <div>

                    <strong>Food Prices Updated</strong>

                    <p>

                        Some food prices have changed
                        since your previous order.
                        Please review the current prices.

                    </p>

                </div>

            </div>

        <% } %>


        <!-- RESTAURANT UNAVAILABLE -->

        <% if (!details.isRestaurantActive()) { %>

            <div class="notice error-notice">

                <span class="notice-icon">⚠</span>

                <div>

                    <strong>Restaurant Unavailable</strong>

                    <p>

                        This restaurant is currently
                        unavailable for ordering.

                    </p>

                </div>

            </div>

        <% } %>


        <!-- FOOD UNAVAILABLE -->

        <% if (!details.canReorder() &&
               details.isRestaurantActive()) { %>

            <div class="notice error-notice">

                <span class="notice-icon">⚠</span>

                <div>

                    <strong>Reorder Unavailable</strong>

                    <p>

                        One or more food items are
                        unavailable or have invalid
                        quantities.

                        You can explore the menu
                        to select available food.

                    </p>

                </div>

            </div>

        <% } %>


        <!-- REORDER FORM -->

        <form action="${pageContext.request.contextPath}/reorder"
              method="post"
              class="reorder-layout">

            <input type="hidden"
                   name="orderId"
                   value="<%= details.getOrderId() %>">

            <input type="hidden"
                   name="reorderToken"
                   value="<%= esc((String)
                        request.getAttribute("reorderToken")) %>">


            <!-- LEFT SIDE -->

            <div class="reorder-main">

                <section class="royal-card">

                    <div class="order-header">

                        <div>

                            <span class="eyebrow">

                                ✦ PREVIOUS ROYAL ORDER

                            </span>

                            <h2>

                                #<%= formattedOrderId %>

                            </h2>

                            <p class="restaurant-name">

                                ♜ <%= esc(
                                    details.getRestaurantName()
                                ) %>

                            </p>

                        </div>

                        <span class="delivered-badge">

                            ✓ Delivered

                        </span>

                    </div>


                    <div class="card-divider"></div>


                    <h3 class="section-title">

                        Your Favourite Selections

                    </h3>


                    <!-- FOOD ITEMS -->

                    <% for (ReorderItem item :
                            details.getItems()) { %>

                        <article class="food-card">

                            <% if (item.getImagePath() != null &&
                                  !item.getImagePath().trim()
                                      .isEmpty()) { %>

                                <img class="food-image"

                                     src="${pageContext.request.contextPath}/<%= esc(item.getImagePath()) %>"

                                     alt="<%= esc(
                                         item.getItemName()
                                     ) %>">

                            <% } else { %>

                                <div class="food-placeholder">

                                    ♨

                                </div>

                            <% } %>


                            <div class="food-info">

                                <span class="food-eyebrow">

                                    ROYAL SELECTION

                                </span>

                                <h3>

                                    <%= esc(
                                        item.getItemName()
                                    ) %>

                                </h3>

                                <p>

                                    Quantity:
                                    <%= item.getQuantity() %>

                                </p>


                                <% if (item.isAvailable()) { %>

                                    <span class="available-badge">

                                        ✓ Available

                                    </span>

                                <% } else { %>

                                    <span class="unavailable-badge">

                                        ✕ Unavailable

                                    </span>

                                <% } %>

                            </div>


                            <div class="food-pricing">

                                <% if (item.isAvailable()) { %>

                                    <% if (item.isPriceChanged()) { %>

                                        <del>

                                            ₹<%= item.getPreviousItemTotal() %>

                                        </del>

                                        <span class="price-changed">

                                            Price Updated

                                        </span>

                                    <% } %>

                                    <strong>

                                        ₹<%= item.getCurrentItemTotal() %>

                                    </strong>

                                    <small>

                                        ₹<%= item.getCurrentPrice() %>
                                        per item

                                    </small>

                                <% } else { %>

                                    <small>

                                        Currently unavailable

                                    </small>

                                <% } %>

                            </div>

                        </article>

                    <% } %>

                </section>


                <!-- CART CONFLICT SECTION -->

                <% if (hasExistingCart) { %>

                    <section class="royal-card">

                        <span class="eyebrow">

                            ✦ YOUR SHOPPING CART

                        </span>

                        <h2>Cart Preferences</h2>

                        <% if (cartConflict) { %>

                            <div class="notice warning-notice">

                                <span class="notice-icon">

                                    ⚠

                                </span>

                                <div>

                                    <strong>Cart Conflict</strong>

                                    <p>

                                        Your existing cart contains
                                        unavailable food or items from
                                        another restaurant.

                                        Replace your existing cart
                                        to continue.

                                    </p>

                                </div>

                            </div>

                        <% } else { %>

                            <label class="cart-option">

                                <input type="radio"

                                       name="cartAction"

                                       value="MERGE"

                                       checked

                                       required>

                                <span class="option-content">

                                    <strong>

                                        Add to Existing Cart

                                    </strong>

                                    <small>

                                        Keep your existing items
                                        and add reordered food.

                                    </small>

                                </span>

                            </label>

                        <% } %>


                        <label class="cart-option replace-option">

                            <input type="radio"

                                   name="cartAction"

                                   value="REPLACE"

                                   required>

                            <span class="option-content">

                                <strong>

                                    Replace Existing Cart

                                </strong>

                                <small>

                                    Remove all existing cart items
                                    and add this previous order.

                                </small>

                            </span>

                        </label>

                    </section>

                <% } else { %>

                    <input type="hidden"
                           name="cartAction"
                           value="MERGE">

                <% } %>

            </div>


            <!-- RIGHT SIDE SUMMARY -->

            <aside class="royal-card summary-card">

                <span class="eyebrow">

                    ✦ YOUR NEXT ROYAL FEAST

                </span>

                <h2>Reorder Summary</h2>

                <div class="card-divider"></div>


                <div class="summary-row">

                    <span>Restaurant</span>

                    <strong>

                        <%= esc(
                            details.getRestaurantName()
                        ) %>

                    </strong>

                </div>


                <div class="summary-row">

                    <span>Total Quantity</span>

                    <strong>

                        <%= details.getTotalQuantity() %>

                    </strong>

                </div>


                <div class="summary-row">

                    <span>Previous Total</span>

                    <strong>

                        ₹<%= details.getPreviousTotal() %>

                    </strong>

                </div>


                <div class="summary-total">

                    <span>Current Total</span>

                    <strong>

                        <% if (details.canReorder()) { %>

                            ₹<%= details.getCurrentTotal() %>

                        <% } else { %>

                            Unavailable

                        <% } %>

                    </strong>

                </div>


                <div class="royal-note">

                    <span>♛</span>

                    <p>

                        Your food will be added to your cart
                        using current prices. You can review
                        your selections before checkout.

                    </p>

                </div>


                <% if (details.canReorder()) { %>

                    <button type="submit"
                            class="gold-button">

                        ↻ Add Items to Cart

                    </button>

                <% } else { %>

                    <button type="button"
                            class="gold-button disabled-button"
                            disabled>

                        Reorder Unavailable

                    </button>

                <% } %>


                <a class="outline-button"

                   href="${pageContext.request.contextPath}/my-orders">

                    ← Back to My Orders

                </a>


                <p class="secure-note">

                    ✦ FAVOURITE FOOD · ROYAL EXPERIENCE ✦

                </p>

            </aside>

        </form>

    </main>


    <!-- FOOTER -->

    <footer class="royal-footer">

        <h3>♛ ROYAL FEAST</h3>

        <p>

            Exceptional Taste. Extraordinary Experience.

        </p>

    </footer>

</body>

</html>