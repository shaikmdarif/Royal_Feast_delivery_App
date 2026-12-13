package com.food.controller;

import java.io.IOException;
import java.math.BigDecimal;
import java.sql.SQLException;
import java.util.Arrays;
import java.util.UUID;

import com.food.dao.PaymentDAO;
import com.food.daoimpl.PaymentDAOImpl;

import com.food.model.User;
import com.food.model.PaymentRequest;
import com.food.model.PaymentResult;

import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.*;

@WebServlet("/mock-payment")
public class MockPaymentServlet extends HttpServlet {

    private static final long serialVersionUID = 1L;

    private final PaymentDAO paymentDAO =
        new PaymentDAOImpl();


    // ==========================================
    // GET AUTHENTICATED CUSTOMER
    // ==========================================

    private User getCustomer(HttpSession session) {

        if (session == null ||
            !(session.getAttribute("currentUser")
                instanceof User)) {

            return null;
        }

        User user = (User)
            session.getAttribute("currentUser");

        return "CUSTOMER".equals(user.getRole())
            ? user : null;
    }


    // ==========================================
    // DISPLAY MOCK PAYMENT GATEWAY
    // ==========================================

    @Override
    protected void doGet(
            HttpServletRequest request,
            HttpServletResponse response)
            throws ServletException, IOException {

        response.setHeader(
            "Cache-Control", "no-store"
        );

        HttpSession session =
            request.getSession(false);

        User user = getCustomer(session);

        if (user == null) {

            response.sendRedirect(
                request.getContextPath() + "/login"
            );

            return;
        }


        synchronized (session) {

            // STEP 1: Retrieve pending payment

            PaymentRequest data =
                (PaymentRequest)
                    session.getAttribute("pendingPayment");

            if (data == null ||
                data.getUserId() != user.getUserId()) {

                response.sendRedirect(
                    request.getContextPath() + "/cart"
                );

                return;
            }


            // STEP 2: Validate checkout and cart

            if (!isCheckoutValid(data, session)) {

                invalidatePayment(session);

                session.setAttribute(
                    "orderError",
                    "Your checkout details have changed. "
                    + "Please review your order again."
                );

                response.sendRedirect(
                    request.getContextPath() + "/checkout"
                );

                return;
            }


            // STEP 3: Validate discount calculation

            if (!isAmountValid(data)) {

                invalidatePayment(session);

                session.setAttribute(
                    "orderError",
                    "Invalid payment amount. "
                    + "Please review your checkout."
                );

                response.sendRedirect(
                    request.getContextPath() + "/checkout"
                );

                return;
            }


            // STEP 4: Generate CSRF token

            String csrfToken =
                (String) session.getAttribute(
                    "paymentCsrfToken"
                );

            if (csrfToken == null) {

                csrfToken =
                    UUID.randomUUID().toString();

                session.setAttribute(
                    "paymentCsrfToken",
                    csrfToken
                );
            }


            // STEP 5: Generate payment attempt token

            String attemptToken =
                UUID.randomUUID().toString();

            session.setAttribute(
                "paymentAttemptToken",
                attemptToken
            );


            // STEP 6: Send payment information to JSP

            request.setAttribute(
                "paymentRequest", data
            );

            request.setAttribute(
                "csrfToken", csrfToken
            );

            request.setAttribute(
                "attemptToken", attemptToken
            );


            // ======================================
            // COUPON AND DISCOUNT INFORMATION
            // ======================================

            request.setAttribute(
                "couponCode",
                data.getCouponCode()
            );

            request.setAttribute(
                "subtotal",
                data.getSubtotal()
            );

            request.setAttribute(
                "discountAmount",
                data.getDiscountAmount()
            );

            request.setAttribute(
                "payableAmount",
                data.getPayableAmount()
            );


            // STEP 7: Previous payment error

            request.setAttribute(
                "paymentError",
                session.getAttribute("paymentError")
            );

            session.removeAttribute("paymentError");


            // STEP 8: Previous failed payment

            request.setAttribute(
                "failedPayment",
                session.getAttribute("failedPayment")
            );

            session.removeAttribute("failedPayment");
        }


        // STEP 9: Forward to payment page

        request.getRequestDispatcher(
            "/WEB-INF/views/mock-payment.jsp"
        ).forward(request, response);
    }



    // ==========================================
    // PROCESS MOCK PAYMENT
    // ==========================================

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

        User user = getCustomer(session);

        if (user == null) {

            response.sendRedirect(
                request.getContextPath() + "/login"
            );

            return;
        }


        // STEP 1: Read submitted form values

        String submittedCsrf =
            request.getParameter("csrfToken");

        String submittedAttempt =
            request.getParameter("attemptToken");

        String method =
            request.getParameter("paymentMethod");

        String outcome =
            request.getParameter("outcome");


        synchronized (session) {


            // ======================================
            // STEP 2: VERIFY CSRF TOKEN
            // ======================================

            String savedCsrf =
                (String) session.getAttribute(
                    "paymentCsrfToken"
                );

            if (savedCsrf == null ||
                !savedCsrf.equals(submittedCsrf)) {

                response.sendError(
                    HttpServletResponse.SC_FORBIDDEN,
                    "Invalid CSRF token."
                );

                return;
            }


            // ======================================
            // STEP 3: VERIFY PAYMENT ATTEMPT TOKEN
            // ======================================

            String savedAttempt =
                (String) session.getAttribute(
                    "paymentAttemptToken"
                );

            if (savedAttempt == null ||
                !savedAttempt.equals(submittedAttempt)) {

                response.sendError(
                    HttpServletResponse.SC_CONFLICT,
                    "Invalid or expired payment attempt."
                );

                return;
            }


            // ======================================
            // STEP 4: VALIDATE PAYMENT METHOD
            // ======================================

            if (!Arrays.asList(
                    "UPI",
                    "CARD",
                    "NET_BANKING"
                ).contains(method)) {

                response.sendError(
                    HttpServletResponse.SC_BAD_REQUEST,
                    "Invalid payment method."
                );

                return;
            }


            // ======================================
            // STEP 5: VALIDATE SIMULATION OUTCOME
            // ======================================

            if (!"SUCCESS".equals(outcome) &&
                !"FAILED".equals(outcome)) {

                response.sendError(
                    HttpServletResponse.SC_BAD_REQUEST,
                    "Invalid simulation outcome."
                );

                return;
            }


            // ======================================
            // STEP 6: VALIDATE PAYMENT OWNERSHIP
            // ======================================

            PaymentRequest data =
                (PaymentRequest)
                    session.getAttribute("pendingPayment");

            if (data == null ||
                data.getUserId() != user.getUserId()) {

                response.sendError(
                    HttpServletResponse.SC_FORBIDDEN,
                    "Invalid payment request."
                );

                return;
            }


            // ======================================
            // STEP 7: VALIDATE CHECKOUT
            // ======================================

            if (!isCheckoutValid(data, session)) {

                invalidatePayment(session);

                session.setAttribute(
                    "orderError",
                    "Your cart or checkout details have "
                    + "changed. Please review your order."
                );

                response.sendRedirect(
                    request.getContextPath() + "/checkout"
                );

                return;
            }


            // ======================================
            // STEP 8: VALIDATE COUPON AMOUNTS
            // ======================================

            if (!isAmountValid(data)) {

                invalidatePayment(session);

                session.setAttribute(
                    "orderError",
                    "Invalid discount or payable amount. "
                    + "Please review your checkout."
                );

                response.sendRedirect(
                    request.getContextPath() + "/checkout"
                );

                return;
            }


            // ======================================
            // STEP 9: CONSUME ONE-TIME ATTEMPT TOKEN
            // ======================================

            session.removeAttribute(
                "paymentAttemptToken"
            );


            try {


                // ==================================
                // STEP 10: PROCESS MOCK PAYMENT
                // ==================================

                /*
                 * PaymentRequest contains:
                 *
                 * User ID
                 * Cart snapshot
                 * Original checkout total
                 * Checkout token
                 * Delivery details
                 * Coupon code
                 * Subtotal
                 * Discount amount
                 * Final payable amount
                 *
                 * PaymentDAOImpl must revalidate
                 * these amounts using database prices
                 * and coupon eligibility.
                 */

                PaymentResult result =
                    paymentDAO.processPayment(
                        data,
                        method,
                        submittedAttempt,
                        "SUCCESS".equals(outcome)
                    );

                if (result == null) {

                    throw new SQLException(
                        "Payment result is unavailable."
                    );
                }


                // ==================================
                // STEP 11: SUCCESSFUL PAYMENT
                // ==================================

                if (result.isSuccessful()) {


                    // Preserve order confirmation

                    session.setAttribute(
                        "lastPlacedOrder",
                        result.getOrder()
                    );


                    // Preserve payment confirmation

                    session.setAttribute(
                        "lastPayment",
                        result.getPayment()
                    );


                    // Clear checkout only after DAO success

                    clearSuccessfulCheckout(session);


                    // Redirect to order success page

                    response.sendRedirect(
                        request.getContextPath()
                        + "/place-order"
                    );

                } else {


                    // ==============================
                    // STEP 12: FAILED PAYMENT
                    // ==============================

                    /*
                     * Preserve:
                     * Cart
                     * Checkout details
                     * Applied coupon
                     * Pending payment
                     *
                     * The customer can retry.
                     */

                    session.setAttribute(
                        "failedPayment",
                        result.getPayment()
                    );

                    response.sendRedirect(
                        request.getContextPath()
                        + "/mock-payment"
                    );
                }


            } catch (IllegalArgumentException e) {


                // ==================================
                // STEP 13: INVALID OR STALE CHECKOUT
                // ==================================

                invalidatePayment(session);

                session.setAttribute(
                    "orderError",
                    "Your prices or coupon eligibility "
                    + "may have changed. "
                    + "Please review your checkout."
                );

                response.sendRedirect(
                    request.getContextPath()
                    + "/checkout"
                );


            } catch (SQLException e) {


                // ==================================
                // STEP 14: DATABASE ERROR HANDLING
                // ==================================

                log("Mock payment processing failed", e);

                invalidatePayment(session);

                session.setAttribute(
                    "orderError",
                    "Unable to confirm payment. "
                    + "Please check your payment history "
                    + "before starting another checkout."
                );

                response.sendRedirect(
                    request.getContextPath()
                    + "/checkout"
                );
            }
        }
    }



    // ==========================================
    // VALIDATE CHECKOUT SNAPSHOT
    // ==========================================

    private boolean isCheckoutValid(
            PaymentRequest data,
            HttpSession session) {

        if (data == null ||
            data.getCart() == null ||
            data.getCart().isEmpty() ||
            data.getCheckoutToken() == null) {

            return false;
        }


        // Check current cart

        if (!data.getCart().equals(
                session.getAttribute("cart"))) {

            return false;
        }


        // Check checkout cart snapshot

        if (!data.getCart().equals(
                session.getAttribute("checkoutCart"))) {

            return false;
        }


        // Check checkout token

        if (!data.getCheckoutToken().equals(
                session.getAttribute("checkoutToken"))) {

            return false;
        }


        // Check original checkout total

        Object savedTotal =
            session.getAttribute("checkoutTotal");

        if (!(savedTotal instanceof BigDecimal)) {

            return false;
        }

        BigDecimal checkoutTotal =
            (BigDecimal) savedTotal;

        if (data.getTotal() == null ||
            data.getTotal().compareTo(checkoutTotal) != 0) {

            return false;
        }

        return true;
    }



    // ==========================================
    // VALIDATE SUBTOTAL, DISCOUNT AND FINAL TOTAL
    // ==========================================

    private boolean isAmountValid(PaymentRequest data) {

        BigDecimal subtotal =
            data.getSubtotal();

        BigDecimal discount =
            data.getDiscountAmount();

        BigDecimal payableAmount =
            data.getPayableAmount();

        String couponCode =
            data.getCouponCode();


        // Check missing amounts

        if (subtotal == null ||
            discount == null ||
            payableAmount == null) {

            return false;
        }


        // Subtotal must match original cart total

        if (data.getTotal() == null ||
            subtotal.compareTo(data.getTotal()) != 0) {

            return false;
        }


        // Subtotal must be positive

        if (subtotal.signum() <= 0) {

            return false;
        }


        // Discount cannot be negative

        if (discount.signum() < 0) {

            return false;
        }


        // Discount cannot exceed subtotal

        if (discount.compareTo(subtotal) > 0) {

            return false;
        }


        // Final amount cannot be negative

        if (payableAmount.signum() < 0) {

            return false;
        }


        // No coupon means no discount

        if ((couponCode == null ||
             couponCode.trim().isEmpty()) &&
             discount.signum() != 0) {

            return false;
        }


        // Verify final amount calculation

        BigDecimal calculatedAmount =
            subtotal.subtract(discount);

        return calculatedAmount.compareTo(
            payableAmount
        ) == 0;
    }



    // ==========================================
    // INVALIDATE OLD PAYMENT REQUEST
    // ==========================================

    private void invalidatePayment(
            HttpSession session) {

        session.removeAttribute("pendingPayment");

        session.removeAttribute("paymentCsrfToken");

        session.removeAttribute("paymentAttemptToken");

        session.removeAttribute("failedPayment");

        session.removeAttribute("paymentError");
    }



    // ==========================================
    // CLEAR CHECKOUT AFTER SUCCESSFUL PAYMENT
    // ==========================================

    private void clearSuccessfulCheckout(
            HttpSession session) {


        // Cart information

        session.removeAttribute("cart");


        // Checkout information

        session.removeAttribute("checkoutToken");

        session.removeAttribute("checkoutCart");

        session.removeAttribute("checkoutTotal");

        session.removeAttribute("checkoutAddress");


        // Coupon information

        session.removeAttribute("appliedCoupon");

        session.removeAttribute("appliedCouponCode");

        session.removeAttribute("couponCode");

        session.removeAttribute("couponResult");

        session.removeAttribute("couponSuccess");

        session.removeAttribute("couponError");

        session.removeAttribute("checkoutSubtotal");

        session.removeAttribute("checkoutDiscount");

        session.removeAttribute("checkoutFinalAmount");


        // Payment information

        invalidatePayment(session);


        // Delivery information

        session.removeAttribute("deliveryForm");

        session.removeAttribute("orderError");
    }

}