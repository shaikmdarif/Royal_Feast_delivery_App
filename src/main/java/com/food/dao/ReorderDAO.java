package com.food.dao;

import java.sql.SQLException;
import java.util.Map;

import com.food.model.ReorderDetails;

public interface ReorderDAO {

    // Retrieve previous order and current food details

    ReorderDetails getReorderDetails(
        int orderId,
        int userId
    ) throws SQLException;

    // Check existing cart compatibility

    boolean isCartCompatible(
        Map<Integer, Integer> cart,
        int restaurantId
    ) throws SQLException;
}