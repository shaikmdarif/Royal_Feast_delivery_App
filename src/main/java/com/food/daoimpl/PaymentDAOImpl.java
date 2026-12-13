package com.food.daoimpl;
import java.sql.*;
import java.math.BigDecimal;
import java.util.*;
import com.food.dao.PaymentDAO;
import com.food.dao.CouponDAO;
import com.food.model.CouponResult;
import com.food.model.Payment;
import com.food.model.PaymentRequest;
import com.food.model.PaymentResult;
import com.food.model.Order;
import com.food.model.OrderItem;
import com.food.util.DBConnection;
public class PaymentDAOImpl implements PaymentDAO {
    private Connection getConnection()
            throws SQLException {
        Connection con = DBConnection.getConnection();
        if (con == null) {
            throw new SQLException(
                "Database connection failed."
            );
        }
        return con;
    }
    // PROCESS MOCK PAYMENT
    @Override
    public PaymentResult processPayment(
            PaymentRequest data,
            String paymentMethod,
            String attemptToken,
            boolean simulateSuccess)
            throws SQLException {
        if (!Arrays.asList(
                "UPI", "CARD", "NET_BANKING"
            ).contains(paymentMethod)) {
            throw new IllegalArgumentException(
                "Invalid payment method."
            );
        }
        if (data == null ||
            data.getCart().isEmpty() ||
            data.getTotal() == null ||
            data.getTotal().signum() <= 0) {
            throw new IllegalArgumentException(
                "Invalid checkout information."
            );
        }
        if (attemptToken == null ||
            attemptToken.isBlank() ||
            attemptToken.length() > 64 ||
            data.getCheckoutToken() == null ||
            data.getCheckoutToken().isBlank() ||
            data.getCheckoutToken().length() > 64) {
            throw new IllegalArgumentException(
                "Invalid payment token."
            );
        }
        String transactionId =
            "RF-MOCK-" + UUID.randomUUID().toString();
        String menuSQL =
            "SELECT m.RestaurantID, m.Price " +
            "FROM menu m " +
            "INNER JOIN restaurant r " +
            "ON m.RestaurantID = r.RestaurantID " +
            "WHERE m.MenuID = ? " +
            "AND m.IsAvailable = 1 " +
            "AND r.IsActive = 1 FOR UPDATE";
        String orderSQL =
            "INSERT INTO ordertable " +
            "(UserID, RestaurantID, TotalAmount, " +
            "Status, PaymentMethod, ReceiverName, " +
            "PhoneNumber, DeliveryAddress, Landmark, " +
            "AddressType, Subtotal, DiscountAmount, CouponCode) " +
            "VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?)";
        String itemSQL =
            "INSERT INTO orderitem " +
            "(OrderID, MenuID, Quantity, ItemTotal) " +
            "VALUES (?, ?, ?, ?)";
        String paymentSQL =
            "INSERT INTO mock_payment " +
            "(OrderID, UserID, TransactionID, " +
            "CheckoutToken, AttemptToken, SuccessKey, " +
            "Amount, PaymentMethod, PaymentStatus, " +
            "FailureReason) " +
            "VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?)";
        try (Connection con = getConnection()) {
            con.setAutoCommit(false);
            try {
                // STEP 1: Serialize checkout for the customer (same lock as COD).
                try (PreparedStatement lock = con.prepareStatement(
                        "SELECT UserID FROM `user` WHERE UserID = ? " +
                        "AND Role = 'CUSTOMER' FOR UPDATE")) {
                    lock.setInt(1, data.getUserId());
                    try (ResultSet rs = lock.executeQuery()) {
                        if (!rs.next()) {
                            throw new SQLException("Customer not found.");
                        }
                    }
                }
                // Check duplicate attempts
                String duplicateSQL =
                    "SELECT PaymentID FROM mock_payment " +
                    "WHERE AttemptToken = ? " +
                    "OR SuccessKey = ?";
                try (PreparedStatement ps =
                        con.prepareStatement(duplicateSQL)) {
                    ps.setString(1, attemptToken);
                    ps.setString(
                        2, data.getCheckoutToken()
                    );
                    try (ResultSet rs = ps.executeQuery()) {
                        if (rs.next()) {
                            throw new IllegalArgumentException(
                                "Payment has already been processed."
                            );
                        }
                    }
                }
                // STEP 2: Validate cart and calculate price
                BigDecimal total = BigDecimal.ZERO;
                int restaurantId = -1;
                List<OrderItem> orderItems =
                    new ArrayList<>();
                try (PreparedStatement ps =
                        con.prepareStatement(menuSQL)) {
                    for (Map.Entry<Integer, Integer> entry :
                            new TreeMap<>(
                                data.getCart()
                            ).entrySet()) {
                        int menuId = entry.getKey();
                        int quantity = entry.getValue();
                        if (quantity < 1 || quantity > 99) {
                            throw new IllegalArgumentException(
                                "Invalid food quantity."
                            );
                        }
                        ps.setInt(1, menuId);
                        try (ResultSet rs =
                                ps.executeQuery()) {
                            if (!rs.next()) {
                                throw new IllegalArgumentException(
                                    "A food item is unavailable."
                                );
                            }
                            int currentRestaurant =
                                rs.getInt("RestaurantID");
                            if (restaurantId == -1) {
                                restaurantId =
                                    currentRestaurant;
                            } else if (
                                restaurantId !=
                                currentRestaurant) {
                                throw new IllegalArgumentException(
                                    "Order from one restaurant only."
                                );
                            }
                            BigDecimal price =
                                rs.getBigDecimal("Price");
                            if (price == null || price.signum() < 0) {
                                throw new SQLException("Invalid menu price.");
                            }
                            BigDecimal itemTotal =
                                price.multiply(
                                    BigDecimal.valueOf(
                                        quantity
                                    )
                                );
                            total = total.add(itemTotal);
                            orderItems.add(
                                new OrderItem(
                                    menuId,
                                    quantity,
                                    itemTotal
                                )
                            );
                        }
                    }
                }
                // STEP 3: Prevent price manipulation
                if (total.compareTo(data.getTotal()) != 0) {
                    throw new IllegalArgumentException(
                        "Food prices have changed. " +
                        "Please review your cart."
                    );
                }
                // Revalidate the coupon on the SAME JDBC connection.
                CouponDAO couponDAO = new CouponDAOImpl();
                CouponResult validatedCoupon = null;
                BigDecimal subtotal = total;
                BigDecimal discount = new BigDecimal("0.00");
                BigDecimal finalAmount = subtotal;
                String couponCode = data.getCouponCode();

                if (couponCode != null && !couponCode.isBlank()) {
                    couponCode = couponCode.trim();
                    validatedCoupon = couponDAO.validateForOrder(
                        con, data.getUserId(), couponCode, subtotal
                    );
                    if (validatedCoupon == null || !validatedCoupon.isValid()) {
                        throw new IllegalArgumentException(
                            "Coupon is invalid or no longer available. Review checkout."
                        );
                    }
                    discount = validatedCoupon.getDiscount();
                    finalAmount = validatedCoupon.getFinalAmount();
                    if (discount == null || finalAmount == null ||
                        discount.signum() < 0 || finalAmount.signum() < 0 ||
                        subtotal.subtract(discount).compareTo(finalAmount) != 0) {
                        throw new SQLException("Invalid coupon calculation.");
                    }
                } else {
                    couponCode = null;
                }

                // Reject stale quotes, including a changed discount.
                if (data.getSubtotal() == null ||
                    subtotal.compareTo(data.getSubtotal()) != 0 ||
                    data.getDiscountAmount() == null ||
                    discount.compareTo(data.getDiscountAmount()) != 0 ||
                    data.getPayableAmount() == null ||
                    finalAmount.compareTo(data.getPayableAmount()) != 0) {
                    throw new IllegalArgumentException(
                        "Payment amount changed. Please review checkout again."
                    );
                }

                Integer orderId = null;
                Order order = null;
                // STEP 4: Create order only on success
                if (simulateSuccess) {
                    try (PreparedStatement ps =
                            con.prepareStatement(
                                orderSQL,
                                Statement.RETURN_GENERATED_KEYS
                            )) {
                        ps.setInt(1, data.getUserId());
                        ps.setInt(2, restaurantId);
                        ps.setBigDecimal(3, finalAmount);
                        ps.setString(4, "PENDING");
                        ps.setString(5, "ONLINE");
                        ps.setString(
                            6, data.getReceiverName()
                        );
                        ps.setString(
                            7, data.getPhoneNumber()
                        );
                        ps.setString(
                            8, data.getDeliveryAddress()
                        );
                        ps.setString(
                            9, data.getLandmark()
                        );
                        ps.setString(
                            10, data.getAddressType()
                        );
                        ps.setBigDecimal(11, subtotal);
                        ps.setBigDecimal(12, discount);
                        ps.setString(13, couponCode);
                        if (ps.executeUpdate() != 1) {
                            throw new SQLException(
                                "Order creation failed."
                            );
                        }
                        try (ResultSet rs =
                                ps.getGeneratedKeys()) {
                            if (!rs.next()) {
                                throw new SQLException(
                                    "Order ID generation failed."
                                );
                            }
                            orderId = rs.getInt(1);
                        }
                    }
                    // STEP 5: Insert ordered food items
                    try (PreparedStatement ps =
                            con.prepareStatement(itemSQL)) {
                        for (OrderItem item : orderItems) {
                            ps.setInt(1, orderId);
                            ps.setInt(
                                2, item.getMenuId()
                            );
                            ps.setInt(
                                3, item.getQuantity()
                            );
                            ps.setBigDecimal(
                                4, item.getItemTotal()
                            );
                            if (ps.executeUpdate() != 1) {
                                throw new SQLException(
                                    "Order item creation failed."
                                );
                            }
                        }
                    }
                    order = new Order(
                        data.getUserId(),
                        restaurantId,
                        finalAmount,
                        "PENDING",
                        "ONLINE"
                    );
                    order.setOrderId(orderId);
                    order.setReceiverName(
                        data.getReceiverName()
                    );
                    order.setPhoneNumber(
                        data.getPhoneNumber()
                    );
                    order.setDeliveryAddress(
                        data.getDeliveryAddress()
                    );
                    order.setLandmark(
                        data.getLandmark()
                    );
                    order.setAddressType(
                        data.getAddressType()
                    );
                    
                 // Set coupon information for online orders

                    order.setSubtotal(subtotal);

                    order.setDiscountAmount(discount);

                    order.setCouponCode(couponCode);
                }
                // Consume a coupon only for a successful order.
                if (simulateSuccess && validatedCoupon != null) {
                    couponDAO.recordUsage(
                        con, validatedCoupon.getCoupon().getCouponId(),
                        data.getUserId(), orderId, discount
                    );
                }
                // STEP 6: Save payment transaction
                String status = simulateSuccess
                    ? "SUCCESS" : "FAILED";
                String failureReason = simulateSuccess
                    ? null : "Simulated payment failure";
                int paymentId;
                try (PreparedStatement ps =
                        con.prepareStatement(
                            paymentSQL,
                            Statement.RETURN_GENERATED_KEYS
                        )) {
                    if (orderId == null) {
                        ps.setNull(1, Types.INTEGER);
                    } else {
                        ps.setInt(1, orderId);
                    }
                    ps.setInt(2, data.getUserId());
                    ps.setString(3, transactionId);
                    ps.setString(
                        4, data.getCheckoutToken()
                    );
                    ps.setString(5, attemptToken);
                    ps.setString(
                        6,
                        simulateSuccess
                            ? data.getCheckoutToken()
                            : null
                    );
                    ps.setBigDecimal(7, finalAmount);
                    ps.setString(8, paymentMethod);
                    ps.setString(9, status);
                    ps.setString(10, failureReason);
                    if (ps.executeUpdate() != 1) {
                        throw new SQLException(
                            "Payment record creation failed."
                        );
                    }
                    try (ResultSet rs =
                            ps.getGeneratedKeys()) {
                        if (!rs.next()) {
                            throw new SQLException(
                                "Payment ID generation failed."
                            );
                        }
                        paymentId = rs.getInt(1);
                    }
                }
                // STEP 7: Prepare response
                Payment payment = new Payment();
                payment.setPaymentId(paymentId);
                payment.setOrderId(orderId);
                payment.setUserId(data.getUserId());
                payment.setTransactionId(transactionId);
                payment.setAmount(finalAmount);
                payment.setPaymentMethod(paymentMethod);
                payment.setPaymentStatus(status);
                payment.setFailureReason(failureReason);
                payment.setPaymentDate(
                    new Timestamp(
                        System.currentTimeMillis()
                    )
                );
                // STEP 8: Commit all changes together
                con.commit();
                return new PaymentResult(
                    payment,
                    order
                );
            } catch (SQLException | RuntimeException e) {
                try {
                    con.rollback();
                } catch (SQLException rollbackError) {
                    e.addSuppressed(rollbackError);
                }
                throw e;
            }
        }
    }
    // GET CUSTOMER PAYMENT HISTORY
    @Override
    public List<Payment> getPaymentsByUserId(
            int userId) throws SQLException {
        List<Payment> payments = new ArrayList<>();
        String sql =
            "SELECT * FROM mock_payment " +
            "WHERE UserID = ? " +
            "ORDER BY PaymentDate DESC, PaymentID DESC";
        try (Connection con = getConnection();
             PreparedStatement ps =
                 con.prepareStatement(sql)) {
            ps.setInt(1, userId);
            try (ResultSet rs = ps.executeQuery()) {
                while (rs.next()) {
                    payments.add(mapPayment(rs));
                }
            }
        }
        return payments;
    }
    // GET PAYMENT FOR A PARTICULAR ORDER
    @Override
    public Payment getSuccessfulPayment(
            int orderId,
            int userId) throws SQLException {
        String sql =
            "SELECT * FROM mock_payment " +
            "WHERE OrderID = ? AND UserID = ? " +
            "AND PaymentStatus = 'SUCCESS'";
        try (Connection con = getConnection();
             PreparedStatement ps =
                 con.prepareStatement(sql)) {
            ps.setInt(1, orderId);
            ps.setInt(2, userId);
            try (ResultSet rs = ps.executeQuery()) {
                if (rs.next()) {
                    return mapPayment(rs);
                }
            }
        }
        return null;
    }
    // RESULTSET TO PAYMENT OBJECT
    private Payment mapPayment(ResultSet rs)
            throws SQLException {
        Payment payment = new Payment();
        payment.setPaymentId(
            rs.getInt("PaymentID")
        );
        int orderId = rs.getInt("OrderID");
        payment.setOrderId(
            rs.wasNull() ? null : orderId
        );
        payment.setUserId(
            rs.getInt("UserID")
        );
        payment.setTransactionId(
            rs.getString("TransactionID")
        );
        payment.setAmount(
            rs.getBigDecimal("Amount")
        );
        payment.setPaymentMethod(
            rs.getString("PaymentMethod")
        );
        payment.setPaymentStatus(
            rs.getString("PaymentStatus")
        );
        payment.setPaymentDate(
            rs.getTimestamp("PaymentDate")
        );
        payment.setFailureReason(
            rs.getString("FailureReason")
        );
        return payment;
    }
}
