package com.food.controller;

import java.io.IOException;
import java.sql.SQLException;

import com.food.dao.ReviewManagementDAO;
import com.food.daoimpl.ReviewManagementDAOImpl;

import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.*;

@WebServlet("/public-reviews")
public class PublicReviewsServlet extends HttpServlet {

    private static final long serialVersionUID = 1L;

    private final ReviewManagementDAO reviewDAO =
            new ReviewManagementDAOImpl();

    @Override
    protected void doGet(
            HttpServletRequest request,
            HttpServletResponse response
    ) throws ServletException, IOException {

        String type = request.getParameter("type");

        if (!"FOOD".equals(type)
                && !"RESTAURANT".equals(type)) {

            response.sendError(400, "Invalid review type.");
            return;
        }

        int targetId;

        try {

            targetId = Integer.parseInt(
                    request.getParameter("id")
            );

            if (targetId <= 0) {
                throw new NumberFormatException();
            }

        } catch (NumberFormatException e) {

            response.sendError(400, "Invalid target ID.");
            return;
        }

        try {

            String targetName =
                    reviewDAO.getTargetName(
                            type, targetId
                    );

            if (targetName == null) {

                response.sendError(404, "Item not found.");
                return;
            }

            request.setAttribute("reviewType", type);

            request.setAttribute("targetId", targetId);

            request.setAttribute(
                    "targetName", targetName
            );

            request.setAttribute(
                    "ratingSummary",
                    reviewDAO.getRatingSummary(
                            type, targetId
                    )
            );

            request.setAttribute(
                    "publicReviews",
                    reviewDAO.getPublicReviews(
                            type, targetId
                    )
            );

            request.getRequestDispatcher(
                    "/WEB-INF/views/public-reviews.jsp"
            ).forward(request, response);

        } catch (SQLException e) {

            log("Unable to retrieve public reviews", e);

            response.sendError(
                    500, "Unable to retrieve reviews."
            );
        }
    }
}