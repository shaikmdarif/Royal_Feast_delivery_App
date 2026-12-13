package com.food.daoimpl;

import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;

import java.math.BigDecimal;
import java.util.Map;

import com.food.dao.ReorderDAO;
import com.food.model.ReorderDetails;
import com.food.model.ReorderItem;
import com.food.util.DBConnection;

public class ReorderDAOImpl implements ReorderDAO {

    // ==========================================
    // 1. GET REORDER DETAILS
    // ==========================================

    @Override
    public ReorderDetails getReorderDetails(
            int orderId,
            int userId) throws SQLException {

        String sql =

            "SELECT o.OrderID, o.UserID, " +

            "o.RestaurantID, o.Status, " +

            "o.TotalAmount, " +

            "r.Name AS RestaurantName, " +

            "r.IsActive, " +

            "oi.OrderItemID, oi.MenuID, " +

            "oi.Quantity, oi.ItemTotal, " +

            "m.ItemName, m.Price, " +

            "m.IsAvailable, m.ImagePath, " +

            "m.RestaurantID AS MenuRestaurantID " +

            "FROM ordertable o " +

            "INNER JOIN restaurant r " +

            "ON o.RestaurantID = r.RestaurantID " +

            "LEFT JOIN orderitem oi " +

            "ON o.OrderID = oi.OrderID " +

            "LEFT JOIN menu m " +

            "ON oi.MenuID = m.MenuID " +

            "WHERE o.OrderID = ? " +

            "AND o.UserID = ? " +

            "ORDER BY oi.OrderItemID";

        try (Connection con =
                 DBConnection.getConnection()) {

            if (con == null) {

                throw new SQLException(
                    "Database connection failed."
                );
            }

            try (PreparedStatement ps =
                     con.prepareStatement(sql)) {

                ps.setInt(1, orderId);
                ps.setInt(2, userId);

                try (ResultSet rs =
                         ps.executeQuery()) {

                    ReorderDetails details = null;

                    while (rs.next()) {

                        // Create order object only once

                        if (details == null) {

                            details =
                                new ReorderDetails();

                            details.setOrderId(
                                rs.getInt("OrderID")
                            );

                            details.setUserId(
                                rs.getInt("UserID")
                            );

                            details.setRestaurantId(
                                rs.getInt("RestaurantID")
                            );

                            details.setRestaurantName(
                                rs.getString(
                                    "RestaurantName"
                                )
                            );

                            details.setStatus(
                                rs.getString("Status")
                            );

                            details.setRestaurantActive(
                                rs.getBoolean("IsActive")
                            );

                            details.setPreviousTotal(
                                rs.getBigDecimal(
                                    "TotalAmount"
                                )
                            );
                        }

                        // Handle orders without items

                        if (rs.getObject(
                                "OrderItemID") == null) {

                            continue;
                        }

                        ReorderItem item =
                            new ReorderItem();

                        item.setMenuId(
                            rs.getInt("MenuID")
                        );

                        String itemName =
                            rs.getString("ItemName");

                        item.setItemName(
                            itemName == null
                                ? "Unavailable food item"
                                : itemName
                        );

                        item.setQuantity(
                            rs.getInt("Quantity")
                        );

                        item.setPreviousItemTotal(
                            rs.getBigDecimal("ItemTotal")
                        );

                        BigDecimal price =
                            rs.getBigDecimal("Price");

                        item.setCurrentPrice(
                            price == null
                                ? BigDecimal.ZERO
                                : price
                        );

                        boolean available =

                            price != null &&

                            price.signum() >= 0 &&

                            rs.getBoolean("IsAvailable") &&

                            rs.getInt("MenuRestaurantID")
                                == details.getRestaurantId();

                        item.setAvailable(available);

                        item.setImagePath(
                            rs.getString("ImagePath")
                        );

                        details.addItem(item);
                    }

                    return details;
                }
            }
        }
    }

    // ==========================================
    // 2. CHECK EXISTING CART COMPATIBILITY
    // ==========================================

    @Override
    public boolean isCartCompatible(
            Map<Integer, Integer> cart,
            int restaurantId) throws SQLException {

        if (cart == null || cart.isEmpty()) {
            return true;
        }

        String sql =

            "SELECT m.RestaurantID " +

            "FROM menu m " +

            "INNER JOIN restaurant r " +

            "ON m.RestaurantID = r.RestaurantID " +

            "WHERE m.MenuID = ? " +

            "AND m.IsAvailable = 1 " +

            "AND r.IsActive = 1";

        try (Connection con =
                 DBConnection.getConnection()) {

            if (con == null) {

                throw new SQLException(
                    "Database connection failed."
                );
            }

            try (PreparedStatement ps =
                     con.prepareStatement(sql)) {

                for (Map.Entry<Integer, Integer> entry :
                        cart.entrySet()) {

                    if (entry.getValue() == null ||
                        entry.getValue() < 1 ||
                        entry.getValue() > 99) {

                        return false;
                    }

                    ps.setInt(1, entry.getKey());

                    try (ResultSet rs =
                             ps.executeQuery()) {

                        if (!rs.next()) {
                            return false;
                        }

                        if (rs.getInt("RestaurantID")
                                != restaurantId) {

                            return false;
                        }
                    }
                }

                return true;
            }
        }
    }
}