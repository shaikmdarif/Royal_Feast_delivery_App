<%@ page contentType="text/html; charset=UTF-8"
    pageEncoding="UTF-8"
    import="com.food.model.ManagedReview,
            com.food.util.ReviewManagementSecurity" %>

<%
    ManagedReview review =
        (ManagedReview) request.getAttribute("review");

    if (review == null) {

        response.sendRedirect(
            request.getContextPath() + "/my-reviews"
        );

        return;
    }
%>

<!DOCTYPE html>
<html lang="en">
<head>

    <meta charset="UTF-8">

    <meta name="viewport"
          content="width=device-width, initial-scale=1.0">

    <title>Royal Feast | Delete Review</title>

    <link rel="stylesheet"
          href="${pageContext.request.contextPath}/assets/css/review-management.css">

</head>

<body>

<header class="rm-navbar">

    <a class="rm-brand"
       href="${pageContext.request.contextPath}/home">
        ♛ ROYAL FEAST
    </a>

    <a class="rm-back"
       href="${pageContext.request.contextPath}/my-reviews">
        ← My Reviews
    </a>

</header>

<main class="rm-container rm-narrow">

    <section class="rm-card rm-form-card">

        <div class="rm-symbol rm-danger-symbol">×</div>

        <span class="rm-eyebrow">
            ✦ YOUR ROYAL VOICE ✦
        </span>

        <h1>Delete Your Review?</h1>

        <p class="rm-subtitle">
            Please review your feedback before
            confirming deletion.
        </p>

        <div class="rm-summary">

            <h2>

                <%= ReviewManagementSecurity.esc(
                    review.getTargetName()
                ) %>

            </h2>

            <div class="rm-display-stars">

                <% for (int i = 1; i <= 5; i++) { %>

                    <%= i <= review.getRating()
                        ? "★" : "☆" %>

                <% } %>

                <small><%= review.getRating() %>/5</small>

            </div>

            <p class="rm-muted">

                Order #<%= String.format(
                    "RF-%04d", review.getOrderId()
                ) %>

            </p>

            <div class="rm-comment">

                <%= ReviewManagementSecurity.esc(
                    review.getReviewText() == null
                    || review.getReviewText().isBlank()
                    ? "No written feedback."
                    : review.getReviewText()
                ) %>

            </div>

        </div>

        <div class="rm-warning">

            <strong>⚠ Important Notice</strong>

            <p>
                This review will be permanently removed.
                The average rating and total review count
                will be recalculated automatically.
            </p>

        </div>

        <form action="${pageContext.request.contextPath}/delete-review"
              method="post">

            <input type="hidden"
                   name="reviewId"
                   value="<%= review.getReviewId() %>">

            <input type="hidden"
                   name="type"
                   value="<%= review.getType() %>">

            <input type="hidden"
                   name="csrfToken"
                   value="<%= ReviewManagementSecurity.esc(
                       (String) request.getAttribute("csrfToken")
                   ) %>">

            <input type="hidden"
                   name="confirmation"
                   value="DELETE">

            <button type="submit"
                    class="rm-delete-button">

                × Yes, Delete My Review

            </button>

        </form>

        <a class="rm-gold-button"
           href="${pageContext.request.contextPath}/my-reviews">

            Keep My Review →

        </a>

        <p class="rm-note">
            ✦ YOUR FEEDBACK · OUR INSPIRATION ✦
        </p>

    </section>

</main>

<footer class="rm-footer">
    <h3>♛ ROYAL FEAST</h3>
    <p>Exceptional Taste. Extraordinary Experience.</p>
</footer>

</body>
</html>