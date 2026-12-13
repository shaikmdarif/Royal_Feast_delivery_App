
package com.food.controller;

import java.io.IOException;

import com.food.dao.UserDAO;
import com.food.daoimpl.UserDAOImpl;
import com.food.model.User;

import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;

@WebServlet("/profile")
public class ProfileServlet extends HttpServlet {

    private static final long serialVersionUID = 1L;

    private UserDAO userDAO;

    @Override
    public void init() throws ServletException {

        userDAO = new UserDAOImpl();
    }

    @Override
    protected void doGet(
            HttpServletRequest request,
            HttpServletResponse response)
            throws ServletException, IOException {

        // Prevent caching of personal information

        response.setHeader(
                "Cache-Control",
                "no-store, no-cache, must-revalidate"
        );

        response.setHeader("Pragma", "no-cache");
        response.setDateHeader("Expires", 0);


        // 1. CHECK EXISTING SESSION

        HttpSession session = request.getSession(false);

        if (session == null) {

            response.sendRedirect(
                    request.getContextPath() + "/login"
            );

            return;
        }


        // 2. GET LOGGED-IN CUSTOMER

        User currentUser =
                (User) session.getAttribute("currentUser");

        if (currentUser == null) {

            response.sendRedirect(
                    request.getContextPath() + "/login"
            );

            return;
        }


        // 3. CUSTOMER ROLE VALIDATION

        if (!"CUSTOMER".equals(currentUser.getRole())) {

            response.sendError(
                    HttpServletResponse.SC_FORBIDDEN,
                    "Access denied."
            );

            return;
        }


        // 4. FETCH LATEST USER INFORMATION

        User profileUser =
                userDAO.getUserById(
                        currentUser.getUserId()
                );


        // 5. VALIDATE DATABASE USER

        if (profileUser == null) {

            response.sendError(
                    HttpServletResponse.SC_SERVICE_UNAVAILABLE,
                    "Unable to load your profile."
            );

            return;
        }

        if (!"CUSTOMER".equals(profileUser.getRole())) {

            session.invalidate();

            response.sendError(
                    HttpServletResponse.SC_FORBIDDEN,
                    "Access denied."
            );

            return;
        }


        // 6. REFRESH SESSION INFORMATION

        profileUser.setPassword(null);

        session.setAttribute(
                "currentUser",
                profileUser
        );


        // 7. SEND USER INFORMATION TO JSP

        request.setAttribute(
                "profileUser",
                profileUser
        );
        
     // Display one-time profile update message

        String profileSuccess =
            (String) session.getAttribute("profileSuccess");

        if (profileSuccess != null) {

            request.setAttribute(
                "profileSuccess", profileSuccess
            );

            session.removeAttribute("profileSuccess");
        }


        // 8. DISPLAY PROFILE DASHBOARD

        request.getRequestDispatcher(
                "/WEB-INF/views/profile.jsp"
        ).forward(request, response);
    }
}
