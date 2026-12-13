package com.food.daoimpl;

import java.math.BigDecimal;
import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;

import java.util.ArrayList;
import java.util.List;
import java.util.Locale;

import com.food.dao.CouponDAO;
import com.food.model.Coupon;
import com.food.model.CouponResult;
import com.food.util.CouponCalculator;
import com.food.util.DBConnection;

public class CouponDAOImpl implements CouponDAO {

    // ==========================================
    // 1. GET ACTIVE COUPONS
    // ==========================================

    @Override
    public List<Coupon> getActiveCoupons()
            throws SQLException {

        List<Coupon> coupons = new ArrayList<>();

        String sql =
            "SELECT * FROM coupon " +
            "WHERE IsActive = 1 " +
            "AND StartDate <= NOW() " +
            "AND ExpiryDate > NOW() " +
            "ORDER BY CouponID";

        try (Connection con = DBConnection.getConnection();
             PreparedStatement ps =
                 con.prepareStatement(sql);
             ResultSet rs = ps.executeQuery()) {

            while (rs.next()) {
                coupons.add(mapCoupon(rs));
            }
        }

        return coupons;
    }


    // ==========================================
    // 2. VALIDATE COUPON FOR CHECKOUT PREVIEW
    // ==========================================

    @Override
    public CouponResult validateCoupon(
            int userId,
            String couponCode,
            BigDecimal subtotal)
            throws SQLException {

        try (Connection con =
                DBConnection.getConnection()) {

            return validate(
                con,
                userId,
                couponCode,
                subtotal,
                false
            );
        }
    }


    // ==========================================
    // 3. FINAL VALIDATION INSIDE TRANSACTION
    // ==========================================

    @Override
    public CouponResult validateForOrder(
            Connection con,
            int userId,
            String couponCode,
            BigDecimal subtotal)
            throws SQLException {

        if (con.getAutoCommit()) {

            throw new SQLException(
                "An active order transaction is required."
            );
        }

        // Lock customer before checking first-order
        // and per-customer usage limits.

        String lockUser =
            "SELECT UserID FROM `user` " +
            "WHERE UserID = ? " +
            "AND Role = 'CUSTOMER' FOR UPDATE";

        try (PreparedStatement ps =
                 con.prepareStatement(lockUser)) {

            ps.setInt(1, userId);

            try (ResultSet rs = ps.executeQuery()) {

                if (!rs.next()) {

                    return CouponResult.invalid(
                        "Customer account unavailable.",
                        subtotal
                    );
                }
            }
        }

        return validate(
            con,
            userId,
            couponCode,
            subtotal,
            true
        );
    }


    // ==========================================
    // 4. COMMON VALIDATION LOGIC
    // ==========================================

    private CouponResult validate(
            Connection con,
            int userId,
            String couponCode,
            BigDecimal subtotal,
            boolean lock)
            throws SQLException {

        if (subtotal == null ||
            subtotal.signum() <= 0) {

            return CouponResult.invalid(
                "Your cart is empty.",
                BigDecimal.ZERO
            );
        }

        if (couponCode == null ||
            couponCode.trim().isEmpty()) {

            return CouponResult.invalid(
                "Please enter a coupon code.",
                subtotal
            );
        }

        couponCode = couponCode.trim()
            .toUpperCase(Locale.ROOT);

        if (!couponCode.matches("[A-Z0-9]{1,30}")) {

            return CouponResult.invalid(
                "Invalid coupon code format.",
                subtotal
            );
        }

        String sql =
            "SELECT *, " +
            "(StartDate <= NOW()) AS HasStarted, " +
            "(ExpiryDate <= NOW()) AS HasExpired " +
            "FROM coupon WHERE CouponCode = ?";

        if (lock) {
            sql += " FOR UPDATE";
        }

        Coupon coupon;

        try (PreparedStatement ps =
                 con.prepareStatement(sql)) {

            ps.setString(1, couponCode);

            try (ResultSet rs = ps.executeQuery()) {

                if (!rs.next()) {

                    return CouponResult.invalid(
                        "Invalid coupon code.",
                        subtotal
                    );
                }

                coupon = mapCoupon(rs);

                if (!coupon.isActive()) {

                    return CouponResult.invalid(
                        "This coupon is inactive.",
                        subtotal
                    );
                }

                if (!rs.getBoolean("HasStarted")) {

                    return CouponResult.invalid(
                        "This coupon is not yet available.",
                        subtotal
                    );
                }

                if (rs.getBoolean("HasExpired")) {

                    return CouponResult.invalid(
                        "This coupon has expired.",
                        subtotal
                    );
                }
            }
        }


        // Minimum order amount validation

        if (subtotal.compareTo(
                coupon.getMinimumOrderAmount()) < 0) {

            return CouponResult.invalid(
                "Minimum order amount is Rs. " +
                coupon.getMinimumOrderAmount(),
                subtotal
            );
        }


        // Total coupon usage limit

        int totalUsage = countRows(
            con,
            "SELECT COUNT(*) FROM coupon_usage " +
            "WHERE CouponID = ?",
            coupon.getCouponId()
        );

        if (totalUsage >= coupon.getUsageLimit()) {

            return CouponResult.invalid(
                "This coupon has reached its usage limit.",
                subtotal
            );
        }


        // Per-customer usage limit

        int userUsage = countRows(
            con,
            "SELECT COUNT(*) FROM coupon_usage " +
            "WHERE CouponID = ? AND UserID = ?",
            coupon.getCouponId(),
            userId
        );

        if (userUsage >= coupon.getPerUserLimit()) {

            return CouponResult.invalid(
                "You have reached your coupon usage limit.",
                subtotal
            );
        }


        // First-order coupon validation

        if (coupon.isFirstOrderOnly()) {

            int previousOrders = countRows(
                con,
                "SELECT COUNT(*) FROM ordertable " +
                "WHERE UserID = ?",
                userId
            );

            if (previousOrders > 0) {

                return CouponResult.invalid(
                    "This coupon is available only " +
                    "for your first order.",
                    subtotal
                );
            }
        }


        // Calculate discount

        BigDecimal discount =
            CouponCalculator.calculateDiscount(
                coupon,
                subtotal
            );

        if (discount.signum() <= 0) {

            return CouponResult.invalid(
                "No discount is available for this order.",
                subtotal
            );
        }

        BigDecimal finalAmount =
            subtotal.subtract(discount);

        return new CouponResult(
            true,
            "Coupon applied successfully!",
            coupon,
            subtotal,
            discount,
            finalAmount
        );
    }


    // ==========================================
    // 5. RECORD COUPON USAGE
    // ==========================================

    @Override
    public void recordUsage(
            Connection con,
            int couponId,
            int userId,
            int orderId,
            BigDecimal discount)
            throws SQLException {

        if (con.getAutoCommit()) {

            throw new SQLException(
                "Coupon usage requires a transaction."
            );
        }

        String sql =
            "INSERT INTO coupon_usage " +
            "(CouponID, UserID, OrderID, DiscountAmount) " +
            "VALUES (?, ?, ?, ?)";

        try (PreparedStatement ps =
                 con.prepareStatement(sql)) {

            ps.setInt(1, couponId);
            ps.setInt(2, userId);
            ps.setInt(3, orderId);
            ps.setBigDecimal(4, discount);

            if (ps.executeUpdate() != 1) {

                throw new SQLException(
                    "Unable to record coupon usage."
                );
            }
        }
    }


    // ==========================================
    // 6. COMMON COUNT METHOD
    // ==========================================

    private int countRows(
            Connection con,
            String sql,
            int... parameters)
            throws SQLException {

        try (PreparedStatement ps =
                 con.prepareStatement(sql)) {

            for (int i = 0; i < parameters.length; i++) {

                ps.setInt(i + 1, parameters[i]);
            }

            try (ResultSet rs = ps.executeQuery()) {

                return rs.next() ? rs.getInt(1) : 0;
            }
        }
    }


    // ==========================================
    // 7. MAP RESULTSET TO COUPON OBJECT
    // ==========================================

    private Coupon mapCoupon(ResultSet rs)
            throws SQLException {

        Coupon coupon = new Coupon();

        coupon.setCouponId(
            rs.getInt("CouponID")
        );

        coupon.setCouponCode(
            rs.getString("CouponCode")
        );

        coupon.setDescription(
            rs.getString("Description")
        );

        coupon.setDiscountType(
            rs.getString("DiscountType")
        );

        coupon.setDiscountValue(
            rs.getBigDecimal("DiscountValue")
        );

        coupon.setMinimumOrderAmount(
            rs.getBigDecimal("MinimumOrderAmount")
        );

        coupon.setMaximumDiscount(
            rs.getBigDecimal("MaximumDiscount")
        );

        coupon.setStartDate(
            rs.getTimestamp("StartDate")
        );

        coupon.setExpiryDate(
            rs.getTimestamp("ExpiryDate")
        );

        coupon.setUsageLimit(
            rs.getInt("UsageLimit")
        );

        coupon.setPerUserLimit(
            rs.getInt("PerUserLimit")
        );

        coupon.setFirstOrderOnly(
            rs.getBoolean("FirstOrderOnly")
        );

        coupon.setActive(
            rs.getBoolean("IsActive")
        );

        return coupon;
    }
}