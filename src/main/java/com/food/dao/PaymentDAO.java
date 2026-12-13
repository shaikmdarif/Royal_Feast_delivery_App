package com.food.dao;

import java.sql.SQLException;
import java.util.List;

import com.food.model.Payment;
import com.food.model.PaymentRequest;
import com.food.model.PaymentResult;

public interface PaymentDAO {

    PaymentResult processPayment(
        PaymentRequest paymentRequest,
        String paymentMethod,
        String attemptToken,
        boolean simulateSuccess
    ) throws SQLException;

    List<Payment> getPaymentsByUserId(
        int userId
    ) throws SQLException;

    Payment getSuccessfulPayment(
        int orderId,
        int userId
    ) throws SQLException;
}