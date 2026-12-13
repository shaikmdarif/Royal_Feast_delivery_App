
package com.food.controller;

import java.io.IOException;

import com.food.model.User;

import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;

@WebServlet("/customer/dashboard")
public class CustomerDashboardServlet extends HttpServlet {

    private static final long serialVersionUID = 1L;

    @Override
    protected void doGet(HttpServletRequest request,
                         HttpServletResponse response)
            throws ServletException, IOException {

        HttpSession session = request.getSession(false);

        // Protect dashboard from unauthorized access
        if (session == null ||
            session.getAttribute("currentUser") == null) {

            response.sendRedirect(
                request.getContextPath() + "/login"
            );

            return;
        }

        User user = (User) session.getAttribute("currentUser");

        // Customer-only dashboard
        if (!"CUSTOMER".equals(user.getRole())) {

            response.sendError(HttpServletResponse.SC_FORBIDDEN);
            return;
        }
        
        response.setHeader("Cache-Control", "no-store");
        request.setAttribute("customer", user);
        request.setAttribute("categories", new com.food.daoimpl.MenuDAOImpl().getAllCategories());
        request.getRequestDispatcher(
            "/WEB-INF/views/dashboard.jsp"
        ).forward(request, response);
    }
}
