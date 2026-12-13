package com.food.controller;

import java.io.IOException;
import java.sql.SQLException;
import java.util.List;

import com.food.dao.PaymentDAO;
import com.food.daoimpl.PaymentDAOImpl;
import com.food.model.Payment;
import com.food.model.User;

import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.*;

@WebServlet("/payment-history")
public class PaymentHistoryServlet extends HttpServlet {

    private static final long serialVersionUID = 1L;

    private final PaymentDAO paymentDAO =
        new PaymentDAOImpl();

    @Override
    protected void doGet(
            HttpServletRequest request,
            HttpServletResponse response)
            throws ServletException, IOException {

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

        User user = (User)
            session.getAttribute("currentUser");

        if (!"CUSTOMER".equals(user.getRole())) {

            response.sendError(403);

            return;
        }

        try {

            List<Payment> payments =
                paymentDAO.getPaymentsByUserId(
                    user.getUserId()
                );

            request.setAttribute(
                "payments", payments
            );

            response.setHeader(
                "Cache-Control", "no-store"
            );

            request.getRequestDispatcher(
                "/WEB-INF/views/payment-history.jsp"
            ).forward(request, response);

        } catch (SQLException e) {

            log("Unable to load payment history", e);

            response.sendError(
                500, "Unable to load payment history."
            );
        }
    }
}