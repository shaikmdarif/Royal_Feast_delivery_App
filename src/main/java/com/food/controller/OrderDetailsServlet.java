package com.food.controller;

import java.io.IOException;
import java.sql.SQLException;

import com.food.dao.OrderDAO;
import com.food.dao.PaymentDAO;

import com.food.daoimpl.OrderDAOImpl;
import com.food.daoimpl.PaymentDAOImpl;

import com.food.model.Order;
import com.food.model.OrderHistory;
import com.food.model.Payment;
import com.food.model.User;

import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.*;

@WebServlet("/order-details")
public class OrderDetailsServlet extends HttpServlet {

    private static final long serialVersionUID = 1L;


    private final OrderDAO orderDAO =
        new OrderDAOImpl();


    private final PaymentDAO paymentDAO =
        new PaymentDAOImpl();


    @Override
    protected void doGet(

            HttpServletRequest request,

            HttpServletResponse response)

            throws ServletException, IOException {


        // ======================================
        // STEP 1: CHECK CUSTOMER LOGIN
        // ======================================

        HttpSession session =
            request.getSession(false);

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


        // ======================================
        // STEP 2: VALIDATE CUSTOMER ROLE
        // ======================================

        if (!"CUSTOMER".equals(user.getRole())) {

            response.sendError(403);

            return;
        }


        // ======================================
        // STEP 3: READ ORDER ID
        // ======================================

        String id =
            request.getParameter("orderId");

        int orderId;


        try {

            orderId = Integer.parseInt(id);

            if (orderId <= 0) {

                throw new NumberFormatException();
            }

        } catch (NumberFormatException e) {

            response.sendError(

                400,

                "Invalid order ID."

            );

            return;
        }


        try {


            // ======================================
            // STEP 4: FETCH ORDER WITH OWNERSHIP
            // VALIDATION
            // ======================================

            OrderHistory history =

                orderDAO.getOrderById(

                    orderId,

                    user.getUserId()

                );


            if (history == null ||
                history.getOrder() == null) {

                response.sendError(

                    404,

                    "Order not found."

                );

                return;
            }


            // ======================================
            // STEP 5: GET ORDER OBJECT
            // ======================================

            Order order = history.getOrder();


            // Additional ownership validation

            if (order.getUserId() != user.getUserId()) {

                response.sendError(

                    404,

                    "Order not found."

                );

                return;
            }


            // ======================================
            // STEP 6: RETRIEVE PAYMENT DETAILS
            // ======================================

            Payment payment = null;


            // Retrieve mock payment details
            // only for online payment orders

            if ("ONLINE".equals(
                    order.getPaymentMethod())) {

                payment =

                    paymentDAO.getSuccessfulPayment(

                        order.getOrderId(),

                        user.getUserId()

                    );
            }


            // ======================================
            // STEP 7: SEND ORDER INFORMATION TO JSP
            // ======================================

            request.setAttribute(

                "order",

                order

            );


            request.setAttribute(

                "orderHistory",

                history

            );


            // Identify order history view

            request.setAttribute(

                "historyView",

                true

            );


            // Send successful payment details

            request.setAttribute(

                "orderPayment",

                payment

            );


            // ======================================
            // STEP 8: PREVENT BROWSER CACHING
            // ======================================

            response.setHeader(

                "Cache-Control",

                "no-store"

            );


            // ======================================
            // STEP 9: DISPLAY ORDER DETAILS PAGE
            // ======================================

            request.getRequestDispatcher(

                "/WEB-INF/views/order-success.jsp"

            ).forward(request, response);


        } catch (SQLException e) {

            log(

                "Unable to retrieve order or payment details",

                e

            );

            response.sendError(

                500,

                "Unable to retrieve order details."

            );
        }
    }
}