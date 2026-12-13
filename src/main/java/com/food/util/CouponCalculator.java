package com.food.util;

import java.math.BigDecimal;
import java.math.RoundingMode;

import com.food.model.Coupon;

public final class CouponCalculator {

    private CouponCalculator() {
    }

    public static BigDecimal calculateDiscount(
            Coupon coupon,
            BigDecimal subtotal) {

        BigDecimal discount;

        if ("PERCENTAGE".equals(
                coupon.getDiscountType())) {

            discount = subtotal
                .multiply(coupon.getDiscountValue())
                .divide(
                    new BigDecimal("100"),
                    2,
                    RoundingMode.HALF_UP
                );

        } else {

            discount = coupon.getDiscountValue();
        }

        discount = discount.min(
            coupon.getMaximumDiscount()
        );

        discount = discount.min(subtotal);

        return discount.max(BigDecimal.ZERO)
            .setScale(2, RoundingMode.HALF_UP);
    }
}