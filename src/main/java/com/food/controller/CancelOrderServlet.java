package com.food.controller;

import java.io.IOException;
import java.sql.SQLException;
import java.util.UUID;
import java.nio.charset.StandardCharsets;
import java.security.MessageDigest;

import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;

import com.food.dao.OrderCancellationDAO;
import com.food.daoimpl.OrderCancellationDAOImpl;
import com.food.model.Order;
import com.food.model.User;

@WebServlet("/cancel-order")
public class CancelOrderServlet extends HttpServlet {

    private static final long serialVersionUID = 1L;

    private OrderCancellationDAO cancellationDAO;

    @Override
    public void init() {

        cancellationDAO =
            new OrderCancellationDAOImpl();
    }


    // Check eligible order status
    private boolean isCancellable(String status) {

        return "PENDING".equals(status)
            || "CONFIRMED".equals(status);
    }


    // Validate order ID
    private int parseOrderId(String value) {

        try {

            int orderId = Integer.parseInt(value);

            return orderId > 0 ? orderId : -1;

        } catch (NumberFormatException e) {

            return -1;
        }
    }


    // Display cancellation confirmation page
    @Override
    protected void doGet(
            HttpServletRequest request,
            HttpServletResponse response)
            throws ServletException, IOException {

        response.setHeader(
            "Cache-Control", "no-store");

        HttpSession session = request.getSession(false);

        User user = null;

        if (session != null) {
            user = (User) session.getAttribute("currentUser");
        }

        if (user == null) {
            response.sendRedirect(
                request.getContextPath() + "/login"
            );
            return;
        }

        int orderId = parseOrderId(
            request.getParameter("orderId"));

        if (orderId == -1) {

            response.sendError(
                400, "Invalid order ID.");

            return;
        }

        try {

            Order order =
                cancellationDAO.getOrderForCancellation(
                    orderId, user.getUserId());

            if (order == null) {

                response.sendError(
                    404, "Order not found.");

                return;
            }

            if (!isCancellable(order.getStatus())) {

                response.sendError(
                    409,
                    "This order cannot be cancelled.");

                return;
            }

            // Generate session-based CSRF token
            String csrfToken;

            synchronized (session) {

                csrfToken = (String)
                    session.getAttribute("cancelCsrfToken");

                if (csrfToken == null) {

                    csrfToken =
                        UUID.randomUUID().toString();

                    session.setAttribute(
                        "cancelCsrfToken", csrfToken);
                }
            }

            request.setAttribute("order", order);

            request.setAttribute(
                "csrfToken", csrfToken);

            request.getRequestDispatcher(
                "/WEB-INF/views/cancel-order.jsp")
                .forward(request, response);

        } catch (SQLException e) {

            log("Unable to retrieve order.", e);

            response.sendError(
                500, "Unable to retrieve order.");
        }
    }


    // Process cancellation securely
    @Override
    protected void doPost(
            HttpServletRequest request,
            HttpServletResponse response)
            throws ServletException, IOException {

        request.setCharacterEncoding("UTF-8");

        response.setHeader(
            "Cache-Control", "no-store");

        HttpSession session = request.getSession(false);

        User user = null;

        if (session != null) {
            user = (User) session.getAttribute("currentUser");
        }

        if (user == null) {
            response.sendRedirect(
                request.getContextPath() + "/login"
            );
            return;
        }

        // Validate CSRF token
        String sessionToken = (String)
            session.getAttribute("cancelCsrfToken");

        String requestToken =
            request.getParameter("csrfToken");

        if (sessionToken == null
                || requestToken == null
                || !MessageDigest.isEqual(
                    sessionToken.getBytes(
                        StandardCharsets.UTF_8),
                    requestToken.getBytes(
                        StandardCharsets.UTF_8))) {

            response.sendError(
                403, "Invalid security token.");

            return;
        }

        int orderId = parseOrderId(
            request.getParameter("orderId"));

        if (orderId == -1) {

            response.sendError(
                400, "Invalid order ID.");

            return;
        }

        try {

            // Verify ownership
            Order order =
                cancellationDAO.getOrderForCancellation(
                    orderId, user.getUserId());

            if (order == null) {

                response.sendError(
                    404, "Order not found.");

                return;
            }

            // Validate current order status
            if (!isCancellable(order.getStatus())) {

                response.sendError(
                    409,
                    "This order cannot be cancelled.");

                return;
            }

            // Perform atomic cancellation
            boolean cancelled =
                cancellationDAO.cancelOrder(
                    orderId, user.getUserId());

            if (cancelled) {

                session.setAttribute(
                    "orderCancelSuccess",
                    "Order #" +
                    String.format("RF-%04d", orderId) +
                    " has been cancelled successfully.");

            } else {

                session.setAttribute(
                    "orderCancelError",
                    "Unable to cancel. " +
                    "The order status may have changed.");
            }

            // Redirect to avoid repeated POST submission
            response.sendRedirect(
                request.getContextPath() + "/my-orders");

        } catch (SQLException e) {

            log("Order cancellation failed.", e);

            response.sendError(
                500, "Unable to cancel order.");
        }
    }
}