
package com.food.controller;

import java.io.IOException;
import java.sql.SQLException;
import java.util.ArrayList;
import java.util.List;

import com.food.dao.OrderDAO;
import com.food.daoimpl.OrderDAOImpl;
import com.food.model.OrderHistory;
import com.food.model.User;

import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.*;

@WebServlet("/my-orders")
public class MyOrdersServlet extends HttpServlet {

    private final OrderDAO orderDAO =
        new OrderDAOImpl();

    @Override
    protected void doGet(
            HttpServletRequest request,
            HttpServletResponse response)
            throws ServletException, IOException {

        HttpSession session =
            request.getSession(false);

        // Check login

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

        // Check customer role

        if (!"CUSTOMER".equals(user.getRole())) {

            response.sendError(403);

            return;
        }

        // Get selected filter

        String filter = request.getParameter("filter");

        if (filter == null) {

            filter = "ALL";
        }

        if (!"ALL".equals(filter) &&
            !"ACTIVE".equals(filter) &&
            !"DELIVERED".equals(filter) &&
            !"CANCELLED".equals(filter)) {

            filter = "ALL";
        }

        try {

            List<OrderHistory> allOrders =
                orderDAO.getOrdersByUserId(
                    user.getUserId()
                );

            List<OrderHistory> filteredOrders =
                new ArrayList<>();

            int activeCount = 0;
            int deliveredCount = 0;
            int cancelledCount = 0;

            for (OrderHistory history : allOrders) {

                String status =
                    history.getOrder().getStatus();

                boolean active =

                    "PENDING".equals(status) ||

                    "CONFIRMED".equals(status) ||

                    "PREPARING".equals(status) ||

                    "OUT_FOR_DELIVERY".equals(status);

                if (active) {

                    activeCount++;

                } else if ("DELIVERED".equals(status)) {

                    deliveredCount++;

                } else if ("CANCELLED".equals(status)) {

                    cancelledCount++;
                }

                boolean matches =

                    "ALL".equals(filter) ||

                    ("ACTIVE".equals(filter) && active) ||

                    filter.equals(status);

                if (matches) {

                    filteredOrders.add(history);
                }
            }

            // Send data to JSP

            request.setAttribute(
                "orders", filteredOrders
            );

            request.setAttribute(
                "totalOrders", allOrders.size()
            );

            request.setAttribute(
                "activeCount", activeCount
            );

            request.setAttribute(
                "deliveredCount", deliveredCount
            );

            request.setAttribute(
                "cancelledCount", cancelledCount
            );

            request.setAttribute(
                "pastCount",
                deliveredCount + cancelledCount
            );

            request.setAttribute(
                "selectedFilter", filter
            );

            response.setHeader(
                "Cache-Control", "no-store"
            );

            request.getRequestDispatcher(
                "/WEB-INF/views/my-orders.jsp"
            ).forward(request, response);

        } catch (SQLException e) {

            log("Unable to retrieve customer orders", e);

            response.sendError(
                500,
                "Unable to retrieve your orders."
            );
        }
    }
}
