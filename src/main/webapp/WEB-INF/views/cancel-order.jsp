
<%@ page contentType="text/html; charset=UTF-8"
    pageEncoding="UTF-8"
    import="com.food.model.Order" %>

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
    Order order =
        (Order) request.getAttribute("order");

    if (order == null) {

        response.sendRedirect(
            request.getContextPath() + "/my-orders");

        return;
    }

    String csrfToken =
        (String) request.getAttribute("csrfToken");

    String formattedOrderId =
        String.format("RF-%04d", order.getOrderId());

    String paymentLabel =
        "COD".equals(order.getPaymentMethod())
        ? "Cash on Delivery"
        : "Online Payment";
%>

<!DOCTYPE html>
<html lang="en">

<head>

    <meta charset="UTF-8">

    <meta name="viewport"
          content="width=device-width, initial-scale=1.0">

    <title>Royal Feast | Cancel Order</title>

    <link rel="stylesheet"
          href="${pageContext.request.contextPath}/assets/css/cancel-order.css">

</head>

<body>

    <!-- NAVIGATION BAR -->

    <header class="cancel-navbar">

        <a class="cancel-brand"
           href="${pageContext.request.contextPath}/home">

            ♛ ROYAL FEAST

        </a>

        <a class="cancel-back"
           href="${pageContext.request.contextPath}/my-orders">

            ← My Orders

        </a>

    </header>


    <!-- MAIN CONTENT -->

    <main class="cancel-container">

        <section class="cancel-card">

            <div class="warning-icon">!</div>

            <span class="cancel-eyebrow">

                ✦ YOUR ROYAL JOURNEY ✦

            </span>

            <h1>Cancel Your Order?</h1>

            <p class="cancel-description">

                We are sorry to see you change your mind.
                Please review your order details before
                confirming cancellation.

            </p>


            <!-- ORDER INFORMATION -->

            <div class="cancel-summary">

                <h2>Order Summary</h2>

                <div class="cancel-row">

                    <span>Order ID</span>

                    <strong>#<%= formattedOrderId %></strong>

                </div>

                <div class="cancel-row">

                    <span>Current Status</span>

                    <strong class="cancel-status">

                        <%= esc(order.getStatus()) %>

                    </strong>

                </div>

                <div class="cancel-row">

                    <span>Payment Method</span>

                    <strong><%= paymentLabel %></strong>

                </div>

                <div class="cancel-total">

                    <span>Total Amount</span>

                    <strong>

                        ₹<%= order.getTotalAmount() %>

                    </strong>

                </div>

            </div>


            <!-- CANCELLATION WARNING -->

            <div class="cancel-warning">

                <span>⚠</span>

                <div>

                    <strong>Important Notice</strong>

                    <p>

                        Once cancelled, this order cannot
                        be restored. Cancellation is allowed
                        only before food preparation begins.

                    </p>

                </div>

            </div>

            <% if ("ONLINE".equals(
                    order.getPaymentMethod())) { %>

                <div class="cancel-warning">

                    <span>₹</span>

                    <div>

                        <strong>Online Payment Notice</strong>

                        <p>
                            Cancelling an order does not
                            automatically process a refund.
                        </p>

                    </div>

                </div>

            <% } %>


            <!-- SECURE CANCELLATION FORM -->

            <form method="post"
                  action="${pageContext.request.contextPath}/cancel-order">

                <input type="hidden"
                       name="orderId"
                       value="<%= order.getOrderId() %>">

                <input type="hidden"
                       name="csrfToken"
                       value="<%= esc(csrfToken) %>">

                <button type="submit"
                        class="confirm-cancel-btn">

                    ✕ Yes, Cancel My Order

                </button>

            </form>


            <!-- KEEP ORDER -->

            <a class="keep-order-btn"
               href="${pageContext.request.contextPath}/my-orders">

                Keep My Order →

            </a>

            <p class="cancel-footer-note">

                ✦ EXCEPTIONAL TASTE · ROYAL EXPERIENCE ✦

            </p>

        </section>

    </main>


    <!-- FOOTER -->

    <footer class="cancel-footer">

        <h3>♛ ROYAL FEAST</h3>

        <p>Exceptional Taste. Extraordinary Experience.</p>

    </footer>

</body>

</html>
