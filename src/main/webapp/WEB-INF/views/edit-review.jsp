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

    String token = ReviewManagementSecurity.esc(
        (String) request.getAttribute("csrfToken")
    );
%>

<!DOCTYPE html>
<html lang="en">
<head>

    <meta charset="UTF-8">

    <meta name="viewport"
          content="width=device-width, initial-scale=1.0">

    <title>Royal Feast | Edit Review</title>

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

        <div class="rm-symbol">✎</div>

        <div class="rm-eyebrow">
            ✦ YOUR ROYAL VOICE ✦
        </div>

        <h1>Edit Your Royal Review</h1>

        <p class="rm-subtitle">
            Your feedback helps us serve you better.
        </p>

        <% if (request.getAttribute("errorMessage") != null) { %>

            <div class="rm-error" role="alert">

                <%= ReviewManagementSecurity.esc(
                    (String) request.getAttribute("errorMessage")
                ) %>

            </div>

        <% } %>

        <div class="rm-summary">

            <span class="rm-eyebrow">

                <%= "FOOD".equals(review.getType())
                    ? "FOOD REVIEW"
                    : "RESTAURANT REVIEW" %>

            </span>

            <h2>

                <%= ReviewManagementSecurity.esc(
                    review.getTargetName()
                ) %>

            </h2>

            <p class="rm-muted">

                Order #<%= String.format(
                    "RF-%04d", review.getOrderId()
                ) %>

            </p>

        </div>

        <form action="${pageContext.request.contextPath}/edit-review"
              method="post">

            <input type="hidden"
                   name="reviewId"
                   value="<%= review.getReviewId() %>">

            <input type="hidden"
                   name="type"
                   value="<%= review.getType() %>">

            <input type="hidden"
                   name="csrfToken"
                   value="<%= token %>">

            <fieldset class="rm-rating-field">

                <legend>Update Your Rating</legend>

                <div class="rm-stars">

                    <% for (int i = 5; i >= 1; i--) { %>

                        <input type="radio"
                               id="star<%= i %>"
                               name="rating"
                               value="<%= i %>"
                               <%= review.getRating() == i
                                   ? "checked" : "" %>
                               required>

                        <label for="star<%= i %>"
                               title="<%= i %> stars"
                               aria-label="<%= i %> stars">

                            ★

                        </label>

                    <% } %>

                </div>

                <div class="rm-rating-labels">
                    <span>1 — Poor</span>
                    <span>5 — Excellent</span>
                </div>

            </fieldset>

            <label class="rm-label" for="reviewText">
                Update Your Review (Optional)
            </label>

            <textarea id="reviewText"
                      name="reviewText"
                      maxlength="1000"
                      rows="6"
                      placeholder="Share your royal experience..."><%= ReviewManagementSecurity.esc(
                          review.getReviewText()
                      ) %></textarea>

            <p class="rm-limit">
                Maximum 1000 characters.
            </p>

            <button type="submit" class="rm-gold-button">
                Save My Review →
            </button>

            <a class="rm-outline-button"
               href="${pageContext.request.contextPath}/my-reviews">

                Cancel Changes

            </a>

        </form>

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