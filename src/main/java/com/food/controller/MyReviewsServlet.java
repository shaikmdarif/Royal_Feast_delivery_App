package com.food.controller;

import java.io.IOException;
import java.sql.SQLException;
import java.util.List;

import com.food.dao.ReviewDAO;
import com.food.daoimpl.ReviewDAOImpl;
import com.food.model.User;
import com.food.model.RestaurantReview;
import com.food.model.FoodReview;
import com.food.util.ReviewSecurity;

import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.*;

@WebServlet("/my-reviews")
public class MyReviewsServlet extends HttpServlet {

    private static final long serialVersionUID = 1L;

    private final ReviewDAO reviewDAO =
        new ReviewDAOImpl();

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

        try {

            List<RestaurantReview> restaurantReviews =
                reviewDAO.getRestaurantReviews(
                    user.getUserId()
                );

            List<FoodReview> foodReviews =
                reviewDAO.getFoodReviews(
                    user.getUserId()
                );

            request.setAttribute(
                "restaurantReviews",
                restaurantReviews
            );

            request.setAttribute(
                "foodReviews",
                foodReviews
            );

            request.setAttribute(
                "totalReviews",
                restaurantReviews.size() +
                foodReviews.size()
            );

            synchronized (session) {

                request.setAttribute(
                    "reviewSuccess",
                    session.getAttribute("reviewSuccess")
                );

                session.removeAttribute("reviewSuccess");
            }

            request.getRequestDispatcher(
                "/WEB-INF/views/my-reviews.jsp"
            ).forward(request, response);

        } catch (SQLException e) {

            log("Unable to retrieve customer reviews", e);

            response.sendError(
                500,
                "Unable to load your reviews."
            );
        }
    }
}