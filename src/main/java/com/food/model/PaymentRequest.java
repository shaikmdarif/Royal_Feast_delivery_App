package com.food.model;

import java.math.BigDecimal;
import java.util.Map;
import java.util.LinkedHashMap;
import java.util.Collections;

public class PaymentRequest {

    // ==========================================
    // CUSTOMER AND CART INFORMATION
    // ==========================================

    private final int userId;

    private final Map<Integer, Integer> cart;

    private final BigDecimal total;

    private final String checkoutToken;


    // ==========================================
    // DELIVERY INFORMATION
    // ==========================================

    private final String receiverName;

    private final String phoneNumber;

    private final String deliveryAddress;

    private final String landmark;

    private final String addressType;


    // ==========================================
    // COUPON AND DISCOUNT INFORMATION
    // ==========================================

    private String couponCode;

    private BigDecimal subtotal;

    private BigDecimal discountAmount;

    private BigDecimal payableAmount;


    // ==========================================
    // CONSTRUCTOR
    // ==========================================

    public PaymentRequest(
            int userId,
            Map<Integer, Integer> cart,
            BigDecimal total,
            String checkoutToken,
            String receiverName,
            String phoneNumber,
            String deliveryAddress,
            String landmark,
            String addressType) {

        this.userId = userId;

        // Create an immutable cart snapshot

        this.cart = Collections.unmodifiableMap(
            new LinkedHashMap<>(cart)
        );

        this.total = total;

        this.checkoutToken = checkoutToken;

        this.receiverName = receiverName;

        this.phoneNumber = phoneNumber;

        this.deliveryAddress = deliveryAddress;

        this.landmark = landmark;

        this.addressType = addressType;


        // ======================================
        // DEFAULT COUPON VALUES
        // ======================================

        this.couponCode = null;

        this.subtotal = total;

        this.discountAmount = new BigDecimal("0.00");

        this.payableAmount = total;
    }


    // ==========================================
    // CUSTOMER AND CART GETTERS
    // ==========================================

    public int getUserId() {

        return userId;
    }


    public Map<Integer, Integer> getCart() {

        return cart;
    }


    public BigDecimal getTotal() {

        return total;
    }


    public String getCheckoutToken() {

        return checkoutToken;
    }


    // ==========================================
    // DELIVERY INFORMATION GETTERS
    // ==========================================

    public String getReceiverName() {

        return receiverName;
    }


    public String getPhoneNumber() {

        return phoneNumber;
    }


    public String getDeliveryAddress() {

        return deliveryAddress;
    }


    public String getLandmark() {

        return landmark;
    }


    public String getAddressType() {

        return addressType;
    }


    // ==========================================
    // COUPON CODE GETTER AND SETTER
    // ==========================================

    public String getCouponCode() {

        return couponCode;
    }


    public void setCouponCode(String couponCode) {

        this.couponCode = couponCode;
    }


    // ==========================================
    // SUBTOTAL GETTER AND SETTER
    // ==========================================

    public BigDecimal getSubtotal() {

        return subtotal;
    }


    public void setSubtotal(BigDecimal subtotal) {

        this.subtotal = subtotal;
    }


    // ==========================================
    // DISCOUNT AMOUNT GETTER AND SETTER
    // ==========================================

    public BigDecimal getDiscountAmount() {

        return discountAmount;
    }


    public void setDiscountAmount(
            BigDecimal discountAmount) {

        this.discountAmount = discountAmount;
    }


    // ==========================================
    // PAYABLE AMOUNT GETTER AND SETTER
    // ==========================================

    public BigDecimal getPayableAmount() {

        return payableAmount;
    }


    public void setPayableAmount(
            BigDecimal payableAmount) {

        this.payableAmount = payableAmount;
    }


    // ==========================================
    // CHECK WHETHER COUPON IS APPLIED
    // ==========================================

    public boolean hasCoupon() {

        return couponCode != null &&
               !couponCode.trim().isEmpty();
    }


    // ==========================================
    // CHECK WHETHER DISCOUNT IS AVAILABLE
    // ==========================================

    public boolean hasDiscount() {

        return discountAmount != null &&
               discountAmount.signum() > 0;
    }

}