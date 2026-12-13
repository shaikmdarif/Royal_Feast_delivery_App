<%@ page contentType="text/html; charset=UTF-8"
    pageEncoding="UTF-8"
    import="java.util.List,
            java.util.Locale,
            java.text.SimpleDateFormat,
            com.food.model.ManagedReview,
            com.food.model.RatingSummary,
            com.food.util.ReviewManagementSecurity" %>

<%
    String type =
        (String) request.getAttribute("reviewType");

    String targetName =
        (String) request.getAttribute("targetName");

    RatingSummary summary =
        (RatingSummary) request.getAttribute("ratingSummary");

    List<ManagedReview> reviews =
        (List<ManagedReview>)
            request.getAttribute("publicReviews");

    if (summary == null || reviews == null) {

        response.sendRedirect(
            request.getContextPath() + "/home"
        );

        return;
    }

    String backPath = "FOOD".equals(type)
        ? "/menu" : "/restaurants";

    SimpleDateFormat dateFormat =
        new SimpleDateFormat(
            "dd MMM yyyy", Locale.ENGLISH
        );
%>

<!DOCTYPE html>
<html lang="en">

<head>

    <meta charset="UTF-8">

    <meta name="viewport"
          content="width=device-width, initial-scale=1.0">

    <title>Royal Feast | Customer Reviews</title>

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
       href="${pageContext.request.contextPath}<%= backPath %>">

        ← <%= "FOOD".equals(type)
            ? "Back to Menu"
            : "Back to Restaurants" %>

    </a>

</header>

<main class="rm-container">

    <div class="rm-page-heading">

        <span class="rm-eyebrow">
            ✦ THE VOICE OF OUR ROYAL GUESTS ✦
        </span>

        <h1>Customer Ratings &amp; Reviews</h1>

        <h2>

            <%= ReviewManagementSecurity.esc(
                targetName
            ) %>

        </h2>

        <p class="rm-subtitle">
            Discover authentic feedback from
            verified Royal Feast customers.
        </p>

    </div>


    <!-- RATING SUMMARY -->

    <section class="rm-card rm-rating-overview">

        <div class="rm-average">

            <span class="rm-eyebrow">
                OVERALL RATING
            </span>

            <% if (summary.hasReviews()) { %>

                <strong class="rm-average-number">

                    <%= String.format(
                        Locale.US,
                        "%.1f",
                        summary.getAverageRating()
                    ) %>

                </strong>

                <div class="rm-display-stars">

                    <% for (int i = 1; i <= 5; i++) { %>

                        <%= i <= Math.round(
                            summary.getAverageRating()
                        ) ? "★" : "☆" %>

                    <% } %>

                </div>

                <p class="rm-muted">
                    Based on <%= summary.getTotalReviews() %>
                    verified review(s)
                </p>

            <% } else { %>

                <strong class="rm-average-number">—</strong>

                <div class="rm-display-stars">☆☆☆☆☆</div>

                <p class="rm-muted">Not rated yet</p>

            <% } %>

        </div>


        <!-- FIVE STAR DISTRIBUTION -->

        <div class="rm-distribution">

            <h2>Rating Distribution</h2>

            <% for (int star = 5; star >= 1; star--) { %>

                <div class="rm-distribution-row">

                    <span class="rm-star-label">

                        <%= star %> ★

                    </span>

                    <div class="rm-progress-track">

                        <div class="rm-progress-fill"
                             style="width:<%= String.format(
                                 Locale.US,
                                 "%.2f",
                                 summary.getPercentage(star)
                             ) %>%">

                        </div>

                    </div>

                    <span class="rm-distribution-count">

                        <%= summary.getStarCount(star) %>

                    </span>

                </div>

            <% } %>

        </div>

    </section>


    <!-- CUSTOMER REVIEWS -->

    <div class="rm-section-heading">

        <h2>Verified Customer Experiences</h2>

        <span class="rm-muted">

            <%= reviews.size() %> review(s)

        </span>

    </div>


    <% if (reviews.isEmpty()) { %>

        <section class="rm-card rm-empty">

            <div class="rm-symbol">☆</div>

            <h2>No Reviews Yet</h2>

            <p>
                Be the first to share your experience
                after receiving your order.
            </p>

            <a class="rm-gold-button"
               href="${pageContext.request.contextPath}/my-orders">

                View My Orders →

            </a>

        </section>

    <% } else { %>

        <div class="rm-review-grid">

            <% for (ManagedReview review : reviews) { %>

                <article class="rm-card rm-review-card">

                    <div class="rm-review-header">

                        <div class="rm-customer-avatar">
                            ♛
                        </div>

                        <div class="rm-customer-info">

                            <strong>
                                Royal Feast Customer
                            </strong>

                            <small class="rm-muted">

                                <%= review.getCreatedDate() == null
                                    ? ""
                                    : dateFormat.format(
                                        review.getCreatedDate()
                                    ) %>

                            </small>

                        </div>

                        <span class="rm-verified">
                            ✓ Verified
                        </span>

                    </div>

                    <div class="rm-display-stars">

                        <% for (int i = 1; i <= 5; i++) { %>

                            <%= i <= review.getRating()
                                ? "★" : "☆" %>

                        <% } %>

                        <small>
                            <%= review.getRating() %>/5
                        </small>

                    </div>

                    <div class="rm-comment">

                        <%= ReviewManagementSecurity.esc(
                            review.getReviewText() == null
                            || review.getReviewText().isBlank()
                            ? "Rating submitted without written feedback."
                            : review.getReviewText()
                        ) %>

                    </div>

                    <% if (review.getUpdatedDate() != null
                        && review.getCreatedDate() != null
                        && review.getUpdatedDate().after(
                            review.getCreatedDate()
                        )) { %>

                        <p class="rm-muted rm-edited">
                            Edited:
                            <%= dateFormat.format(
                                review.getUpdatedDate()
                            ) %>
                        </p>

                    <% } %>

                </article>

            <% } %>

        </div>

    <% } %>


    <p class="rm-note">
        ✦ YOUR FEEDBACK · OUR INSPIRATION ✦
    </p>

</main>

<footer class="rm-footer">
    <h3>♛ ROYAL FEAST</h3>
    <p>Exceptional Taste. Extraordinary Experience.</p>
</footer>

</body>
</html>