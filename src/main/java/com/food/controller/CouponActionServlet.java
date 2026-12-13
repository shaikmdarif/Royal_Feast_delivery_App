package com.food.controller;

import java.io.IOException;
import java.math.BigDecimal;
import java.sql.SQLException;

import com.food.dao.CouponDAO;
import com.food.daoimpl.CouponDAOImpl;
import com.food.model.CouponResult;
import com.food.model.User;
import com.food.util.CouponSecurity;

import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.*;

@WebServlet("/coupon-action")
public class CouponActionServlet extends HttpServlet {

    private static final long serialVersionUID = 1L;

    private final CouponDAO couponDAO =
        new CouponDAOImpl();

    @Override
    protected void doPost(
            HttpServletRequest request,
            HttpServletResponse response)
            throws ServletException, IOException {

        request.setCharacterEncoding("UTF-8");

        response.setHeader(
            "Cache-Control", "no-store"
        );

        HttpSession session =
            request.getSession(false);

        User user =
            CouponSecurity.getCustomer(session);

        if (user == null) {

            response.sendRedirect(
                request.getContextPath() + "/login"
            );

            return;
        }


        // 1. CSRF validation

        if (!CouponSecurity.isValidToken(
                session,
                request.getParameter("csrfToken"))) {

            response.sendError(
                403,
                "Invalid security token."
            );

            return;
        }

        String action = request.getParameter("action");


        // 2. Remove coupon

        if ("remove".equals(action)) {

            session.removeAttribute(
                "appliedCouponCode"
            );

            invalidatePayment(session);

            session.setAttribute(
                "couponSuccess",
                "Coupon removed successfully."
            );

            response.sendRedirect(
                request.getContextPath() + "/checkout"
            );

            return;
        }


        // 3. Validate action

        if (!"apply".equals(action)) {

            response.sendError(400, "Invalid action.");

            return;
        }


        // 4. Read server-generated subtotal

        Object amount =
            session.getAttribute("checkoutTotal");

        BigDecimal subtotal;

        try {

            subtotal = amount == null
                ? BigDecimal.ZERO
                : new BigDecimal(amount.toString());

        } catch (NumberFormatException e) {

            response.sendError(
                400,
                "Invalid checkout amount."
            );

            return;
        }

        if (subtotal.signum() <= 0) {

            session.setAttribute(
                "couponError",
                "Please prepare your checkout first."
            );

            response.sendRedirect(
                request.getContextPath() + "/checkout"
            );

            return;
        }


        // 5. Validate submitted coupon

        try {

            CouponResult result =
                couponDAO.validateCoupon(
                    user.getUserId(),
                    request.getParameter("couponCode"),
                    subtotal
                );

            if (!result.isValid()) {

                session.setAttribute(
                    "couponError",
                    result.getMessage()
                );

            } else {

                session.setAttribute(
                    "appliedCouponCode",
                    result.getCoupon().getCouponCode()
                );

                invalidatePayment(session);

                session.setAttribute(
                    "couponSuccess",
                    result.getMessage()
                );
            }

        } catch (SQLException e) {

            log("Unable to validate coupon", e);

            session.setAttribute(
                "couponError",
                "Unable to apply coupon. Please try again."
            );
        }

        response.sendRedirect(
            request.getContextPath() + "/checkout"
        );
    }


    private void invalidatePayment(HttpSession session) {

        session.removeAttribute("checkoutToken");
        session.removeAttribute("pendingPayment");

        // Checkout must generate a new checkout token.
        // Clear any additional payment authorization
        // attributes used by your MockPaymentServlet.
    }
}