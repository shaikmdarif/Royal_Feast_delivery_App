package com.food.dao;

import java.math.BigDecimal;
import java.sql.Connection;
import java.sql.SQLException;
import java.util.List;

import com.food.model.Coupon;
import com.food.model.CouponResult;

public interface CouponDAO {

    List<Coupon> getActiveCoupons()
        throws SQLException;

    CouponResult validateCoupon(
        int userId,
        String couponCode,
        BigDecimal subtotal
    ) throws SQLException;

    CouponResult validateForOrder(
        Connection con,
        int userId,
        String couponCode,
        BigDecimal subtotal
    ) throws SQLException;

    void recordUsage(
        Connection con,
        int couponId,
        int userId,
        int orderId,
        BigDecimal discount
    ) throws SQLException;
}