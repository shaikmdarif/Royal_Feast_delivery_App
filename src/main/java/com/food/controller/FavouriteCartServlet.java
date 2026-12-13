package com.food.controller;

import java.io.IOException;
import java.sql.SQLException;
import java.util.LinkedHashMap;
import java.util.Map;

import com.food.dao.FavouriteDAO;
import com.food.daoimpl.FavouriteDAOImpl;
import com.food.model.FavouriteFood;
import com.food.model.User;
import com.food.util.FavouriteSecurity;

import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.*;

@WebServlet("/favourite-cart")
public class FavouriteCartServlet extends HttpServlet {

    private static final long serialVersionUID = 1L;

    private final FavouriteDAO favouriteDAO =
        new FavouriteDAOImpl();


    @Override
    @SuppressWarnings("unchecked")
    protected void doPost(
            HttpServletRequest request,
            HttpServletResponse response)
            throws ServletException, IOException {

        request.setCharacterEncoding("UTF-8");

        HttpSession session =
            request.getSession(false);

        if (session == null ||
            session.getAttribute("currentUser") == null) {

            response.sendRedirect(
                request.getContextPath() + "/login"
            );

            return;
        }

        User user =
            FavouriteSecurity.getCustomer(session);

        if (user == null) {

            response.sendError(403);

            return;
        }


        // STEP 1: CSRF VALIDATION

        if (!FavouriteSecurity.isValidToken(

                session,

                request.getParameter("csrfToken"))) {

            response.sendError(
                403,
                "Invalid security token."
            );

            return;
        }


        // STEP 2: VALIDATE MENU ID

        int menuId;

        try {

            menuId = Integer.parseInt(
                request.getParameter("menuId")
            );

            if (menuId <= 0) {

                throw new NumberFormatException();
            }

        } catch (NumberFormatException e) {

            response.sendError(
                400,
                "Invalid food ID."
            );

            return;
        }


        try {

            synchronized (session) {

                // STEP 3: VERIFY OWNERSHIP

                FavouriteFood food =

                    favouriteDAO.getFavouriteFood(
                        user.getUserId(),
                        menuId
                    );

                if (food == null) {

                    response.sendError(
                        404,
                        "Favourite food not found."
                    );

                    return;
                }


                // STEP 4: CHECK CURRENT AVAILABILITY

                if (!food.isOrderable()) {

                    showError(

                        session, request, response,

                        "This food or restaurant is " +
                        "currently unavailable."
                    );

                    return;
                }


                // STEP 5: GET EXISTING CART

                Map<Integer, Integer> existingCart =

                    (Map<Integer, Integer>)
                        session.getAttribute("cart");

                Map<Integer, Integer> updatedCart =

                    existingCart == null

                        ? new LinkedHashMap<>()

                        : new LinkedHashMap<>(existingCart);


                // STEP 6: CHECK RESTAURANT CONFLICT

                for (Map.Entry<Integer, Integer> entry :
                        updatedCart.entrySet()) {

                    int restaurantId =

                        favouriteDAO
                            .getOrderableRestaurantId(
                                entry.getKey()
                            );

                    if (restaurantId == -1 ||
                        entry.getValue() == null ||
                        entry.getValue() < 1 ||
                        entry.getValue() > 99) {

                        showError(

                            session, request, response,

                            "Your cart contains unavailable " +
                            "or invalid food items. " +
                            "Please review your cart."
                        );

                        return;
                    }

                    if (restaurantId !=
                        food.getRestaurantId()) {

                        showError(

                            session, request, response,

                            "Your cart contains food from " +
                            "another restaurant. Please " +
                            "review your existing cart first."
                        );

                        return;
                    }
                }


                // STEP 7: VALIDATE QUANTITY

                int currentQuantity =

                    updatedCart.getOrDefault(
                        menuId, 0
                    );

                if (currentQuantity >= 99) {

                    showError(

                        session, request, response,

                        "Maximum quantity of 99 reached."
                    );

                    return;
                }


                // STEP 8: UPDATE CART

                updatedCart.put(
                    menuId,
                    currentQuantity + 1
                );

                session.setAttribute(
                    "cart", updatedCart
                );


                // STEP 9: INVALIDATE OLD CHECKOUT DATA

                session.removeAttribute("checkoutToken");
                session.removeAttribute("checkoutCart");
                session.removeAttribute("checkoutTotal");
                session.removeAttribute("checkoutAddress");


                // STEP 10: REDIRECT TO CART

                response.sendRedirect(
                    request.getContextPath() + "/cart"
                );
            }

        } catch (SQLException e) {

            log("Unable to add favourite to cart", e);

            response.sendError(
                500,
                "Unable to add food to your cart."
            );
        }
    }


    private void showError(
            HttpSession session,
            HttpServletRequest request,
            HttpServletResponse response,
            String message) throws IOException {

        session.removeAttribute("favouriteSuccess");

        session.setAttribute(
            "favouriteError", message
        );

        response.sendRedirect(

            request.getContextPath() +

            "/favourites?tab=foods"
        );
    }
}