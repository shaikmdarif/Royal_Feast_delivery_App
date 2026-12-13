package com.food.controller;

import java.io.IOException;
import java.sql.SQLException;
import java.util.UUID;

import com.food.dao.UserDAO;
import com.food.daoimpl.UserDAOImpl;
import com.food.model.User;

import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.*;

@WebServlet("/change-password")
public class ChangePasswordServlet extends HttpServlet {

    private static final long serialVersionUID = 1L;

    private final UserDAO userDAO = new UserDAOImpl();

    // Generate CSRF token
    private String generateToken() {
        return UUID.randomUUID().toString();
    }

    // Check customer authentication
    private boolean isCustomer(HttpSession session) {

        if (session == null) {
            return false;
        }

        Object currentUser =
            session.getAttribute("currentUser");

        return currentUser instanceof User &&
            "CUSTOMER".equals(
                ((User) currentUser).getRole()
            );
    }


    // ==========================================
    // DISPLAY CHANGE PASSWORD PAGE
    // ==========================================

    @Override
    protected void doGet(
            HttpServletRequest request,
            HttpServletResponse response)
            throws ServletException, IOException {

        response.setHeader("Cache-Control", "no-store");

        HttpSession session = request.getSession(false);

        if (!isCustomer(session)) {

            response.sendRedirect(
                request.getContextPath() + "/login"
            );

            return;
        }

        String csrfToken = generateToken();

        session.setAttribute(
            "changePasswordToken",
            csrfToken
        );

        request.setAttribute(
            "csrfToken",
            csrfToken
        );

        request.getRequestDispatcher(
            "/WEB-INF/views/change-password.jsp"
        ).forward(request, response);
    }


    // ==========================================
    // PROCESS PASSWORD CHANGE
    // ==========================================

    @Override
    protected void doPost(
            HttpServletRequest request,
            HttpServletResponse response)
            throws ServletException, IOException {

        request.setCharacterEncoding("UTF-8");

        response.setHeader("Cache-Control", "no-store");

        HttpSession session = request.getSession(false);

        // STEP 1: Check login

        if (!isCustomer(session)) {

            response.sendRedirect(
                request.getContextPath() + "/login"
            );

            return;
        }

        User user = (User)
            session.getAttribute("currentUser");


        // STEP 2: Validate CSRF token

        String submittedToken =
            request.getParameter("csrfToken");

        synchronized (session) {

            String savedToken = (String)
                session.getAttribute("changePasswordToken");

            if (savedToken == null ||
                submittedToken == null ||
                !savedToken.equals(submittedToken)) {

                response.sendError(
                    HttpServletResponse.SC_FORBIDDEN,
                    "Invalid or expired security token."
                );

                return;
            }

            // Prevent reuse of submitted token

            session.removeAttribute(
                "changePasswordToken"
            );
        }


        // STEP 3: Receive form values

        String currentPassword =
            request.getParameter("currentPassword");

        String newPassword =
            request.getParameter("newPassword");

        String confirmPassword =
            request.getParameter("confirmPassword");


        // STEP 4: Check empty fields

        if (currentPassword == null ||
            newPassword == null ||
            confirmPassword == null ||
            currentPassword.isEmpty() ||
            newPassword.isBlank() ||
            confirmPassword.isEmpty()) {

            showError(
                request,
                response,
                session,
                "Please complete all password fields."
            );

            return;
        }


        // STEP 5: Validate current password length

        if (currentPassword.length() > 255) {

            showError(
                request,
                response,
                session,
                "Invalid current password."
            );

            return;
        }


        // STEP 6: Validate new password length

        if (newPassword.length() < 15 ||
            newPassword.length() > 128) {

            showError(
                request,
                response,
                session,
                "New password must contain 15 to 128 characters."
            );

            return;
        }


        // STEP 7: Check password confirmation

        if (!newPassword.equals(confirmPassword)) {

            showError(
                request,
                response,
                session,
                "New password and confirm password do not match."
            );

            return;
        }


        // STEP 8: Prevent same password

        if (currentPassword.equals(newPassword)) {

            showError(
                request,
                response,
                session,
                "New password must be different from your current password."
            );

            return;
        }


        // STEP 9: Verify and update password

        try {

            boolean updated = userDAO.changePassword(
                user.getUserId(),
                currentPassword,
                newPassword
            );

            if (!updated) {

                showError(
                    request,
                    response,
                    session,
                    "Your current password is incorrect or your account is unavailable."
                );

                return;
            }


            // STEP 10: Destroy existing session

            session.invalidate();


            // STEP 11: Create fresh anonymous session
            // for one-time success notification

            HttpSession freshSession =
                request.getSession(true);

            freshSession.setAttribute(
                "passwordChanged",
                Boolean.TRUE
            );


            // STEP 12: Redirect to login

            response.sendRedirect(
                request.getContextPath() + "/login"
            );

        } catch (SQLException e) {

            log("Password change failed", e);

            showError(
                request,
                response,
                session,
                "Unable to update your password. Please try again."
            );
        }
    }


    // ==========================================
    // DISPLAY ERROR AND GENERATE NEW CSRF TOKEN
    // ==========================================

    private void showError(
            HttpServletRequest request,
            HttpServletResponse response,
            HttpSession session,
            String errorMessage)
            throws ServletException, IOException {

        String csrfToken = generateToken();

        session.setAttribute(
            "changePasswordToken",
            csrfToken
        );

        request.setAttribute(
            "csrfToken",
            csrfToken
        );

        request.setAttribute(
            "errorMessage",
            errorMessage
        );

        request.getRequestDispatcher(
            "/WEB-INF/views/change-password.jsp"
        ).forward(request, response);
    }
}