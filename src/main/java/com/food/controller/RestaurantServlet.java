
package com.food.controller;

import java.io.IOException;
import java.util.List;

import com.food.dao.RestaurantDAO;
import com.food.daoimpl.RestaurantDAOImpl;
import com.food.model.Restaurant;
import com.food.model.User;

import java.sql.SQLException;
import java.util.Collections;

import java.sql.SQLException;
import java.util.Map;

import com.food.model.RatingSummary;
import com.food.dao.ReviewManagementDAO;
import com.food.daoimpl.ReviewManagementDAOImpl;

import com.food.model.User;
import com.food.daoimpl.FavouriteDAOImpl;
import com.food.util.FavouriteSecurity;
import jakarta.servlet.http.HttpSession;

import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;

@WebServlet("/restaurants")
public class RestaurantServlet extends HttpServlet {

    private static final long serialVersionUID = 1L;

    private RestaurantDAO restaurantDAO;
    
    private final ReviewManagementDAO reviewManagementDAO =
            new ReviewManagementDAOImpl();

    @Override
    public void init() throws ServletException {

        restaurantDAO = new RestaurantDAOImpl();
    }

    @Override
    protected void doGet(HttpServletRequest request,
                         HttpServletResponse response)
            throws ServletException, IOException {

        // 1. Check customer session
        HttpSession session = request.getSession(false);

        if (session == null ||
            session.getAttribute("currentUser") == null) {

            response.sendRedirect(
                request.getContextPath() + "/login"
            );

            return;
        }

        User user = (User) session.getAttribute("currentUser");

        // 2. Allow only customers
        if (!"CUSTOMER".equals(user.getRole())) {

            response.sendError(
                HttpServletResponse.SC_FORBIDDEN
            );

            return;
        }

        response.setHeader("Cache-Control", "no-store");

        // 3. Receive search and filter parameters
        String keyword = request.getParameter("keyword");
        String cuisine = request.getParameter("cuisine");

        keyword = keyword == null ? "" : keyword.trim();
        cuisine = cuisine == null ? "" : cuisine.trim();

        List<Restaurant> restaurants;

        try {

            // 4. Search restaurants
            if (!keyword.isEmpty()) {

                restaurants =
                    restaurantDAO.searchRestaurants(keyword);

                // Apply cuisine filter as well
                if (!cuisine.isEmpty()) {

                    final String selectedCuisine = cuisine;

                    restaurants.removeIf(r ->
                        !selectedCuisine.equalsIgnoreCase(
                            r.getCuisineType()
                        )
                    );
                }

            }

            // 5. Filter by cuisine
            else if (!cuisine.isEmpty()) {

                restaurants =
                    restaurantDAO.getRestaurantsByCuisine(cuisine);

            }

            // 6. Display all active restaurants
            else {

                restaurants =
                    restaurantDAO.getActiveRestaurants();
            }

            // 7. Send data to JSP
            request.setAttribute("restaurants", restaurants);
            request.setAttribute("keyword", keyword);
            request.setAttribute("selectedCuisine", cuisine);

            request.setAttribute(
                "restaurantCount", restaurants.size()
            );

        } catch (RuntimeException e) {

            throw new ServletException(
                "Unable to load restaurants", e
            );
        }
        
        HttpSession favouriteSession =
        	    request.getSession(false);

        	User favouriteCustomer =
        	    FavouriteSecurity.getCustomer(favouriteSession);

        	if (favouriteCustomer != null) {

        	    try {

        	        request.setAttribute(

        	            "favouriteRestaurantIds",

        	            new FavouriteDAOImpl()
        	                .getFavouriteRestaurantIds(
        	                    favouriteCustomer.getUserId()
        	                )
        	        );

        	        request.setAttribute(

        	            "favouriteToken",

        	            FavouriteSecurity.getToken(
        	                favouriteSession
        	            )
        	        );

        	    } catch (SQLException e) {

        	        log("Unable to retrieve favourite restaurants", e);

        	        request.setAttribute(
        	            "favouritesLoadFailed", true
        	        );
        	    }

        	} else {

        	    request.setAttribute(

        	        "favouriteRestaurantIds",

        	        Collections.emptySet()
        	    );
        	}
        	
        	// ==========================================
        	// LOAD RESTAURANT RATINGS
        	// ==========================================

        	try {

        	    Map<Integer, RatingSummary> restaurantRatings =
        	        reviewManagementDAO
        	            .getAllRatingSummaries("RESTAURANT");

        	    request.setAttribute(
        	        "restaurantRatings",
        	        restaurantRatings
        	    );

        	} catch (SQLException e) {

        	    log("Unable to load restaurant ratings", e);

        	    request.setAttribute(
        	        "ratingsLoadFailed",
        	        Boolean.TRUE
        	    );
        	}

        // 8. Forward request to JSP
        request.getRequestDispatcher(
            "/WEB-INF/views/restaurants.jsp"
        ).forward(request, response);
    }
}
