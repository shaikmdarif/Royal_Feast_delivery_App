package com.food.controller;

import java.io.IOException;
import java.sql.SQLException;
import java.util.LinkedHashMap;
import java.util.Map;
import java.util.UUID;

import com.food.dao.ReorderDAO;
import com.food.daoimpl.ReorderDAOImpl;

import com.food.model.User;
import com.food.model.ReorderItem;
import com.food.model.ReorderDetails;

import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;

@WebServlet("/reorder")
public class ReorderServlet extends HttpServlet {

    private static final long serialVersionUID = 1L;

    private final ReorderDAO reorderDAO =
        new ReorderDAOImpl();

    // ==========================================
    // CUSTOMER SESSION VALIDATION
    // ==========================================

    private User getCustomer(HttpSession session) {

        if (session == null) {
            return null;
        }

        Object obj =
            session.getAttribute("currentUser");

        if (!(obj instanceof User)) {
            return null;
        }

        User user = (User) obj;

        if (!"CUSTOMER".equals(user.getRole())) {
            return null;
        }

        return user;
    }

    // ==========================================
    // GENERATE REVIEW SIGNATURE
    // ==========================================

    private String createSignature(
            ReorderDetails details) {

        StringBuilder signature =
            new StringBuilder();

        signature.append(
            details.getOrderId()
        ).append("|");

        signature.append(
            details.getRestaurantId()
        ).append("|");

        signature.append(
            details.getStatus()
        ).append("|");

        signature.append(
            details.isRestaurantActive()
        ).append("|");

        for (ReorderItem item : details.getItems()) {

            signature.append(
                item.getMenuId()
            ).append(":");

            signature.append(
                item.getQuantity()
            ).append(":");

            signature.append(
                item.getCurrentPrice()
                    .stripTrailingZeros()
                    .toPlainString()
            ).append(":");

            signature.append(
                item.isAvailable()
            ).append("|");
        }

        return signature.toString();
    }

    // ==========================================
    // GET: DISPLAY REORDER CONFIRMATION PAGE
    // ==========================================

    @Override
    @SuppressWarnings("unchecked")
    protected void doGet(
            HttpServletRequest request,
            HttpServletResponse response)
            throws ServletException, IOException {

        HttpSession session =
            request.getSession(false);

        User user = getCustomer(session);

        if (user == null) {

            response.sendRedirect(
                request.getContextPath() + "/login"
            );

            return;
        }

        int orderId;

        try {

            orderId = Integer.parseInt(
                request.getParameter("orderId")
            );

            if (orderId <= 0) {
                throw new NumberFormatException();
            }

        } catch (NumberFormatException e) {

            response.sendError(
                400, "Invalid order ID."
            );

            return;
        }

        try {

            ReorderDetails details =
                reorderDAO.getReorderDetails(
                    orderId,
                    user.getUserId()
                );

            // Ownership validation

            if (details == null) {

                response.sendError(
                    404, "Order not found."
                );

                return;
            }

            // Only delivered orders

            if (!"DELIVERED".equals(
                    details.getStatus())) {

                response.sendError(
                    403,
                    "Only delivered orders can be reordered."
                );

                return;
            }

            Map<Integer, Integer> cartSnapshot;

            String token =
                UUID.randomUUID().toString();

            synchronized (session) {

                Map<Integer, Integer> cart =

                    (Map<Integer, Integer>)
                        session.getAttribute("cart");

                cartSnapshot =
                    cart == null

                        ? new LinkedHashMap<>()

                        : new LinkedHashMap<>(cart);

                // Save CSRF token

                session.setAttribute(
                    "reorderToken", token
                );

                session.setAttribute(
                    "reorderOrderId", orderId
                );

                session.setAttribute(
                    "reorderSignature",
                    createSignature(details)
                );

                session.setAttribute(
                    "reorderCartSnapshot",
                    cartSnapshot
                );
            }

            boolean cartConflict =

                !reorderDAO.isCartCompatible(
                    cartSnapshot,
                    details.getRestaurantId()
                );

            // Send data to JSP

            request.setAttribute(
                "reorderDetails", details
            );

            request.setAttribute(
                "reorderToken", token
            );

            request.setAttribute(
                "cartConflict", cartConflict
            );

            request.setAttribute(
                "hasExistingCart",
                !cartSnapshot.isEmpty()
            );

            synchronized (session) {

                request.setAttribute(
                    "reorderError",
                    session.getAttribute("reorderError")
                );

                session.removeAttribute(
                    "reorderError"
                );
            }

            response.setHeader(
                "Cache-Control", "no-store"
            );

            request.getRequestDispatcher(
                "/WEB-INF/views/reorder.jsp"
            ).forward(request, response);

        } catch (SQLException e) {

            log("Unable to retrieve reorder details", e);

            response.sendError(
                500,
                "Unable to retrieve reorder details."
            );
        }
    }

    // ==========================================
    // POST: ADD PREVIOUS ORDER ITEMS TO CART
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

        User user = getCustomer(session);

        if (user == null) {

            response.sendRedirect(
                request.getContextPath() + "/login"
            );

            return;
        }

        int orderId;

        try {

            orderId = Integer.parseInt(
                request.getParameter("orderId")
            );

            if (orderId <= 0) {
                throw new NumberFormatException();
            }

        } catch (NumberFormatException e) {

            response.sendError(
                400, "Invalid order ID."
            );

            return;
        }

        String submittedToken =
            request.getParameter("reorderToken");

        String cartAction =
            request.getParameter("cartAction");

        synchronized (session) {

            // STEP 1: CSRF validation

            String savedToken =
                (String) session.getAttribute(
                    "reorderToken"
                );

            Integer savedOrderId =
                (Integer) session.getAttribute(
                    "reorderOrderId"
                );

            if (savedToken == null ||

                !savedToken.equals(submittedToken) ||

                savedOrderId == null ||

                savedOrderId.intValue() != orderId) {

                response.sendError(
                    403,
                    "Invalid or expired reorder request."
                );

                return;
            }

            // STEP 2: Consume token
            // Prevent duplicate submission

            session.removeAttribute("reorderToken");

            session.removeAttribute("reorderOrderId");

            String savedSignature =
                (String) session.getAttribute(
                    "reorderSignature"
                );

            session.removeAttribute(
                "reorderSignature"
            );

            Map<Integer, Integer> reviewedCart =

                (Map<Integer, Integer>)
                    session.getAttribute(
                        "reorderCartSnapshot"
                    );

            session.removeAttribute(
                "reorderCartSnapshot"
            );

            // STEP 3: Validate requested cart action

            if (!"MERGE".equals(cartAction) &&
                !"REPLACE".equals(cartAction)) {

                response.sendError(
                    400, "Invalid cart action."
                );

                return;
            }

            try {

                // STEP 4: Retrieve latest order data

                ReorderDetails details =

                    reorderDAO.getReorderDetails(
                        orderId,
                        user.getUserId()
                    );

                if (details == null) {

                    response.sendError(
                        404, "Order not found."
                    );

                    return;
                }

                // STEP 5: Validate order status

                if (!"DELIVERED".equals(
                        details.getStatus())) {

                    response.sendError(
                        403,
                        "This order cannot be reordered."
                    );

                    return;
                }

                // STEP 6: Validate food availability

                if (!details.canReorder()) {

                    redirectWithError(
                        request,
                        response,
                        session,
                        orderId,
                        "Some food items or the restaurant "
                        + "are currently unavailable."
                    );

                    return;
                }

                // STEP 7: Detect price changes
                // after confirmation page opened

                if (savedSignature == null ||

                    !savedSignature.equals(
                        createSignature(details)
                    )) {

                    redirectWithError(
                        request,
                        response,
                        session,
                        orderId,
                        "Food details or prices have changed. "
                        + "Please review your order again."
                    );

                    return;
                }

                // STEP 8: Retrieve existing cart

                Map<Integer, Integer> existingCart =

                    (Map<Integer, Integer>)
                        session.getAttribute("cart");

                Map<Integer, Integer> currentCart =

                    existingCart == null

                        ? new LinkedHashMap<>()

                        : new LinkedHashMap<>(
                            existingCart
                        );

                // Prevent overwriting cart changed
                // in another browser tab

                if (reviewedCart == null ||

                    !currentCart.equals(reviewedCart)) {

                    redirectWithError(
                        request,
                        response,
                        session,
                        orderId,
                        "Your cart has changed. "
                        + "Please review it again."
                    );

                    return;
                }

                // STEP 9: Restaurant conflict validation

                boolean compatible =

                    reorderDAO.isCartCompatible(
                        currentCart,
                        details.getRestaurantId()
                    );

                if (!compatible &&
                    !"REPLACE".equals(cartAction)) {

                    redirectWithError(
                        request,
                        response,
                        session,
                        orderId,
                        "Your existing cart contains "
                        + "unavailable items or food from "
                        + "another restaurant. "
                        + "Please select Replace Cart."
                    );

                    return;
                }

                // STEP 10: Prepare new cart

                Map<Integer, Integer> newCart =
                    new LinkedHashMap<>();

                if ("MERGE".equals(cartAction)) {

                    newCart.putAll(currentCart);
                }

                // STEP 11: Add reordered food items

                for (ReorderItem item :
                        details.getItems()) {

                    int menuId =
                        item.getMenuId();

                    int previousQuantity =

                        newCart.getOrDefault(
                            menuId, 0
                        );

                    int updatedQuantity =

                        previousQuantity +
                        item.getQuantity();

                    if (updatedQuantity > 99) {

                        redirectWithError(
                            request,
                            response,
                            session,
                            orderId,
                            "Maximum quantity per food "
                            + "item is 99. Please review "
                            + "your existing cart."
                        );

                        return;
                    }

                    newCart.put(
                        menuId,
                        updatedQuantity
                    );
                }

                // STEP 12: Update session cart
                // Only after successful validation

                session.setAttribute(
                    "cart", newCart
                );

                // Invalidate previous checkout data

                session.removeAttribute(
                    "checkoutToken"
                );

                session.removeAttribute(
                    "checkoutCart"
                );

                session.removeAttribute(
                    "checkoutTotal"
                );

                session.removeAttribute(
                    "checkoutAddress"
                );

                // Success message

                session.setAttribute(
                    "reorderSuccess",
                    "Your previous order items have "
                    + "been added to your cart."
                );

                // STEP 13: Redirect to cart

                response.sendRedirect(
                    request.getContextPath() + "/cart"
                );

            } catch (SQLException e) {

                log("Reorder processing failed", e);

                redirectWithError(
                    request,
                    response,
                    session,
                    orderId,
                    "Unable to process your reorder. "
                    + "Please try again."
                );
            }
        }
    }

    // ==========================================
    // COMMON ERROR REDIRECTION METHOD
    // ==========================================

    private void redirectWithError(
            HttpServletRequest request,
            HttpServletResponse response,
            HttpSession session,
            int orderId,
            String message) throws IOException {

        session.setAttribute(
            "reorderError",
            message
        );

        response.sendRedirect(

            request.getContextPath() +

            "/reorder?orderId=" + orderId
        );
    }
}