package com.food.controller;

import java.io.IOException;
import java.nio.charset.StandardCharsets;
import java.security.MessageDigest;
import java.util.UUID;

import com.food.dao.UserDAO;
import com.food.daoimpl.UserDAOImpl;
import com.food.model.User;

import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;

@WebServlet("/edit-profile")
public class EditProfileServlet extends HttpServlet {

    private static final long serialVersionUID = 1L;

    private UserDAO userDAO;

    private static final String CSRF_KEY =
            "profileCsrfToken";

    @Override
    public void init() throws ServletException {

        userDAO = new UserDAOImpl();
    }


    // ==========================================
    // DISPLAY EDIT PROFILE PAGE
    // ==========================================

    @Override
    protected void doGet(
            HttpServletRequest request,
            HttpServletResponse response)
            throws ServletException, IOException {

        response.setHeader("Cache-Control", "no-store");

        HttpSession session = request.getSession(false);

        User currentUser = getCurrentUser(session);

        if (currentUser == null) {

            response.sendRedirect(
                request.getContextPath() + "/login"
            );

            return;
        }

        // Fetch latest customer information

        User user = userDAO.getUserById(
            currentUser.getUserId()
        );

        if (user == null ||
            !"CUSTOMER".equals(user.getRole())) {

            response.sendError(
                HttpServletResponse.SC_FORBIDDEN
            );

            return;
        }

        // Generate CSRF token

        String csrfToken =
            (String) session.getAttribute(CSRF_KEY);

        if (csrfToken == null) {

            csrfToken = UUID.randomUUID().toString();

            session.setAttribute(CSRF_KEY, csrfToken);
        }

        request.setAttribute("profileUser", user);

        request.setAttribute("csrfToken", csrfToken);

        request.getRequestDispatcher(
            "/WEB-INF/views/edit-profile.jsp"
        ).forward(request, response);
    }


    // ==========================================
    // PROCESS PROFILE UPDATE
    // ==========================================

    @Override
    protected void doPost(
            HttpServletRequest request,
            HttpServletResponse response)
            throws ServletException, IOException {

        request.setCharacterEncoding("UTF-8");

        response.setHeader("Cache-Control", "no-store");

        HttpSession session = request.getSession(false);

        User currentUser = getCurrentUser(session);

        if (currentUser == null) {

            response.sendRedirect(
                request.getContextPath() + "/login"
            );

            return;
        }


        // ======================================
        // CSRF TOKEN VALIDATION
        // ======================================

        String sessionToken =
            (String) session.getAttribute(CSRF_KEY);

        String submittedToken =
            request.getParameter("csrfToken");

        if (sessionToken == null ||
            submittedToken == null ||
            !MessageDigest.isEqual(
                sessionToken.getBytes(
                    StandardCharsets.UTF_8
                ),
                submittedToken.getBytes(
                    StandardCharsets.UTF_8
                )
            )) {

            response.sendError(
                HttpServletResponse.SC_FORBIDDEN,
                "Invalid or missing CSRF token."
            );

            return;
        }


        // ======================================
        // CUSTOMER OWNERSHIP VALIDATION
        // ======================================

        // Never accept UserID from the browser.

        int userId = currentUser.getUserId();

        User existingUser =
            userDAO.getUserById(userId);

        if (existingUser == null ||
            !"CUSTOMER".equals(existingUser.getRole())) {

            response.sendError(
                HttpServletResponse.SC_FORBIDDEN
            );

            return;
        }


        // ======================================
        // READ FORM VALUES
        // ======================================

        String username = clean(
            request.getParameter("username")
        );

        String email = clean(
            request.getParameter("email")
        );

        String address = clean(
            request.getParameter("address")
        );


        // Preserve submitted values on error

        User formUser = new User();

        formUser.setUserId(userId);
        formUser.setUsername(username);
        formUser.setEmail(email);
        formUser.setAddress(address);
        formUser.setRole(existingUser.getRole());

        formUser.setCreatedDate(
            existingUser.getCreatedDate()
        );

        formUser.setLastLoginDate(
            existingUser.getLastLoginDate()
        );


        // ======================================
        // SERVER-SIDE VALIDATION
        // ======================================

        String error = null;

        if (username.length() < 2 ||
            username.length() > 100) {

            error = "Full name must contain "
                  + "between 2 and 100 characters.";

        } else if (email.isEmpty() ||
                   email.length() > 150 ||
                   !email.matches(
                       "^[^\\s@]+@[^\\s@]+\\.[^\\s@]+$"
                   )) {

            error = "Please enter a valid email address.";

        } else if (address.length() > 500) {

            error = "Delivery address cannot exceed "
                  + "500 characters.";
        }

        if (error != null) {

            showError(
                request, response,
                formUser, sessionToken, error
            );

            return;
        }


        // ======================================
        // DUPLICATE EMAIL VALIDATION
        // ======================================

        try {

            if (userDAO.isEmailExists(email, userId)) {

                showError(
                    request,
                    response,
                    formUser,
                    sessionToken,
                    "This email address is already "
                    + "registered with another account."
                );

                return;
            }

        } catch (IllegalStateException e) {

            log("Email validation failed", e);

            showError(
                request, response,
                formUser, sessionToken,
                "Unable to verify your email. "
                + "Please try again."
            );

            return;
        }


        // ======================================
        // CHECK WHETHER VALUES HAVE CHANGED
        // ======================================

        boolean unchanged =
            username.equals(clean(existingUser.getUsername()))
            && email.equals(clean(existingUser.getEmail()))
            && address.equals(clean(existingUser.getAddress()));

        if (unchanged) {

            session.setAttribute(
                "profileSuccess",
                "Your profile is already up to date."
            );

            response.sendRedirect(
                request.getContextPath() + "/profile"
            );

            return;
        }


        // ======================================
        // UPDATE PROFILE IN DATABASE
        // ======================================

        boolean updated = userDAO.updateUser(formUser);

        if (!updated) {

            showError(
                request,
                response,
                formUser,
                sessionToken,
                "Unable to update your profile. "
                + "Please verify your email and try again."
            );

            return;
        }


        // ======================================
        // REFRESH CURRENT USER SESSION
        // ======================================

        User updatedUser =
            userDAO.getUserById(userId);

        if (updatedUser == null ||
            !"CUSTOMER".equals(updatedUser.getRole())) {

            session.invalidate();

            response.sendRedirect(
                request.getContextPath() + "/login"
            );

            return;
        }

        session.setAttribute(
            "currentUser", updatedUser
        );


        // Rotate CSRF token after successful update

        session.removeAttribute(CSRF_KEY);


        // Store one-time success message

        session.setAttribute(
            "profileSuccess",
            "Your royal profile has been "
            + "updated successfully!"
        );


        // Post-Redirect-Get pattern

        response.sendRedirect(
            request.getContextPath() + "/profile"
        );
    }


    // ==========================================
    // HELPER METHODS
    // ==========================================

    private User getCurrentUser(HttpSession session) {

        if (session == null) {

            return null;
        }

        Object value =
            session.getAttribute("currentUser");

        if (!(value instanceof User)) {

            return null;
        }

        User user = (User) value;

        if (!"CUSTOMER".equals(user.getRole())) {

            return null;
        }

        return user;
    }


    private String clean(String value) {

        return value == null ? "" : value.trim();
    }


    private void showError(
            HttpServletRequest request,
            HttpServletResponse response,
            User user,
            String csrfToken,
            String error)
            throws ServletException, IOException {

        request.setAttribute("profileUser", user);

        request.setAttribute("csrfToken", csrfToken);

        request.setAttribute("errorMessage", error);

        request.getRequestDispatcher(
            "/WEB-INF/views/edit-profile.jsp"
        ).forward(request, response);
    }
}