package com.food.controller;

import java.io.IOException;
import java.sql.SQLException;

import java.util.ArrayList;
import java.util.List;
import java.util.Set;
import java.util.HashSet;
import java.util.Collections;
import java.util.Objects;

import com.food.dao.MenuDAO;
import com.food.dao.RestaurantDAO;

import com.food.daoimpl.MenuDAOImpl;
import com.food.daoimpl.RestaurantDAOImpl;
import com.food.daoimpl.FavouriteDAOImpl;

import com.food.model.MenuItem;
import com.food.model.Category;
import com.food.model.Restaurant;
import com.food.model.User;

import java.util.Map;

import com.food.model.RatingSummary;
import com.food.dao.ReviewManagementDAO;
import com.food.daoimpl.ReviewManagementDAOImpl;

import com.food.util.FavouriteSecurity;

import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;

@WebServlet("/menu")
public class MenuServlet extends HttpServlet {

    private static final long serialVersionUID = 1L;

    private MenuDAO menuDAO;

    private RestaurantDAO restaurantDAO;

    private FavouriteDAOImpl favouriteDAO;
    
    private final ReviewManagementDAO reviewManagementDAO =
            new ReviewManagementDAOImpl();


    // ==========================================
    // INITIALIZE DAO OBJECTS
    // ==========================================

    @Override
    public void init() throws ServletException {

        menuDAO = new MenuDAOImpl();

        restaurantDAO = new RestaurantDAOImpl();

        favouriteDAO = new FavouriteDAOImpl();
    }


    @Override
    protected void doGet(
            HttpServletRequest request,
            HttpServletResponse response)

            throws ServletException, IOException {


        // ==========================================
        // STEP 1: CUSTOMER SESSION VALIDATION
        // ==========================================

        HttpSession session =
            request.getSession(false);

        if (session == null ||
            !(session.getAttribute("currentUser")
                instanceof User)) {

            response.sendRedirect(
                request.getContextPath() + "/login"
            );

            return;
        }

        User user =
            (User) session.getAttribute("currentUser");


        // Allow customers only

        if (!"CUSTOMER".equals(user.getRole())) {

            response.sendError(
                HttpServletResponse.SC_FORBIDDEN
            );

            return;
        }

        response.setHeader(
            "Cache-Control", "no-store"
        );


        // ==========================================
        // STEP 2: GET REQUEST PARAMETERS
        // ==========================================

        String restaurantIdParam =
            request.getParameter("restaurantId");

        String categoryId =
            request.getParameter("category");

        String foodType =
            request.getParameter("type");

        String search =
            request.getParameter("search");


        // ==========================================
        // STEP 3: VALIDATE SELECTED RESTAURANT
        // ==========================================

        Restaurant selectedRestaurant = null;

        Integer restaurantId = null;


        if (restaurantIdParam != null &&
            !restaurantIdParam.trim().isEmpty()) {

            try {

                restaurantId = Integer.parseInt(
                    restaurantIdParam.trim()
                );

                if (restaurantId <= 0) {

                    response.sendError(
                        HttpServletResponse.SC_BAD_REQUEST
                    );

                    return;
                }

            } catch (NumberFormatException e) {

                response.sendError(
                    HttpServletResponse.SC_BAD_REQUEST,
                    "Invalid restaurant ID."
                );

                return;
            }


            selectedRestaurant =
                restaurantDAO.getRestaurantById(
                    restaurantId
                );


            // Check restaurant availability

            if (selectedRestaurant == null ||
                !selectedRestaurant.isActive()) {

                response.sendError(
                    HttpServletResponse.SC_NOT_FOUND,
                    "Restaurant is unavailable."
                );

                return;
            }
        }


        // ==========================================
        // STEP 4: RETRIEVE MENU AND CATEGORIES
        // ==========================================

        List<MenuItem> menuList;

        List<Category> categoryList =
            menuDAO.getAllCategories();


        // Search food by name

        if (search != null &&
            !search.trim().isEmpty()) {

            menuList =
                menuDAO.searchMenu(search.trim());

        } else {

            menuList =
                menuDAO.getAllMenuItems();
        }


        // Create a modifiable list

        menuList = new ArrayList<>(menuList);


        // ==========================================
        // STEP 5: REMOVE UNAVAILABLE FOOD
        // ==========================================

        menuList.removeIf(
            item -> !item.isAvailable()
        );


        // ==========================================
        // STEP 6: REMOVE INACTIVE RESTAURANT FOOD
        // ==========================================

        List<Restaurant> activeRestaurants =
            restaurantDAO.getActiveRestaurants();

        Set<Integer> activeIds = new HashSet<>();

        for (Restaurant restaurant :
                activeRestaurants) {

            activeIds.add(
                restaurant.getRestaurantId()
            );
        }

        menuList.removeIf(
            item -> !activeIds.contains(
                item.getRestaurantId()
            )
        );


        // ==========================================
        // STEP 7: RESTAURANT FILTER
        // ==========================================

        if (restaurantId != null) {

            final int selectedId = restaurantId;

            menuList.removeIf(
                item ->
                    item.getRestaurantId() != selectedId
            );
        }


        // ==========================================
        // STEP 8: CATEGORY FILTER
        // ==========================================

        if (categoryId != null &&
            !categoryId.trim().isEmpty()) {

            try {

                final int id =
                    Integer.parseInt(
                        categoryId.trim()
                    );

                menuList.removeIf(
                    item -> !Objects.equals(
                        item.getCategoryId(), id
                    )
                );

            } catch (NumberFormatException e) {

                response.sendError(
                    HttpServletResponse.SC_BAD_REQUEST,
                    "Invalid category."
                );

                return;
            }
        }


        // ==========================================
        // STEP 9: FOOD TYPE FILTER
        // ==========================================

        if ("VEG".equals(foodType) ||
            "NON-VEG".equals(foodType)) {

            final String selectedType = foodType;

            menuList.removeIf(
                item -> !selectedType.equals(
                    item.getFoodType()
                )
            );
        }


        // ==========================================
        // STEP 10: FAVOURITES MANAGEMENT
        // ==========================================

        Set<Integer> favouriteFoodIds =
            Collections.emptySet();

        String favouriteToken = null;

        boolean favouritesLoadFailed = false;


        try {

            // Generate or retrieve CSRF token

            favouriteToken =
                FavouriteSecurity.getToken(session);


            // Retrieve current customer's favourites

            favouriteFoodIds =
                favouriteDAO.getFavouriteFoodIds(
                    user.getUserId()
                );


            // Prevent null values

            if (favouriteFoodIds == null) {

                favouriteFoodIds =
                    Collections.emptySet();

                favouritesLoadFailed = true;
            }

            if (favouriteToken == null ||
                favouriteToken.isEmpty()) {

                favouritesLoadFailed = true;
            }

        } catch (SQLException e) {

            log(
                "Unable to retrieve favourite foods",
                e
            );

            favouritesLoadFailed = true;
        }


        // Send favourite information to JSP

        request.setAttribute(
            "favouriteFoodIds",
            favouriteFoodIds
        );

        request.setAttribute(
            "favouriteToken",
            favouriteToken
        );

        request.setAttribute(
            "favouritesLoadFailed",
            favouritesLoadFailed
        );


        // ==========================================
        // STEP 11: SEND MENU DATA TO JSP
        // ==========================================

        request.setAttribute(
            "menuList", menuList
        );

        request.setAttribute(
            "categoryList", categoryList
        );

        request.setAttribute(
            "selectedRestaurant",
            selectedRestaurant
        );

        request.setAttribute(
            "restaurantId", restaurantId
        );

        request.setAttribute(
            "selectedCategory", categoryId
        );

        request.setAttribute(
            "selectedFoodType", foodType
        );

        request.setAttribute(
            "search", search
        );

        request.setAttribute(
            "menuCount", menuList.size()
        );


        // ==========================================
        // STEP 12: TEMPORARY DEBUGGING
        // ==========================================

        System.out.println(
            "===================================="
        );

        System.out.println(
            "ROYAL FEAST FAVOURITES DEBUG"
        );

        System.out.println(
            "Customer ID: " + user.getUserId()
        );

        System.out.println(
            "Favourite token available: " +
            (favouriteToken != null &&
             !favouriteToken.isEmpty())
        );

        System.out.println(
            "Favourite food IDs: " +
            favouriteFoodIds
        );

        System.out.println(
            "Favourites load failed: " +
            favouritesLoadFailed
        );

        System.out.println(
            "Available menu items: " +
            menuList.size()
        );

        System.out.println(
            "===================================="
        );
        
        
     // ==========================================
     // LOAD FOOD RATINGS AND REVIEW COUNTS
     // ==========================================

     try {

         Map<Integer, RatingSummary> foodRatings =
                 reviewManagementDAO
                     .getAllRatingSummaries("FOOD");

         request.setAttribute(
                 "foodRatings",
                 foodRatings
         );

     } catch (SQLException e) {

         log("Unable to load food ratings", e);

         request.setAttribute(
                 "ratingsLoadFailed",
                 Boolean.TRUE
         );
     }


        // ==========================================
        // STEP 13: FORWARD TO MENU JSP
        // ==========================================

        request.getRequestDispatcher(
            "/WEB-INF/views/menu.jsp"
        ).forward(request, response);

    }
}