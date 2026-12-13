package com.food.model;

import java.math.BigDecimal;

public class CouponResult {

    private final boolean valid;
    private final String message;
    private final Coupon coupon;

    private final BigDecimal subtotal;
    private final BigDecimal discount;
    private final BigDecimal finalAmount;

    public CouponResult(
            boolean valid,
            String message,
            Coupon coupon,
            BigDecimal subtotal,
            BigDecimal discount,
            BigDecimal finalAmount) {

        this.valid = valid;
        this.message = message;
        this.coupon = coupon;
        this.subtotal = subtotal;
        this.discount = discount;
        this.finalAmount = finalAmount;
    }

    public boolean isValid() {
        return valid;
    }

    public String getMessage() {
        return message;
    }

    public Coupon getCoupon() {
        return coupon;
    }

    public BigDecimal getSubtotal() {
        return subtotal;
    }

    public BigDecimal getDiscount() {
        return discount;
    }

    public BigDecimal getFinalAmount() {
        return finalAmount;
    }

    public static CouponResult invalid(
            String message,
            BigDecimal subtotal) {

        return new CouponResult(
            false,
            message,
            null,
            subtotal,
            new BigDecimal("0.00"),
            subtotal
        );
    }
}