package com.food.daoimpl;

import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;

import java.util.ArrayList;
import java.util.HashMap;
import java.util.List;
import java.util.Map;

import com.food.dao.ReviewManagementDAO;
import com.food.model.ManagedReview;
import com.food.model.RatingSummary;
import com.food.util.DBConnection;

public class ReviewManagementDAOImpl
        implements ReviewManagementDAO {

    // ==========================================
    // SAFE REVIEW TYPE VALIDATION
    // ==========================================

    private boolean isFood(String type) {

        if ("FOOD".equals(type)) {
            return true;
        }

        if ("RESTAURANT".equals(type)) {
            return false;
        }

        throw new IllegalArgumentException(
                "Invalid review type"
        );
    }

    private String table(String type) {

        return isFood(type)
                ? "food_review"
                : "restaurant_review";
    }

    private String targetColumn(String type) {

        return isFood(type)
                ? "MenuID"
                : "RestaurantID";
    }

    private Connection openConnection()
            throws SQLException {

        Connection con = DBConnection.getConnection();

        if (con == null) {
            throw new SQLException(
                    "Database connection unavailable"
            );
        }

        return con;
    }


    // ==========================================
    // VERIFIED PURCHASE VALIDATION
    // ==========================================

    private String verifiedCondition(String type) {

        String condition =
                " EXISTS (SELECT 1 FROM ordertable o "
                + "WHERE o.OrderID = rv.OrderID "
                + "AND o.UserID = rv.UserID "
                + "AND o.Status = 'DELIVERED' ";

        if (isFood(type)) {

            condition +=
                "AND EXISTS (SELECT 1 "
                + "FROM orderitem oi "
                + "INNER JOIN menu m "
                + "ON m.MenuID = oi.MenuID "
                + "WHERE oi.OrderID = o.OrderID "
                + "AND oi.MenuID = rv.MenuID "
                + "AND m.RestaurantID = o.RestaurantID)";

        } else {

            condition +=
                "AND o.RestaurantID = rv.RestaurantID";
        }

        return condition + ")";
    }


    // ==========================================
    // COMMON SELECT QUERY
    // ==========================================

    private String selectQuery(String type) {

        String column = targetColumn(type);

        String targetTable = isFood(type)
                ? "menu" : "restaurant";

        String nameColumn = isFood(type)
                ? "ItemName" : "Name";

        return "SELECT rv.ReviewID, rv.UserID, "
                + "rv.OrderID, rv.Rating, rv.ReviewText, "
                + "rv.CreatedDate, rv.UpdatedDate, "
                + "rv." + column + " AS TargetID, "
                + "t." + nameColumn + " AS TargetName, "
                + "u.Username AS CustomerName "
                + "FROM " + table(type) + " rv "
                + "INNER JOIN " + targetTable + " t "
                + "ON t." + column
                + " = rv." + column + " "
                + "INNER JOIN `user` u "
                + "ON u.UserID = rv.UserID ";
    }


    // ==========================================
    // RESULTSET TO MODEL
    // ==========================================

    private ManagedReview mapReview(
            ResultSet rs, String type
    ) throws SQLException {

        ManagedReview review = new ManagedReview();

        review.setReviewId(rs.getInt("ReviewID"));
        review.setUserId(rs.getInt("UserID"));
        review.setOrderId(rs.getInt("OrderID"));
        review.setTargetId(rs.getInt("TargetID"));
        review.setTargetName(rs.getString("TargetName"));
        review.setCustomerName(
                rs.getString("CustomerName")
        );

        review.setType(type);
        review.setRating(rs.getInt("Rating"));
        review.setReviewText(rs.getString("ReviewText"));

        review.setCreatedDate(
                rs.getTimestamp("CreatedDate")
        );

        review.setUpdatedDate(
                rs.getTimestamp("UpdatedDate")
        );

        return review;
    }


    // ==========================================
    // 1. GET OWNED REVIEW
    // ==========================================

    @Override
    public ManagedReview getOwnedReview(
            String type,
            int reviewId,
            int userId
    ) throws SQLException {

        String sql = selectQuery(type)
                + "WHERE rv.ReviewID = ? "
                + "AND rv.UserID = ?";

        try (Connection con = openConnection();
             PreparedStatement ps =
                     con.prepareStatement(sql)) {

            ps.setInt(1, reviewId);
            ps.setInt(2, userId);

            try (ResultSet rs = ps.executeQuery()) {

                if (rs.next()) {
                    return mapReview(rs, type);
                }
            }
        }

        return null;
    }


    // ==========================================
    // 2. UPDATE REVIEW
    // ==========================================

    @Override
    public boolean updateReview(
            String type,
            int reviewId,
            int userId,
            int rating,
            String reviewText
    ) throws SQLException {

        if (rating < 1 || rating > 5
                || (reviewText != null
                && reviewText.length() > 1000)) {

            throw new IllegalArgumentException(
                    "Invalid review data"
            );
        }

        String sql =
                "UPDATE " + table(type) + " rv "
                + "SET Rating = ?, ReviewText = ?, "
                + "UpdatedDate = CURRENT_TIMESTAMP "
                + "WHERE rv.ReviewID = ? "
                + "AND rv.UserID = ? AND "
                + verifiedCondition(type);

        try (Connection con = openConnection();
             PreparedStatement ps =
                     con.prepareStatement(sql)) {

            ps.setInt(1, rating);
            ps.setString(2, reviewText);
            ps.setInt(3, reviewId);
            ps.setInt(4, userId);

            return ps.executeUpdate() > 0;
        }
    }


    // ==========================================
    // 3. DELETE REVIEW
    // ==========================================

    @Override
    public boolean deleteReview(
            String type,
            int reviewId,
            int userId
    ) throws SQLException {

        String sql =
                "DELETE FROM " + table(type)
                + " WHERE ReviewID = ? "
                + "AND UserID = ?";

        try (Connection con = openConnection();
             PreparedStatement ps =
                     con.prepareStatement(sql)) {

            ps.setInt(1, reviewId);
            ps.setInt(2, userId);

            return ps.executeUpdate() > 0;
        }
    }


    // ==========================================
    // 4. GET PUBLIC VERIFIED REVIEWS
    // ==========================================

    @Override
    public List<ManagedReview> getPublicReviews(
            String type,
            int targetId
    ) throws SQLException {

        List<ManagedReview> reviews = new ArrayList<>();

        String sql = selectQuery(type)
                + "WHERE rv." + targetColumn(type)
                + " = ? AND "
                + verifiedCondition(type)
                + " ORDER BY rv.CreatedDate DESC, "
                + "rv.ReviewID DESC";

        try (Connection con = openConnection();
             PreparedStatement ps =
                     con.prepareStatement(sql)) {

            ps.setInt(1, targetId);

            try (ResultSet rs = ps.executeQuery()) {

                while (rs.next()) {
                    reviews.add(mapReview(rs, type));
                }
            }
        }

        return reviews;
    }


    // ==========================================
    // 5. INDIVIDUAL RATING SUMMARY
    // ==========================================

    @Override
    public RatingSummary getRatingSummary(
            String type,
            int targetId
    ) throws SQLException {

        RatingSummary summary = new RatingSummary();

        String sql =
                "SELECT rv.Rating, COUNT(*) AS Total "
                + "FROM " + table(type) + " rv "
                + "WHERE rv." + targetColumn(type)
                + " = ? AND "
                + verifiedCondition(type)
                + " GROUP BY rv.Rating";

        int total = 0;
        long weightedTotal = 0;

        try (Connection con = openConnection();
             PreparedStatement ps =
                     con.prepareStatement(sql)) {

            ps.setInt(1, targetId);

            try (ResultSet rs = ps.executeQuery()) {

                while (rs.next()) {

                    int star = rs.getInt("Rating");
                    int count = rs.getInt("Total");

                    summary.setStarCount(star, count);

                    total += count;
                    weightedTotal += (long) star * count;
                }
            }
        }

        summary.setTotalReviews(total);

        summary.setAverageRating(
                total == 0
                ? 0
                : (double) weightedTotal / total
        );

        return summary;
    }


    // ==========================================
    // 6. ALL RATING SUMMARIES
    // ==========================================

    @Override
    public Map<Integer, RatingSummary>
            getAllRatingSummaries(String type)
            throws SQLException {

        Map<Integer, RatingSummary> result =
                new HashMap<>();

        String column = targetColumn(type);

        String sql =
                "SELECT rv." + column + " AS TargetID, "
                + "rv.Rating, COUNT(*) AS Total "
                + "FROM " + table(type) + " rv "
                + "WHERE " + verifiedCondition(type)
                + " GROUP BY rv." + column
                + ", rv.Rating";

        try (Connection con = openConnection();
             PreparedStatement ps =
                     con.prepareStatement(sql);
             ResultSet rs = ps.executeQuery()) {

            while (rs.next()) {

                int id = rs.getInt("TargetID");
                int star = rs.getInt("Rating");
                int count = rs.getInt("Total");

                RatingSummary summary =
                        result.computeIfAbsent(
                            id,
                            key -> new RatingSummary()
                        );

                summary.setStarCount(star, count);
            }
        }

        for (RatingSummary summary : result.values()) {

            int total = 0;
            long weightedTotal = 0;

            for (int star = 1; star <= 5; star++) {

                int count = summary.getStarCount(star);

                total += count;
                weightedTotal += (long) star * count;
            }

            summary.setTotalReviews(total);

            summary.setAverageRating(
                    total == 0
                    ? 0
                    : (double) weightedTotal / total
            );
        }

        return result;
    }


    // ==========================================
    // 7. GET FOOD OR RESTAURANT NAME
    // ==========================================

    @Override
    public String getTargetName(
            String type,
            int targetId
    ) throws SQLException {

        String sql = isFood(type)
                ? "SELECT ItemName FROM menu "
                    + "WHERE MenuID = ?"
                : "SELECT Name FROM restaurant "
                    + "WHERE RestaurantID = ?";

        try (Connection con = openConnection();
             PreparedStatement ps =
                     con.prepareStatement(sql)) {

            ps.setInt(1, targetId);

            try (ResultSet rs = ps.executeQuery()) {

                if (rs.next()) {
                    return rs.getString(1);
                }
            }
        }

        return null;
    }
}