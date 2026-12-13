package com.food.dao;

import java.math.BigDecimal;
import java.sql.SQLException;
import java.util.Map;

import com.food.model.Order;

import java.util.List;
import com.food.model.OrderHistory;

public interface OrderDAO {

    Order placeOrder(
        int userId,
        Map<Integer, Integer> cart,
        BigDecimal expectedTotal,
        String paymentMethod,
        String receiverName,
        String phoneNumber,
        String deliveryAddress,
        String landmark,
        String addressType
    ) throws SQLException;
    String getOrderStatus(int orderId, int userId)
            throws SQLException;
    
    Order placeOrder(
    	    int userId,
    	    Map<Integer, Integer> cart,
    	    BigDecimal expectedTotal,
    	    String paymentMethod,
    	    String receiverName,
    	    String phoneNumber,
    	    String deliveryAddress,
    	    String landmark,
    	    String addressType,
    	    String couponCode,
    	    BigDecimal expectedPayableAmount
    	) throws SQLException;
    
 // Retrieve all orders belonging to a customer

    List<OrderHistory> getOrdersByUserId(int userId)
            throws SQLException;


    // Retrieve a specific order belonging to a customer

    OrderHistory getOrderById(int orderId, int userId)
            throws SQLException;

}