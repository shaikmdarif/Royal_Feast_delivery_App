package com.food.controller;

import java.io.IOException;
import java.sql.SQLException;

import com.food.dao.FavouriteDAO;
import com.food.daoimpl.FavouriteDAOImpl;
import com.food.model.User;
import com.food.util.FavouriteSecurity;

import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.*;

@WebServlet("/favourite-action")
public class FavouriteActionServlet extends HttpServlet {

    private static final long serialVersionUID = 1L;

    private final FavouriteDAO favouriteDAO =
        new FavouriteDAOImpl();


    @Override
    protected void doGet(
            HttpServletRequest request,
            HttpServletResponse response)
            throws ServletException, IOException {

        response.sendError(
            405,
            "Please use a POST request."
        );
    }


    @Override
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


        // STEP 2: READ ACTION

        String action =
            request.getParameter("action");

        if (action == null) {

            response.sendError(
                400,
                "Invalid favourite action."
            );

            return;
        }


        // STEP 3: VALIDATE TARGET ID

        int targetId;

        try {

            targetId = Integer.parseInt(
                request.getParameter("targetId")
            );

            if (targetId <= 0) {

                throw new NumberFormatException();
            }

        } catch (NumberFormatException e) {

            response.sendError(
                400,
                "Invalid item or restaurant ID."
            );

            return;
        }


        // STEP 4: USE SESSION USER ID

        int userId = user.getUserId();

        boolean changed;

        String successMessage;
        String errorMessage;

        String tab = "foods";

        try {

            switch (action) {

                case "add-food":

                    changed =
                        favouriteDAO.addFavouriteFood(
                            userId, targetId
                        );

                    successMessage =
                        "Food added to your favourites!";

                    errorMessage =
                        "Food is already saved or unavailable.";

                    break;


                case "remove-food":

                    changed =
                        favouriteDAO.removeFavouriteFood(
                            userId, targetId
                        );

                    successMessage =
                        "Food removed from your favourites.";

                    errorMessage =
                        "Favourite food was not found.";

                    break;


                case "add-restaurant":

                    changed =
                        favouriteDAO.addFavouriteRestaurant(
                            userId, targetId
                        );

                    successMessage =
                        "Restaurant added to your favourites!";

                    errorMessage =
                        "Restaurant is already saved or unavailable.";

                    tab = "restaurants";

                    break;


                case "remove-restaurant":

                    changed =
                        favouriteDAO.removeFavouriteRestaurant(
                            userId, targetId
                        );

                    successMessage =
                        "Restaurant removed from your favourites.";

                    errorMessage =
                        "Favourite restaurant was not found.";

                    tab = "restaurants";

                    break;


                default:

                    response.sendError(
                        400,
                        "Unsupported favourite action."
                    );

                    return;
            }


            // STEP 5: ONE-TIME NOTIFICATION

            synchronized (session) {

                session.removeAttribute("favouriteSuccess");
                session.removeAttribute("favouriteError");

                session.setAttribute(

                    changed
                        ? "favouriteSuccess"
                        : "favouriteError",

                    changed
                        ? successMessage
                        : errorMessage
                );
            }


            // STEP 6: REDIRECT

            response.sendRedirect(

                request.getContextPath() +

                "/favourites?tab=" + tab
            );

        } catch (SQLException e) {

            log("Favourite action failed", e);

            response.sendError(
                500,
                "Unable to update your favourites."
            );
        }
    }
}