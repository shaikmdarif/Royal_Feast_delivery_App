package com.food.controller;

import java.io.IOException;
import java.sql.SQLException;

import com.food.dao.ReviewManagementDAO;
import com.food.daoimpl.ReviewManagementDAOImpl;
import com.food.model.ManagedReview;
import com.food.model.User;
import com.food.util.ReviewManagementSecurity;

import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.*;

@WebServlet("/edit-review")
public class EditReviewServlet extends HttpServlet {

    private static final long serialVersionUID = 1L;

    private final ReviewManagementDAO reviewDAO =
            new ReviewManagementDAOImpl();


    // ==========================================
    // DISPLAY EDIT REVIEW PAGE
    // ==========================================

    @Override
    protected void doGet(
            HttpServletRequest request,
            HttpServletResponse response
    ) throws ServletException, IOException {

        response.setHeader("Cache-Control", "no-store");

        HttpSession session = request.getSession(false);

        User user =
                ReviewManagementSecurity.getCustomer(
                        session
                );

        if (user == null) {

            response.sendRedirect(
                    request.getContextPath() + "/login"
            );

            return;
        }

        String type = request.getParameter("type");

        int reviewId;

        try {

            reviewId =
                ReviewManagementSecurity.parsePositiveId(
                    request.getParameter("reviewId")
                );

        } catch (NumberFormatException e) {

            response.sendError(400, "Invalid review ID.");
            return;
        }

        if (!ReviewManagementSecurity.isValidType(type)) {

            response.sendError(400, "Invalid review type.");
            return;
        }

        try {

            ManagedReview review =
                    reviewDAO.getOwnedReview(
                            type,
                            reviewId,
                            user.getUserId()
                    );

            if (review == null) {

                response.sendError(404, "Review not found.");
                return;
            }

            showPage(request, response, session, review);

        } catch (SQLException e) {

            log("Unable to load review", e);

            response.sendError(
                    500, "Unable to load review."
            );
        }
    }


    // ==========================================
    // PROCESS REVIEW UPDATE
    // ==========================================

    @Override
    protected void doPost(
            HttpServletRequest request,
            HttpServletResponse response
    ) throws ServletException, IOException {

        request.setCharacterEncoding("UTF-8");

        response.setHeader("Cache-Control", "no-store");

        HttpSession session = request.getSession(false);

        User user =
                ReviewManagementSecurity.getCustomer(
                        session
                );

        if (user == null) {

            response.sendRedirect(
                    request.getContextPath() + "/login"
            );

            return;
        }

        // CSRF validation

        if (!ReviewManagementSecurity.validateToken(
                session,
                request.getParameter("csrfToken")
        )) {

            response.sendError(
                    403, "Invalid security token."
            );

            return;
        }

        String type = request.getParameter("type");

        if (!ReviewManagementSecurity.isValidType(type)) {

            response.sendError(400, "Invalid review type.");
            return;
        }

        int reviewId;

        try {

            reviewId =
                ReviewManagementSecurity.parsePositiveId(
                    request.getParameter("reviewId")
                );

        } catch (NumberFormatException e) {

            response.sendError(400, "Invalid review ID.");
            return;
        }

        String reviewText =
                request.getParameter("reviewText");

        reviewText = reviewText == null
                ? "" : reviewText.trim();

        int rating = 0;

        try {

            rating = Integer.parseInt(
                    request.getParameter("rating")
            );

        } catch (NumberFormatException e) {

            rating = 0;
        }

        try {

            // Check ownership again on POST

            ManagedReview review =
                    reviewDAO.getOwnedReview(
                            type,
                            reviewId,
                            user.getUserId()
                    );

            if (review == null) {

                response.sendError(404, "Review not found.");
                return;
            }

            // Server-side rating validation

            if (rating < 1 || rating > 5) {

                request.setAttribute(
                        "errorMessage",
                        "Please select a rating from 1 to 5."
                );

                review.setReviewText(reviewText);

                response.setStatus(400);

                showPage(
                        request, response, session, review
                );

                return;
            }

            // Server-side text validation

            if (reviewText.length() > 1000) {

                request.setAttribute(
                        "errorMessage",
                        "Review cannot exceed 1000 characters."
                );

                review.setRating(rating);
                review.setReviewText(reviewText);

                response.setStatus(400);

                showPage(
                        request, response, session, review
                );

                return;
            }

            boolean updated = reviewDAO.updateReview(
                    type,
                    reviewId,
                    user.getUserId(),
                    rating,
                    reviewText
            );

            if (!updated) {

                response.sendError(
                        409,
                        "Review could not be updated. "
                        + "Check the current order status."
                );

                return;
            }

            session.setAttribute(
                    "reviewManagementSuccess",
                    "Your royal review has been "
                    + "updated successfully!"
            );

            // POST-Redirect-GET

            response.sendRedirect(
                    request.getContextPath()
                    + "/my-reviews"
            );

        } catch (SQLException e) {

            log("Unable to update review", e);

            response.sendError(
                    500, "Unable to update review."
            );
        }
    }


    private void showPage(
            HttpServletRequest request,
            HttpServletResponse response,
            HttpSession session,
            ManagedReview review
    ) throws ServletException, IOException {

        request.setAttribute("review", review);

        request.setAttribute(
                "csrfToken",
                ReviewManagementSecurity.getToken(session)
        );

        request.getRequestDispatcher(
                "/WEB-INF/views/edit-review.jsp"
        ).forward(request, response);
    }
}