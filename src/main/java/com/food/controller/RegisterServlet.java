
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

@WebServlet("/register")
public class RegisterServlet extends HttpServlet {

    private static final long serialVersionUID = 1L;

    private UserDAO userDAO;

    @Override
    public void init() throws ServletException {
        userDAO = new UserDAOImpl();
    }

    // Display registration page
    @Override
    protected void doGet(HttpServletRequest request,
                         HttpServletResponse response)throws ServletException, IOException {

        request.getRequestDispatcher("/WEB-INF/views/register.jsp")
               .forward(request, response);
    }

    // Process registration form
    @Override
    protected void doPost(HttpServletRequest request,
                          HttpServletResponse response)
            throws ServletException, IOException {

        request.setCharacterEncoding("UTF-8");

        String username = request.getParameter("username");
        String email = request.getParameter("email");
        String password = request.getParameter("password");
        String confirmPassword = request.getParameter("confirmPassword");
        String address = request.getParameter("address");

        // Validate empty fields
        if (username == null || email == null ||
            password == null || confirmPassword == null ||
            address == null ||
            username.trim().isEmpty() ||
            email.trim().isEmpty() ||
            password.isEmpty() ||
            confirmPassword.isEmpty() ||
            address.trim().isEmpty()) {

            showError(request, response,
                    "Please fill in all the fields.",
                    username, email, address);
            return;
        }

        username = username.trim();
        email = email.trim();
        address = address.trim();

        // Validate email format
        if (!email.matches("^[A-Za-z0-9+_.-]+@[A-Za-z0-9.-]+\\.[A-Za-z]{2,}$")) {

            showError(request, response,
                    "Please enter a valid email address.",
                    username, email, address);
            return;
        }

        // Validate password length
        if (password.isBlank()
                || password.length() < 15
                || password.length() > 128) {

            showError(
                request,
                response,
                "Password must contain 15 to 128 characters.",
                username,
                email,
                address
            );

            return;
        }
        
        if (username.length() > 100
                || email.length() > 150
                || address.length() > 500) {

            showError(
                request,
                response,
                "Please check the maximum field lengths.",
                username,
                email,
                address
            );

            return;
        }

        // Confirm password
        if (!password.equals(confirmPassword)) {

            showError(request, response,
                    "Password and confirm password do not match.",
                    username, email, address);
            return;
        }

        // Create User object
        User user = new User();

        user.setUsername(username);
        user.setEmail(email);
        user.setPassword(password);
        user.setAddress(address);

        // Customer role is assigned by the server
        user.setRole("CUSTOMER");

        // Save user using existing DAO implementation
        boolean registered = userDAO.registerUser(user);

        if (registered) {

            // Redirect prevents duplicate form submission on refresh
            response.sendRedirect(
                request.getContextPath() + "/register?success=1"
            );

        } else {

            showError(request, response,
                    "Registration failed. Please check your details or try another email.",
                    username, email, address);
        }
    }

    private void showError(HttpServletRequest request,
                           HttpServletResponse response,
                           String message,
                           String username,
                           String email,
                           String address)
            throws ServletException, IOException {

        request.setAttribute("errorMessage", message);
        request.setAttribute("username", username);
        request.setAttribute("email", email);
        request.setAttribute("address", address);

        request.getRequestDispatcher("/WEB-INF/views/register.jsp")
               .forward(request, response);
    }
}
