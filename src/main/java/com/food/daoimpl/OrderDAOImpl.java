package com.food.daoimpl;
import java.sql.*;
import java.math.BigDecimal;
import java.util.*;
import com.food.dao.OrderDAO;
import com.food.model.Order;
import com.food.model.OrderItem;
import com.food.util.DBConnection;
import com.food.dao.CouponDAO;
import com.food.model.CouponResult;
import com.food.model.OrderHistory;
import com.food.model.OrderHistoryItem;
public class OrderDAOImpl implements OrderDAO {
    @Override
    public Order placeOrder(
            int userId,
            Map<Integer, Integer> cart,
            BigDecimal expectedTotal,
            String paymentMethod,
            String receiverName,
            String phoneNumber,
            String deliveryAddress,
            String landmark,
            String addressType) throws SQLException {
        // Preserve the original method for existing COD callers.
        return placeOrder(userId, cart, expectedTotal, paymentMethod,
                receiverName, phoneNumber, deliveryAddress, landmark,
                addressType, null, expectedTotal);
    }
    // Coupon-aware overload. Both amounts must come from server-side checkout.
    public Order placeOrder(
            int userId, Map<Integer, Integer> cart,
            BigDecimal expectedTotal, String paymentMethod,
            String receiverName, String phoneNumber, String deliveryAddress,
            String landmark, String addressType, String couponCode,
            BigDecimal expectedPayableAmount) throws SQLException {
        // STEP 1: Validate cart
        if (cart == null || cart.isEmpty()) {
            throw new IllegalArgumentException(
                "Cart is empty."
            );
        }
        // STEP 2: Validate payment method
        if (!"COD".equals(paymentMethod)) {
            throw new IllegalArgumentException(
                "Only Cash on Delivery is currently available."
            );
        }
        // STEP 3: Normalize delivery details
        receiverName = receiverName == null
                ? "" : receiverName.trim();
        phoneNumber = phoneNumber == null
                ? "" : phoneNumber.trim();
        deliveryAddress = deliveryAddress == null
                ? "" : deliveryAddress.trim();
        landmark = landmark == null
                ? "" : landmark.trim();
        addressType = addressType == null
                ? "" : addressType.trim();
        // STEP 4: Validate receiver name
        if (receiverName.isEmpty() ||
                receiverName.length() > 100) {
            throw new IllegalArgumentException(
                "Please enter a valid receiver name."
            );
        }
        // Validate Indian mobile number
        if (!phoneNumber.matches(
                "(\\+91)?[6-9][0-9]{9}")) {
            throw new IllegalArgumentException(
                "Please enter a valid mobile number."
            );
        }
        // Validate delivery address
        if (deliveryAddress.isEmpty() ||
                deliveryAddress.length() > 2000) {
            throw new IllegalArgumentException(
                "Please enter a valid delivery address."
            );
        }
        // Validate landmark
        if (landmark.length() > 150) {
            throw new IllegalArgumentException(
                "Landmark is too long."
            );
        }
        // Validate address type
        if (!"Home".equals(addressType) &&
            !"Work".equals(addressType) &&
            !"Other".equals(addressType)) {
            throw new IllegalArgumentException(
                "Please select a valid address type."
            );
        }
        // STEP 5: SQL queries
        String menuSQL =
            "SELECT m.RestaurantID, m.Price " +
            "FROM Menu m " +
            "INNER JOIN Restaurant r " +
            "ON m.RestaurantID = r.RestaurantID " +
            "WHERE m.MenuID = ? " +
            "AND m.IsAvailable = 1 " +
            "AND r.IsActive = 1 FOR UPDATE";
        String orderSQL =
            "INSERT INTO OrderTable " +
            "(UserID, RestaurantID, TotalAmount, " +
            "Status, PaymentMethod, ReceiverName, " +
            "PhoneNumber, DeliveryAddress, Landmark, " +
            "AddressType, Subtotal, DiscountAmount, CouponCode) " +
            "VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?)";
        String itemSQL =
            "INSERT INTO OrderItem " +
            "(OrderID, MenuID, Quantity, ItemTotal) " +
            "VALUES (?, ?, ?, ?)";
        // STEP 6: Database connection
        try (Connection con = DBConnection.getConnection()) {
            if (con == null) {
                throw new SQLException(
                    "Database connection failed."
                );
            }
            con.setAutoCommit(false);
            try {
                // Serialize checkout attempts for the same customer.
               try (PreparedStatement lock = con.prepareStatement(
                       "SELECT UserID FROM `user` WHERE UserID = ? AND Role = 'CUSTOMER' FOR UPDATE")) {
                   lock.setInt(1, userId);
                   try (ResultSet rs = lock.executeQuery()) {
                       if (!rs.next()) throw new SQLException("Customer not found.");
                   }
               }
               BigDecimal total = BigDecimal.ZERO;
                int restaurantId = -1;
                List<OrderItem> orderItems =
                    new ArrayList<>();
                // STEP 7: Validate cart items and prices
                try (PreparedStatement ps =
                         con.prepareStatement(menuSQL)) {
                    for (Map.Entry<Integer, Integer> entry :
                            new TreeMap<>(cart).entrySet()) {
                        int menuId = entry.getKey();
                        int quantity = entry.getValue();
                        if (quantity < 1 || quantity > 99) {
                            throw new IllegalArgumentException(
                                "Invalid quantity."
                            );
                        }
                        ps.setInt(1, menuId);
                        try (ResultSet rs = ps.executeQuery()) {
                            if (!rs.next()) {
                                throw new IllegalArgumentException(
                                    "A food item is unavailable."
                                );
                            }
                            int currentRestaurant =
                                rs.getInt("RestaurantID");
                            if (restaurantId == -1) {
                                restaurantId = currentRestaurant;
                            } else if (
                                restaurantId != currentRestaurant) {
                                throw new IllegalArgumentException(
                                    "Order from one restaurant only."
                                );
                            }
                            BigDecimal price =
                                rs.getBigDecimal("Price");
                            BigDecimal itemTotal =
                                price.multiply(
                                    BigDecimal.valueOf(quantity)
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
                // STEP 8: Check whether prices have changed
                if (expectedTotal == null ||
                    total.compareTo(expectedTotal) != 0) {
                    throw new IllegalArgumentException(
                        "Food prices have changed. " +
                        "Please review your cart again."
                    );
                }
             // ==========================================
             // COUPON VALIDATION AND DISCOUNT CALCULATION
             // ==========================================
             CouponDAO couponDAO = new CouponDAOImpl();
             CouponResult validatedCoupon = null;
             BigDecimal discount = new BigDecimal("0.00");
             BigDecimal subtotal = total;
            BigDecimal finalAmount = subtotal;
             if (couponCode != null &&
                 !couponCode.trim().isEmpty()) {
                 validatedCoupon = couponDAO.validateForOrder(
                     con,
                     userId,
                     couponCode.trim(),
                     subtotal
                 );
                 if (validatedCoupon == null ||
                     !validatedCoupon.isValid()) {
                     throw new SQLException(
                         "Coupon is invalid or no longer available."
                     );
                 }
                 discount = validatedCoupon.getDiscount();
                 finalAmount = validatedCoupon.getFinalAmount();
                 if (discount == null ||
                     finalAmount == null ||
                     discount.signum() < 0 ||
                     finalAmount.signum() < 0 ||
                     subtotal.subtract(discount)
                             .compareTo(finalAmount) != 0) {
                     throw new SQLException(
                         "Invalid coupon discount calculation."
                     );
                 }
             }
                // Reject stale checkout before writing any order.
               if (expectedPayableAmount == null ||
                   finalAmount.compareTo(expectedPayableAmount) != 0) {
                   throw new IllegalArgumentException(
                       "Payable amount changed. Please review checkout again.");
               }
               // STEP 9: Insert order and delivery details
                int orderId;
                try (PreparedStatement ps =
                         con.prepareStatement(
                             orderSQL,
                             Statement.RETURN_GENERATED_KEYS)) {
                    ps.setInt(1, userId);
                    ps.setInt(2, restaurantId);
                    ps.setBigDecimal(3, finalAmount);
                    ps.setString(4, "PENDING");
                    ps.setString(5, paymentMethod);
                    ps.setString(6, receiverName);
                    ps.setString(7, phoneNumber);
                    ps.setString(8, deliveryAddress);
                    ps.setString(9, landmark);
                    ps.setString(10, addressType);
                   ps.setBigDecimal(11, subtotal);
                   ps.setBigDecimal(12, discount);
                   ps.setString(13, validatedCoupon == null ? null : couponCode.trim());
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
                // STEP 10: Insert all order items
                try (PreparedStatement ps =
                         con.prepareStatement(itemSQL)) {
                    for (OrderItem item : orderItems) {
                        ps.setInt(1, orderId);
                        ps.setInt(2, item.getMenuId());
                        ps.setInt(3, item.getQuantity());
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
                // STEP 11: Create Order object
                Order order = new Order(
                    userId,
                    restaurantId,
                    finalAmount,
                    "PENDING",
                    paymentMethod
                );
                order.setOrderId(orderId);
                order.setReceiverName(receiverName);
                order.setPhoneNumber(phoneNumber);
                order.setDeliveryAddress(deliveryAddress);
                order.setLandmark(landmark);
                order.setAddressType(addressType);
                
             // Save coupon details in the Order object

                order.setSubtotal(subtotal);

                order.setDiscountAmount(discount);

                order.setCouponCode(couponCode);
                // Record coupon usage on the same connection, before commit.
               if (validatedCoupon != null) {
                   couponDAO.recordUsage(con,
                       validatedCoupon.getCoupon().getCouponId(),
                       userId, orderId, discount);
               }
               // STEP 12: Commit transaction
                con.commit();
                return order;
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
    @Override
    public String getOrderStatus(int orderId, int userId)
            throws SQLException {
        String sql = "SELECT Status FROM ordertable "
                   + "WHERE OrderID = ? AND UserID = ?";
        try (Connection con = DBConnection.getConnection()) {
            if (con == null) {
                throw new SQLException("Database connection failed.");
            }
            try (PreparedStatement ps = con.prepareStatement(sql)) {
                ps.setInt(1, orderId);
                ps.setInt(2, userId);
                try (ResultSet rs = ps.executeQuery()) {
                    if (rs.next()) {
                        return rs.getString("Status");
                    }
                }
            }
        }
        return null;
    }
 // ==========================================
 // ORDER HISTORY SQL
 // ==========================================
    private static final String ORDER_HISTORY_SQL =

    	    "SELECT o.OrderID, o.UserID, " +
    	    "o.RestaurantID, o.OrderDate, " +
    	    "o.TotalAmount, o.Status, " +

    	    // Coupon details
    	    "o.Subtotal, o.DiscountAmount, o.CouponCode, " +

    	    "o.PaymentMethod, o.ReceiverName, " +
    	    "o.PhoneNumber, o.DeliveryAddress, " +
    	    "o.Landmark, o.AddressType, " +
    	    "r.Name AS RestaurantName, " +
    	    "oi.OrderItemID, oi.MenuID, " +
    	    "oi.Quantity, oi.ItemTotal, " +
    	    "m.ItemName, m.ImagePath " +
    	    "FROM ordertable o " +
    	    "INNER JOIN restaurant r " +
    	    "ON o.RestaurantID = r.RestaurantID " +
    	    "LEFT JOIN orderitem oi " +
    	    "ON o.OrderID = oi.OrderID " +
    	    "LEFT JOIN menu m " +
    	    "ON oi.MenuID = m.MenuID ";
 // ==========================================
 // GET ALL CUSTOMER ORDERS
 // ==========================================
 @Override
 public List<OrderHistory> getOrdersByUserId(
         int userId) throws SQLException {
     String sql = ORDER_HISTORY_SQL +
         "WHERE o.UserID = ? " +
         "ORDER BY o.OrderDate DESC, " +
         "o.OrderID DESC, oi.OrderItemID ASC";
     return fetchOrderHistory(sql, userId, null);
 }
 // ==========================================
 // GET SPECIFIC CUSTOMER ORDER
 // ==========================================
 @Override
 public OrderHistory getOrderById(
         int orderId,
         int userId) throws SQLException {
     String sql = ORDER_HISTORY_SQL +
         "WHERE o.UserID = ? " +
         "AND o.OrderID = ? " +
         "ORDER BY oi.OrderItemID ASC";
     List<OrderHistory> orders =
         fetchOrderHistory(sql, userId, orderId);
     return orders.isEmpty()
         ? null
         : orders.get(0);
 }
 // ==========================================
 // COMMON ORDER HISTORY METHOD
 // ==========================================
 private List<OrderHistory> fetchOrderHistory(
         String sql,
         int userId,
         Integer orderId) throws SQLException {
     Map<Integer, OrderHistory> orderMap =
         new LinkedHashMap<>();
     try (Connection con =
             DBConnection.getConnection()) {
         if (con == null) {
             throw new SQLException(
                 "Database connection failed."
             );
         }
         try (PreparedStatement ps =
                 con.prepareStatement(sql)) {
             ps.setInt(1, userId);
             if (orderId != null) {
                 ps.setInt(2, orderId);
             }
             try (ResultSet rs = ps.executeQuery()) {
                 while (rs.next()) {
                     int currentOrderId =
                         rs.getInt("OrderID");
                     OrderHistory history =
                         orderMap.get(currentOrderId);
                     // Create order only once
                     if (history == null) {
                         Order order = new Order();
                         order.setOrderId(
                             currentOrderId
                         );
                         order.setUserId(
                             rs.getInt("UserID")
                         );
                         order.setRestaurantId(
                             rs.getInt("RestaurantID")
                         );
                         order.setOrderDate(
                             rs.getTimestamp("OrderDate")
                         );
                         order.setTotalAmount(
                             rs.getBigDecimal("TotalAmount")
                         );
                         
                      // Retrieve original subtotal

                         BigDecimal savedSubtotal =
                             rs.getBigDecimal("Subtotal");

                         order.setSubtotal(
                             savedSubtotal != null
                                 ? savedSubtotal
                                 : order.getTotalAmount()
                         );


                         // Retrieve coupon discount

                         BigDecimal savedDiscount =
                             rs.getBigDecimal("DiscountAmount");

                         order.setDiscountAmount(
                             savedDiscount != null
                                 ? savedDiscount
                                 : BigDecimal.ZERO
                         );


                         // Retrieve applied coupon code

                         order.setCouponCode(
                             rs.getString("CouponCode")
                         );
                         order.setStatus(
                             rs.getString("Status")
                         );
                         order.setPaymentMethod(
                             rs.getString("PaymentMethod")
                         );
                         order.setReceiverName(
                             rs.getString("ReceiverName")
                         );
                         order.setPhoneNumber(
                             rs.getString("PhoneNumber")
                         );
                         order.setDeliveryAddress(
                             rs.getString("DeliveryAddress")
                         );
                         order.setLandmark(
                             rs.getString("Landmark")
                         );
                         order.setAddressType(
                             rs.getString("AddressType")
                         );
                         history = new OrderHistory(
                             order,
                             rs.getString(
                                 "RestaurantName"
                             )
                         );
                         orderMap.put(
                             currentOrderId,
                             history
                         );
                     }
                     // Add individual food items
                     if (rs.getObject("OrderItemID")
                             != null) {
                         OrderHistoryItem item =
                             new OrderHistoryItem();
                         item.setMenuId(
                             rs.getInt("MenuID")
                         );
                         item.setItemName(
                             rs.getString("ItemName")
                         );
                         item.setImagePath(
                             rs.getString("ImagePath")
                         );
                         item.setQuantity(
                             rs.getInt("Quantity")
                         );
                         item.setItemTotal(
                             rs.getBigDecimal("ItemTotal")
                         );
                         history.addItem(item);
                     }
                 }
             }
         }
     }
     return new ArrayList<>(orderMap.values());
 }
}