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

@WebServlet("/favourites")
public class FavouritesServlet extends HttpServlet {

    private static final long serialVersionUID = 1L;

    private final FavouriteDAO favouriteDAO =
        new FavouriteDAOImpl();

    @Override
    protected void doGet(
            HttpServletRequest request,
            HttpServletResponse response)
            throws ServletException, IOException {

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

        String tab = request.getParameter("tab");

        if (!"restaurants".equals(tab)) {

            tab = "foods";
        }

        try {

            request.setAttribute(

                "favouriteFoods",

                favouriteDAO.getFavouriteFoods(
                    user.getUserId()
                )
            );

            request.setAttribute(

                "favouriteRestaurants",

                favouriteDAO.getFavouriteRestaurants(
                    user.getUserId()
                )
            );

            request.setAttribute("activeTab", tab);

            request.setAttribute(

                "favouriteToken",

                FavouriteSecurity.getToken(session)
            );

            synchronized (session) {

                request.setAttribute(
                    "favouriteSuccess",
                    session.getAttribute("favouriteSuccess")
                );

                request.setAttribute(
                    "favouriteError",
                    session.getAttribute("favouriteError")
                );

                session.removeAttribute(
                    "favouriteSuccess"
                );

                session.removeAttribute(
                    "favouriteError"
                );
            }

            response.setHeader(
                "Cache-Control", "no-store"
            );

            request.getRequestDispatcher(

                "/WEB-INF/views/favourites.jsp"

            ).forward(request, response);

        } catch (SQLException e) {

            log("Unable to retrieve favourites", e);

            response.sendError(
                500,
                "Unable to load your favourites."
            );
        }
    }
}