package com.food.controller;

import java.io.IOException;
import java.sql.SQLException;
import java.util.List;

import com.food.dao.ReviewDAO;
import com.food.daoimpl.ReviewDAOImpl;
import com.food.model.User;
import com.food.model.ReviewTarget;
import com.food.util.ReviewSecurity;

import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.*;

@WebServlet("/review")
public class ReviewServlet extends HttpServlet {

    private static final long serialVersionUID = 1L;

    private final ReviewDAO reviewDAO =
        new ReviewDAOImpl();


    // ==========================================
    // DISPLAY REVIEW PAGE
    // ==========================================

    @Override
    protected void doGet(
            HttpServletRequest request,
            HttpServletResponse response)
            throws ServletException, IOException {

        response.setHeader(
            "Cache-Control", "no-store"
        );

        HttpSession session =
            request.getSession(false);

        User user =
            ReviewSecurity.getCustomer(session);

        if (user == null) {

            response.sendRedirect(
                request.getContextPath() + "/login"
            );

            return;
        }

        int orderId = ReviewSecurity.positiveId(
            request.getParameter("orderId")
        );

        if (orderId <= 0) {

            response.sendError(
                400, "Invalid order ID."
            );

            return;
        }

        try {

            // Verify order status and ownership

            if (!reviewDAO.isDeliveredOrder(
                    orderId, user.getUserId())) {

                response.sendError(
                    404,
                    "Eligible delivered order not found."
                );

                return;
            }

            List<ReviewTarget> restaurantTargets =
                reviewDAO.getReviewTargets(
                    orderId,
                    user.getUserId(),
                    "RESTAURANT"
                );

            List<ReviewTarget> foodTargets =
                reviewDAO.getReviewTargets(
                    orderId,
                    user.getUserId(),
                    "FOOD"
                );

            request.setAttribute(
                "restaurantTargets",
                restaurantTargets
            );

            request.setAttribute(
                "foodTargets",
                foodTargets
            );

            request.setAttribute("orderId", orderId);

            request.setAttribute(
                "reviewToken",
                ReviewSecurity.getToken(session)
            );

            synchronized (session) {

                request.setAttribute(
                    "reviewSuccess",
                    session.getAttribute("reviewSuccess")
                );

                request.setAttribute(
                    "reviewError",
                    session.getAttribute("reviewError")
                );

                session.removeAttribute("reviewSuccess");
                session.removeAttribute("reviewError");
            }

            request.getRequestDispatcher(
                "/WEB-INF/views/review.jsp"
            ).forward(request, response);

        } catch (SQLException e) {

            log("Unable to retrieve review targets", e);

            response.sendError(
                500,
                "Unable to load review information."
            );
        }
    }


    // ==========================================
    // ADD OR UPDATE REVIEW
    // ==========================================

    @Override
    protected void doPost(
            HttpServletRequest request,
            HttpServletResponse response)
            throws ServletException, IOException {

        request.setCharacterEncoding("UTF-8");

        response.setHeader(
            "Cache-Control", "no-store"
        );

        HttpSession session =
            request.getSession(false);

        User user =
            ReviewSecurity.getCustomer(session);

        if (user == null) {

            response.sendRedirect(
                request.getContextPath() + "/login"
            );

            return;
        }


        // STEP 1: Validate CSRF token

        if (!ReviewSecurity.validToken(
                session,
                request.getParameter("reviewToken"))) {

            response.sendError(
                403, "Invalid security token."
            );

            return;
        }


        // STEP 2: Read submitted values

        int orderId = ReviewSecurity.positiveId(
            request.getParameter("orderId")
        );

        int targetId = ReviewSecurity.positiveId(
            request.getParameter("targetId")
        );

        int rating = ReviewSecurity.positiveId(
            request.getParameter("rating")
        );

        String type = request.getParameter("type");

        String action = request.getParameter("action");

        String reviewText =
            request.getParameter("reviewText");

        reviewText = reviewText == null
            ? ""
            : reviewText.trim();


        // STEP 3: Validate IDs and action

        if (orderId <= 0 ||
            targetId <= 0 ||
            !ReviewSecurity.validType(type) ||
            !("add".equals(action) ||
              "edit".equals(action))) {

            response.sendError(
                400, "Invalid review request."
            );

            return;
        }


        // STEP 4: Validate rating and review

        if (rating < 1 || rating > 5) {

            response.sendError(
                400,
                "Please select a rating from 1 to 5."
            );

            return;
        }

        if (reviewText.length() > 1000) {

            response.sendError(
                400,
                "Review cannot exceed 1000 characters."
            );

            return;
        }


        try {

            // STEP 5: Verify delivered order ownership

            if (!reviewDAO.isDeliveredOrder(
                    orderId, user.getUserId())) {

                response.sendError(
                    404,
                    "Eligible delivered order not found."
                );

                return;
            }


            // STEP 6: Verify review target

            List<ReviewTarget> targets =
                reviewDAO.getReviewTargets(
                    orderId,
                    user.getUserId(),
                    type
                );

            ReviewTarget selectedTarget = null;

            for (ReviewTarget target : targets) {

                if (target.targetId() == targetId) {

                    selectedTarget = target;

                    break;
                }
            }

            if (selectedTarget == null) {

                response.sendError(
                    404,
                    "This item does not belong to your order."
                );

                return;
            }


            // STEP 7: Prevent duplicate reviews

            if ("add".equals(action) &&
                selectedTarget.reviewed()) {

                session.setAttribute(
                    "reviewError",
                    "You have already reviewed this selection. " +
                    "You can edit your existing review."
                );

                redirectToReview(
                    request, response, orderId
                );

                return;
            }


            // STEP 8: Verify review exists before editing

            if ("edit".equals(action) &&
                !selectedTarget.reviewed()) {

                response.sendError(
                    404, "Review not found."
                );

                return;
            }


            // STEP 9: Save to database

            boolean saved;

            if ("add".equals(action)) {

                saved = reviewDAO.addReview(
                    user.getUserId(),
                    orderId,
                    targetId,
                    type,
                    rating,
                    reviewText
                );

            } else {

                saved = reviewDAO.updateReview(
                    user.getUserId(),
                    orderId,
                    targetId,
                    type,
                    rating,
                    reviewText
                );
            }


            // STEP 10: Display notification

            if (saved) {

                session.setAttribute(
                    "reviewSuccess",

                    "add".equals(action)

                    ? "Your royal review has been submitted!"
                    : "Your royal review has been updated!"
                );

            } else {

                session.setAttribute(
                    "reviewError",
                    "No review was saved. It may already exist " +
                    "or the order is no longer eligible."
                );
            }


            // STEP 11: POST-Redirect-GET

            redirectToReview(
                request, response, orderId
            );

        } catch (SQLException e) {

            log("Review submission failed", e);

            response.sendError(
                500,
                "Unable to save your review."
            );
        }
    }


    // ==========================================
    // COMMON REDIRECT METHOD
    // ==========================================

    private void redirectToReview(
            HttpServletRequest request,
            HttpServletResponse response,
            int orderId)
            throws IOException {

        response.sendRedirect(

            request.getContextPath() +
            "/review?orderId=" + orderId

        );
    }
}