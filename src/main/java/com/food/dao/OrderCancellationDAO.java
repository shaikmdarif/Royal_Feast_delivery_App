package com.food.dao;

import java.sql.SQLException;
import com.food.model.Order;

public interface OrderCancellationDAO {

    // Retrieve an order belonging to the customer
    Order getOrderForCancellation(
            int orderId, int userId)
            throws SQLException;

    // Cancel an eligible order
    boolean cancelOrder(
            int orderId, int userId)
            throws SQLException;
}