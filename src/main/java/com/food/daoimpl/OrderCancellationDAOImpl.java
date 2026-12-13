package com.food.daoimpl;

import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;

import com.food.dao.OrderCancellationDAO;
import com.food.model.Order;
import com.food.util.DBConnection;

public class OrderCancellationDAOImpl
        implements OrderCancellationDAO {

    private static final String GET_ORDER =
        "SELECT OrderID, UserID, Status, " +
        "TotalAmount, PaymentMethod " +
        "FROM ordertable " +
        "WHERE OrderID = ? AND UserID = ?";

    private static final String CANCEL_ORDER =
        "UPDATE ordertable " +
        "SET Status = 'CANCELLED' " +
        "WHERE OrderID = ? AND UserID = ? " +
        "AND Status IN ('PENDING', 'CONFIRMED')";


    @Override
    public Order getOrderForCancellation(
            int orderId, int userId)
            throws SQLException {

        try (Connection con =
                DBConnection.getConnection()) {

            if (con == null) {
                throw new SQLException(
                    "Database connection failed.");
            }

            try (PreparedStatement ps =
                    con.prepareStatement(GET_ORDER)) {

                ps.setInt(1, orderId);
                ps.setInt(2, userId);

                try (ResultSet rs = ps.executeQuery()) {

                    if (rs.next()) {

                        Order order = new Order();

                        order.setOrderId(
                            rs.getInt("OrderID"));

                        order.setUserId(
                            rs.getInt("UserID"));

                        order.setStatus(
                            rs.getString("Status"));

                        order.setTotalAmount(
                            rs.getBigDecimal("TotalAmount"));

                        order.setPaymentMethod(
                            rs.getString("PaymentMethod"));

                        return order;
                    }
                }
            }
        }

        return null;
    }


    @Override
    public boolean cancelOrder(
            int orderId, int userId)
            throws SQLException {

        try (Connection con =
                DBConnection.getConnection()) {

            if (con == null) {
                throw new SQLException(
                    "Database connection failed.");
            }

            try (PreparedStatement ps =
                    con.prepareStatement(CANCEL_ORDER)) {

                ps.setInt(1, orderId);
                ps.setInt(2, userId);

                int rowsAffected = ps.executeUpdate();

                return rowsAffected == 1;
            }
        }
    }
}