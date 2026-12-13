package com.food.controller;
import java.io.IOException;
import java.math.BigDecimal;
import java.sql.SQLException;
import java.util.Map;
import java.util.HashMap;
import java.util.Locale;
import com.food.model.User;
import com.food.model.Order;
import com.food.model.Payment;
import com.food.model.PaymentRequest;
import com.food.dao.OrderDAO;
import com.food.dao.PaymentDAO;
import com.food.daoimpl.OrderDAOImpl;
import com.food.daoimpl.UserDAOImpl;
import com.food.daoimpl.PaymentDAOImpl;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.*;
@WebServlet("/place-order")
public class PlaceOrderServlet extends HttpServlet {
    private static final long serialVersionUID = 1L;
    private final OrderDAO orderDAO =
        new OrderDAOImpl();
    private final PaymentDAO paymentDAO =
        new PaymentDAOImpl();
    // ==========================================
    // PROCESS ORDER PLACEMENT
    // ==========================================
    @Override
    @SuppressWarnings("unchecked")
    protected void doPost(
            HttpServletRequest request,
            HttpServletResponse response)
            throws ServletException, IOException {
        request.setCharacterEncoding("UTF-8");
        HttpSession session =
            request.getSession(false);
        // STEP 1: Check customer login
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
        // STEP 2: Read payment details
        String paymentMethod =
            request.getParameter("paymentMethod");
        String submittedToken =
            request.getParameter("checkoutToken");
        // STEP 3: Read delivery details
        String receiverName =
            clean(request.getParameter("receiverName"));
        String phoneNumber =
            clean(request.getParameter("phoneNumber"));
        String deliveryAddress =
            clean(request.getParameter("deliveryAddress"));
        String landmark =
            clean(request.getParameter("landmark"));
        String addressType =
            clean(request.getParameter("addressType"));
        response.setHeader("Cache-Control", "no-store");
        // Normalize the address type to match OrderDAOImpl.
        switch (addressType.toUpperCase(Locale.ROOT)) {
            case "HOME": addressType = "Home"; break;
            case "WORK":
            case "OFFICE": addressType = "Work"; break;
            case "OTHER": addressType = "Other"; break;
            default: break;
        }
        synchronized (session) {
            // STEP 4: Validate checkout token
            String savedToken =
                (String)
                session.getAttribute("checkoutToken");
            if (savedToken == null ||
                !savedToken.equals(submittedToken)) {
                response.sendError(
                    403,
                    "Invalid or expired checkout token."
                );
                return;
            }
            // STEP 5: Validate payment method
            if (!"COD".equals(paymentMethod) &&
                !"ONLINE".equals(paymentMethod)) {
                response.sendError(
                    400,
                    "Invalid payment method."
                );
                return;
            }
            // STEP 6: Validate cart
            Map<Integer, Integer> cart =
                (Map<Integer, Integer>)
                    session.getAttribute("cart");
            Map<Integer, Integer> checkoutCart =
                (Map<Integer, Integer>)
                    session.getAttribute("checkoutCart");
            BigDecimal expectedTotal =
                (BigDecimal)
                    session.getAttribute("checkoutTotal");
            if (cart == null ||
                cart.isEmpty() ||
                !cart.equals(checkoutCart) ||
                expectedTotal == null ||
                expectedTotal.signum() <= 0) {
                response.sendRedirect(
                    request.getContextPath() +
                    "/cart?changed=1"
                );
                return;
            }
            // Coupon quote saved by CheckoutServlet when rendering checkout.
            // checkoutTotal is the original subtotal, not the payable amount.
            String couponCode = (String) session.getAttribute("checkoutCouponCode");
            BigDecimal subtotal = expectedTotal;
            BigDecimal finalAmount = (BigDecimal)
                    session.getAttribute("checkoutPayableAmount");
            BigDecimal discount;

            // Require a server-side quote even when no coupon is applied.
            if (finalAmount == null || finalAmount.signum() < 0 ||
                    finalAmount.compareTo(subtotal) > 0 ||
                    ((couponCode == null || couponCode.isBlank()) &&
                     finalAmount.compareTo(subtotal) != 0)) {
                session.setAttribute("orderError",
                    "Please review your checkout amount again.");
                response.sendRedirect(request.getContextPath() + "/checkout");
                return;
            }
            couponCode = couponCode == null || couponCode.isBlank()
                    ? null : couponCode.trim();
            discount = subtotal.subtract(finalAmount);
            // Use a copy so later cart edits cannot change this payment request.
            cart = new HashMap<>(cart);

            // STEP 7: Verify customer still exists
            User customer =
                new UserDAOImpl().getUserById(
                    user.getUserId()
                );
            if (customer == null ||
                !"CUSTOMER".equals(customer.getRole())) {
                response.sendError(403);
                return;
            }
            // STEP 8: Preserve entered delivery details
            Map<String, String> deliveryForm =
                new HashMap<>();
            deliveryForm.put(
                "receiverName", receiverName
            );
            deliveryForm.put(
                "phoneNumber", phoneNumber
            );
            deliveryForm.put(
                "deliveryAddress", deliveryAddress
            );
            deliveryForm.put(
                "landmark", landmark
            );
            deliveryForm.put(
                "addressType", addressType
            );
            try {
                // STEP 9: Validate delivery details
                validateDeliveryDetails(
                    receiverName,
                    phoneNumber,
                    deliveryAddress,
                    landmark,
                    addressType
                );
                // ======================================
                // STEP 10: ONLINE PAYMENT PROCESS
                // ======================================
                if ("ONLINE".equals(paymentMethod)) {
                    PaymentRequest paymentRequest =
                        new PaymentRequest(
                            user.getUserId(),
                            new HashMap<>(cart),
                            expectedTotal,
                            submittedToken,
                            receiverName,
                            phoneNumber,
                            deliveryAddress,
                            landmark,
                            addressType
                        );
                 // Store the server-side checkout quote; final DAO must revalidate it.
                    paymentRequest.setCouponCode(couponCode);
                    paymentRequest.setSubtotal(subtotal);
                    paymentRequest.setDiscountAmount(discount);
                    paymentRequest.setPayableAmount(finalAmount);
                    // Save checkout information (not proof of payment).
                    session.setAttribute(
                        "pendingPayment",
                        paymentRequest
                    );
                    // Preserve delivery details
                    session.setAttribute(
                        "deliveryForm",
                        deliveryForm
                    );
                    // Remove previous payment tokens
                    session.removeAttribute(
                        "paymentCsrfToken"
                    );
                    session.removeAttribute(
                        "paymentAttemptToken"
                    );
                    session.removeAttribute(
                        "failedPayment"
                    );
                    session.removeAttribute(
                        "paymentError"
                    );
                    // Redirect to Mock Payment Gateway
                    response.sendRedirect(
                        request.getContextPath() +
                        "/mock-payment"
                    );
                    return;
                }
                // ======================================
                // STEP 11: CASH ON DELIVERY PROCESS
                // ======================================
                Order order = orderDAO.placeOrder(
                    user.getUserId(),
                    cart,
                    expectedTotal,
                    paymentMethod,
                    receiverName,
                    phoneNumber,
                    deliveryAddress,
                    landmark,
                    addressType,
                    couponCode,
                    finalAmount
                );
                // STEP 12: Clear cart after successful order
                session.removeAttribute("cart");
                session.removeAttribute("checkoutToken");
                session.removeAttribute("checkoutCart");
                session.removeAttribute("checkoutTotal");
                session.removeAttribute("checkoutCouponCode");
                session.removeAttribute("checkoutPayableAmount");
                session.removeAttribute("appliedCoupon");
                session.removeAttribute("appliedCouponCode");
                session.removeAttribute("checkoutAddress");
                session.removeAttribute("deliveryForm");
                session.removeAttribute("orderError");
                // Remove previous online payment information
                session.removeAttribute("pendingPayment");
                session.removeAttribute("paymentCsrfToken");
                session.removeAttribute("paymentAttemptToken");
                session.removeAttribute("lastPayment");
                session.removeAttribute("failedPayment");
                session.removeAttribute("paymentError");
                // Save recently placed order
                session.setAttribute(
                    "lastPlacedOrder",
                    order
                );
                // STEP 13: Redirect to success page
                response.sendRedirect(
                    request.getContextPath() +
                    "/place-order"
                );
            } catch (IllegalArgumentException e) {
                session.removeAttribute("checkoutToken");
                // Preserve delivery details after validation error
                session.setAttribute(
                    "deliveryForm",
                    deliveryForm
                );
                session.setAttribute(
                    "orderError",
                    e.getMessage()
                );
                response.sendRedirect(
                    request.getContextPath() +
                    "/checkout"
                );
            } catch (SQLException e) {
                session.removeAttribute("checkoutToken");
                log("Order placement failed", e);
                session.setAttribute(
                    "deliveryForm",
                    deliveryForm
                );
                session.setAttribute(
                    "orderError",
                    "Unable to place your order. Please try again."
                );
                response.sendRedirect(
                    request.getContextPath() +
                    "/checkout"
                );
            }
        }
    }
    // ==========================================
    // DISPLAY ORDER SUCCESS PAGE
    // ==========================================
    @Override
    protected void doGet(
            HttpServletRequest request,
            HttpServletResponse response)
            throws ServletException, IOException {
        HttpSession session =
            request.getSession(false);
        // STEP 1: Check customer login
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
        // STEP 2: Get recently placed order
        Order order =
            (Order)
            session.getAttribute("lastPlacedOrder");
        if (order == null ||
            order.getUserId() != user.getUserId()) {
            response.sendRedirect(
                request.getContextPath() + "/home"
            );
            return;
        }
        try {
            // STEP 3: Retrieve latest order status
            String latestStatus =
                orderDAO.getOrderStatus(
                    order.getOrderId(),
                    user.getUserId()
                );
            if (latestStatus == null) {
                response.sendError(
                    404,
                    "Order not found."
                );
                return;
            }
            order.setStatus(latestStatus);
            // ======================================
            // STEP 4: RETRIEVE PAYMENT DETAILS
            // ======================================
            Payment payment = null;
            if ("ONLINE".equals(
                    order.getPaymentMethod())) {
                payment =
                    paymentDAO.getSuccessfulPayment(
                        order.getOrderId(),
                        user.getUserId()
                    );
            }
            // STEP 5: Send information to JSP
            request.setAttribute(
                "order",
                order
            );
            request.setAttribute(
                "orderPayment",
                payment
            );
            request.setAttribute(
                "historyView",
                false
            );
            // Prevent caching of customer information
            response.setHeader(
                "Cache-Control",
                "no-store"
            );
            // STEP 6: Display order success page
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
    // ==========================================
    // REMOVE UNNECESSARY SPACES
    // ==========================================
    private String clean(String value) {
        return value == null
            ? ""
            : value.trim();
    }
    // ==========================================
    // DELIVERY DETAILS VALIDATION
    // ==========================================
    private void validateDeliveryDetails(
            String receiverName,
            String phoneNumber,
            String deliveryAddress,
            String landmark,
            String addressType) {
        // Validate receiver name
        if (receiverName.length() < 2 ||
            receiverName.length() > 100) {
            throw new IllegalArgumentException(
                "Please enter a valid receiver name."
            );
        }
        // Validate Indian mobile number
        if (!phoneNumber.matches("[6-9][0-9]{9}")) {
            throw new IllegalArgumentException(
                "Please enter a valid 10-digit mobile number."
            );
        }
        // Validate delivery address
        if (deliveryAddress.length() < 5 ||
            deliveryAddress.length() > 1000) {
            throw new IllegalArgumentException(
                "Please enter a valid delivery address."
            );
        }
        // Validate optional landmark
        if (landmark.length() > 150) {
            throw new IllegalArgumentException(
                "Landmark cannot exceed 150 characters."
            );
        }
        // Validate address type
        if (!"HOME".equalsIgnoreCase(addressType) &&
            !"WORK".equalsIgnoreCase(addressType) &&
            !"OFFICE".equalsIgnoreCase(addressType) &&
            !"OTHER".equalsIgnoreCase(addressType)) {
            throw new IllegalArgumentException(
                "Please select a valid address type."
            );
        }
    }
}
