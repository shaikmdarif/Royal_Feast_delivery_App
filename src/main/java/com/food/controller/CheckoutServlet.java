package com.food.controller;

import java.io.IOException;
import java.math.BigDecimal;
import java.sql.SQLException;
import java.util.*;

import com.food.model.User;
import com.food.model.MenuItem;
import com.food.model.Restaurant;
import com.food.model.CouponResult;

import com.food.dao.CouponDAO;

import com.food.daoimpl.CouponDAOImpl;
import com.food.daoimpl.MenuDAOImpl;
import com.food.daoimpl.RestaurantDAOImpl;
import com.food.daoimpl.UserDAOImpl;

import com.food.util.CouponSecurity;

import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.*;

@WebServlet("/checkout")
public class CheckoutServlet extends HttpServlet {

    private static final long serialVersionUID = 1L;

    private final CouponDAO couponDAO =
        new CouponDAOImpl();


    // ==========================================
    // DISPLAY CHECKOUT PAGE
    // ==========================================

    @Override
    @SuppressWarnings("unchecked")
    protected void doGet(
            HttpServletRequest request,
            HttpServletResponse response)
            throws ServletException, IOException {

        response.setHeader(
            "Cache-Control", "no-store"
        );

        HttpSession session =
            request.getSession(false);


        // ======================================
        // STEP 1: CHECK CUSTOMER LOGIN
        // ======================================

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

        if (!"CUSTOMER".equals(user.getRole())) {

            response.sendError(403);

            return;
        }


        // ======================================
        // STEP 2: VERIFY REGISTERED CUSTOMER
        // ======================================

        User customer =
            new UserDAOImpl().getUserById(
                user.getUserId()
            );

        if (customer == null ||
            !"CUSTOMER".equals(customer.getRole())) {

            response.sendError(403);

            return;
        }


        // ======================================
        // STEP 3: GET CART SNAPSHOT
        // ======================================

        Map<Integer, Integer> cart;

        synchronized (session) {

            Map<Integer, Integer> existingCart =
                (Map<Integer, Integer>)
                    session.getAttribute("cart");

            if (existingCart == null ||
                existingCart.isEmpty()) {

                clearCheckout(session);

                response.sendRedirect(
                    request.getContextPath() + "/cart"
                );

                return;
            }

            cart = new LinkedHashMap<>(existingCart);
        }


        // ======================================
        // STEP 4: FETCH ACTIVE RESTAURANTS
        // ======================================

        Set<Integer> activeRestaurants =
            new HashSet<>();

        for (Restaurant restaurant :
                new RestaurantDAOImpl()
                    .getActiveRestaurants()) {

            activeRestaurants.add(
                restaurant.getRestaurantId()
            );
        }


        // ======================================
        // STEP 5: FETCH AVAILABLE FOOD ITEMS
        // ======================================

        Map<Integer, MenuItem> items =
            new LinkedHashMap<>();

        for (MenuItem item :
                new MenuDAOImpl()
                    .getAvailableMenuItems()) {

            if (activeRestaurants.contains(
                    item.getRestaurantId())) {

                items.put(
                    item.getMenuId(),
                    item
                );
            }
        }


        // ======================================
        // STEP 6: CALCULATE CART SUBTOTAL
        // ======================================

        BigDecimal total =
            new BigDecimal("0.00");

        int totalQuantity = 0;

        int restaurantId = -1;


        for (Map.Entry<Integer, Integer> entry :
                cart.entrySet()) {

            MenuItem item =
                items.get(entry.getKey());

            Integer quantity =
                entry.getValue();


            // Check item availability

            if (item == null ||
                quantity == null ||
                quantity < 1 ||
                quantity > 99 ||
                item.getPrice() == null ||
                item.getPrice().signum() < 0) {

                response.sendRedirect(
                    request.getContextPath()
                    + "/cart?unavailable=1"
                );

                return;
            }


            // Allow only one restaurant per order

            if (restaurantId == -1) {

                restaurantId =
                    item.getRestaurantId();
            }

            if (restaurantId !=
                    item.getRestaurantId()) {

                response.sendRedirect(
                    request.getContextPath()
                    + "/cart?unavailable=1"
                );

                return;
            }


            // Calculate individual item total

            BigDecimal itemTotal =
                item.getPrice().multiply(
                    BigDecimal.valueOf(quantity)
                );


            total = total.add(itemTotal);

            totalQuantity += quantity;
        }


        if (total.signum() <= 0) {

            response.sendRedirect(
                request.getContextPath() + "/cart"
            );

            return;
        }


        // ======================================
        // STEP 7: PREPARE COUPON INFORMATION
        // ======================================

        BigDecimal subtotal = total;

        BigDecimal discount =
            new BigDecimal("0.00");

        BigDecimal payableAmount = subtotal;

        CouponResult couponResult = null;

        String confirmedCouponCode = null;


        // ======================================
        // STEP 8: VALIDATE CHECKOUT AND COUPON
        // ======================================

        synchronized (session) {


            // Ensure cart has not changed

            Object currentCart =
                session.getAttribute("cart");

            if (!cart.equals(currentCart)) {

                clearCheckout(session);

                response.sendRedirect(
                    request.getContextPath()
                    + "/cart?changed=1"
                );

                return;
            }


            // Remove previous checkout snapshot
            // and invalidate any old payment request

            clearCheckout(session);


            // Get applied coupon from session

            String appliedCode =
                (String) session.getAttribute(
                    "appliedCouponCode"
                );


            if (appliedCode != null &&
                !appliedCode.trim().isEmpty()) {

                try {

                    couponResult =
                        couponDAO.validateCoupon(
                            user.getUserId(),
                            appliedCode.trim(),
                            subtotal
                        );


                    if (couponResult != null &&
                        couponResult.isValid()) {

                        discount =
                            couponResult.getDiscount();

                        payableAmount =
                            couponResult.getFinalAmount();


                        // Validate discount calculation

                        if (discount == null ||
                            payableAmount == null ||
                            discount.signum() < 0 ||
                            discount.compareTo(subtotal) > 0 ||
                            payableAmount.signum() < 0 ||
                            subtotal.subtract(discount)
                                .compareTo(payableAmount) != 0) {

                            throw new SQLException(
                                "Invalid coupon calculation."
                            );
                        }


                        confirmedCouponCode =
                            couponResult.getCoupon()
                                .getCouponCode();


                        session.setAttribute(
                            "appliedCouponCode",
                            confirmedCouponCode
                        );

                    } else {


                        // Remove invalid coupon

                        session.removeAttribute(
                            "appliedCouponCode"
                        );

                        session.removeAttribute(
                            "couponSuccess"
                        );


                        session.setAttribute(
                            "couponError",

                            couponResult == null
                                ? "Unable to validate coupon."
                                : couponResult.getMessage()
                        );


                        discount =
                            new BigDecimal("0.00");

                        payableAmount = subtotal;

                        confirmedCouponCode = null;
                    }

                } catch (SQLException e) {

                    log(
                        "Coupon validation failed",
                        e
                    );

                    clearCheckout(session);

                    response.sendError(
                        500,
                        "Unable to validate checkout discount."
                    );

                    return;
                }
            }


            // ==================================
            // STEP 9: GENERATE CHECKOUT TOKEN
            // ==================================

            String checkoutToken =
                UUID.randomUUID().toString();


            // ==================================
            // STEP 10: SAVE CHECKOUT SESSION
            // ==================================

            session.setAttribute(
                "checkoutToken",
                checkoutToken
            );

            session.setAttribute(
                "checkoutCart",

                Collections.unmodifiableMap(
                    new LinkedHashMap<>(cart)
                )
            );


            // Original subtotal

            session.setAttribute(
                "checkoutTotal",
                subtotal
            );


            // Coupon discount

            session.setAttribute(
                "checkoutDiscount",
                discount
            );


            // Final payable amount

            session.setAttribute(
                "checkoutPayableAmount",
                payableAmount
            );


            // Confirmed coupon code

            if (confirmedCouponCode != null) {

                session.setAttribute(
                    "checkoutCouponCode",
                    confirmedCouponCode
                );

            } else {

                session.removeAttribute(
                    "checkoutCouponCode"
                );
            }


            // Remove old address restriction

            session.removeAttribute(
                "checkoutAddress"
            );


            // ==================================
            // STEP 11: RESTORE DELIVERY DETAILS
            // ==================================

            request.setAttribute(
                "deliveryForm",

                session.getAttribute(
                    "deliveryForm"
                )
            );

            session.removeAttribute(
                "deliveryForm"
            );


            // ==================================
            // STEP 12: SEND CHECKOUT DETAILS
            // ==================================

            request.setAttribute(
                "customer",
                customer
            );

            request.setAttribute(
                "items",
                items
            );

            request.setAttribute(
                "quantities",
                cart
            );

            request.setAttribute(
                "total",
                subtotal
            );

            request.setAttribute(
                "totalQuantity",
                totalQuantity
            );

            request.setAttribute(
                "checkoutToken",
                checkoutToken
            );


            // ==================================
            // STEP 13: SEND COUPON DETAILS
            // ==================================

            request.setAttribute(
                "couponResult",
                couponResult
            );

            request.setAttribute(
                "couponSubtotal",
                subtotal
            );

            request.setAttribute(
                "couponDiscount",
                discount
            );

            request.setAttribute(
                "couponPayableAmount",
                payableAmount
            );

            request.setAttribute(
                "couponToken",

                CouponSecurity.getToken(session)
            );
        }


        // ======================================
        // STEP 14: DISPLAY CHECKOUT PAGE
        // ======================================

        request.getRequestDispatcher(
            "/WEB-INF/views/checkout.jsp"
        ).forward(request, response);
    }



    // ==========================================
    // CLEAR OLD CHECKOUT AND PAYMENT INFORMATION
    // ==========================================

    private void clearCheckout(
            HttpSession session) {

        // Checkout snapshot

        session.removeAttribute("checkoutToken");

        session.removeAttribute("checkoutCart");

        session.removeAttribute("checkoutTotal");

        session.removeAttribute("checkoutAddress");


        // Previous coupon calculation

        session.removeAttribute("checkoutCouponCode");

        session.removeAttribute("checkoutDiscount");

        session.removeAttribute("checkoutPayableAmount");


        // Previous online payment request

        session.removeAttribute("pendingPayment");

        session.removeAttribute("paymentCsrfToken");

        session.removeAttribute("paymentAttemptToken");

        session.removeAttribute("paymentError");

        session.removeAttribute("failedPayment");


        /*
         * Do not remove the cart or appliedCouponCode.
         *
         * The customer may return from the payment
         * gateway and continue with the same cart
         * and coupon.
         */
    }

}