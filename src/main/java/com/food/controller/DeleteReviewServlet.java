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

@WebServlet("/delete-review")
public class DeleteReviewServlet extends HttpServlet {

    private static final long serialVersionUID = 1L;

    private final ReviewManagementDAO reviewDAO =
            new ReviewManagementDAOImpl();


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

            request.setAttribute("review", review);

            request.setAttribute(
                    "csrfToken",
                    ReviewManagementSecurity.getToken(
                            session
                    )
            );

            request.getRequestDispatcher(
                    "/WEB-INF/views/delete-review.jsp"
            ).forward(request, response);

        } catch (SQLException e) {

            log("Unable to retrieve review", e);

            response.sendError(
                    500, "Unable to retrieve review."
            );
        }
    }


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

        if (!"DELETE".equals(
                request.getParameter("confirmation")
        )) {

            response.sendError(
                    400, "Confirmation is required."
            );

            return;
        }

        try {

            boolean deleted = reviewDAO.deleteReview(
                    type,
                    reviewId,
                    user.getUserId()
            );

            if (!deleted) {

                response.sendError(404, "Review not found.");
                return;
            }

            session.setAttribute(
                    "reviewManagementSuccess",
                    "Your review has been deleted successfully."
            );

            response.sendRedirect(
                    request.getContextPath()
                    + "/my-reviews"
            );

        } catch (SQLException e) {

            log("Unable to delete review", e);

            response.sendError(
                    500, "Unable to delete review."
            );
        }
    }
}