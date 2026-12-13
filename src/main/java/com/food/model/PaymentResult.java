package com.food.model;

public class PaymentResult {

    private final Payment payment;
    private final Order order;

    public PaymentResult(
            Payment payment,
            Order order) {

        this.payment = payment;
        this.order = order;
    }

    public Payment getPayment() {
        return payment;
    }

    public Order getOrder() {
        return order;
    }

    public boolean isSuccessful() {

        return payment != null &&
            "SUCCESS".equals(
                payment.getPaymentStatus()
            );
    }
}