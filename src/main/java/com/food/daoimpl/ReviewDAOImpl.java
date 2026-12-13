package com.food.daoimpl;

import java.sql.*;
import java.util.*;

import com.food.dao.ReviewDAO;
import com.food.model.RestaurantReview;
import com.food.model.FoodReview;
import com.food.model.ReviewTarget;
import com.food.model.RatingSummary;
import com.food.util.DBConnection;

public class ReviewDAOImpl implements ReviewDAO {

    // ==========================================
    // DATABASE CONNECTION
    // ==========================================

    private Connection getConnection()
            throws SQLException {

        Connection con = DBConnection.getConnection();

        if (con == null) {
            throw new SQLException(
                "Database connection unavailable."
            );
        }

        return con;
    }


    // ==========================================
    // VALIDATE REVIEW TYPE
    // ==========================================

    private boolean isRestaurant(String type) {

        if ("RESTAURANT".equals(type)) {
            return true;
        }

        if ("FOOD".equals(type)) {
            return false;
        }

        throw new IllegalArgumentException(
            "Invalid review type."
        );
    }


    // ==========================================
    // VALIDATE REVIEW DATA
    // ==========================================

    private void validateReview(
            int userId,
            int orderId,
            int targetId,
            int rating,
            String reviewText) {

        if (userId <= 0 ||
            orderId <= 0 ||
            targetId <= 0) {

            throw new IllegalArgumentException(
                "Invalid review information."
            );
        }

        if (rating < 1 || rating > 5) {

            throw new IllegalArgumentException(
                "Rating must be between 1 and 5."
            );
        }

        if (reviewText != null &&
            reviewText.length() > 1000) {

            throw new IllegalArgumentException(
                "Review cannot exceed 1000 characters."
            );
        }
    }


    // ==========================================
    // 1. VERIFY DELIVERED ORDER OWNERSHIP
    // ==========================================

    @Override
    public boolean isDeliveredOrder(
            int orderId, int userId)
            throws SQLException {

        String sql =
            "SELECT 1 FROM ordertable " +
            "WHERE OrderID = ? AND UserID = ? " +
            "AND Status = 'DELIVERED'";

        try (Connection con = getConnection();
             PreparedStatement ps =
                 con.prepareStatement(sql)) {

            ps.setInt(1, orderId);
            ps.setInt(2, userId);

            try (ResultSet rs = ps.executeQuery()) {

                return rs.next();
            }
        }
    }


    // ==========================================
    // 2. RETRIEVE ELIGIBLE REVIEW TARGETS
    // ==========================================

    @Override
    public List<ReviewTarget> getReviewTargets(
            int orderId,
            int userId,
            String type)
            throws SQLException {

        boolean restaurant = isRestaurant(type);

        String sql;

        if (restaurant) {

            sql =
                "SELECT o.OrderID, " +
                "r.RestaurantID AS TargetID, " +
                "r.Name AS TargetName, " +
                "r.Name AS RestaurantName, " +
                "r.ImagePath, " +
                "rv.ReviewID, rv.Rating, rv.ReviewText " +

                "FROM ordertable o " +

                "JOIN restaurant r " +
                "ON o.RestaurantID = r.RestaurantID " +

                "LEFT JOIN restaurant_review rv " +
                "ON rv.OrderID = o.OrderID " +
                "AND rv.UserID = o.UserID " +
                "AND rv.RestaurantID = r.RestaurantID " +

                "WHERE o.OrderID = ? " +
                "AND o.UserID = ? " +
                "AND o.Status = 'DELIVERED'";

        } else {

            sql =
                "SELECT DISTINCT o.OrderID, " +
                "m.MenuID AS TargetID, " +
                "m.ItemName AS TargetName, " +
                "r.Name AS RestaurantName, " +
                "m.ImagePath, " +
                "rv.ReviewID, rv.Rating, rv.ReviewText " +

                "FROM ordertable o " +

                "JOIN orderitem oi " +
                "ON o.OrderID = oi.OrderID " +

                "JOIN menu m " +
                "ON oi.MenuID = m.MenuID " +

                "JOIN restaurant r " +
                "ON o.RestaurantID = r.RestaurantID " +

                "LEFT JOIN food_review rv " +
                "ON rv.OrderID = o.OrderID " +
                "AND rv.UserID = o.UserID " +
                "AND rv.MenuID = m.MenuID " +

                "WHERE o.OrderID = ? " +
                "AND o.UserID = ? " +
                "AND o.Status = 'DELIVERED' " +
                "ORDER BY TargetID";
        }

        List<ReviewTarget> targets = new ArrayList<>();

        try (Connection con = getConnection();
             PreparedStatement ps =
                 con.prepareStatement(sql)) {

            ps.setInt(1, orderId);
            ps.setInt(2, userId);

            try (ResultSet rs = ps.executeQuery()) {

                while (rs.next()) {

                    targets.add(new ReviewTarget(

                        rs.getInt("OrderID"),
                        rs.getInt("TargetID"),
                        rs.getString("TargetName"),
                        rs.getString("RestaurantName"),
                        rs.getString("ImagePath"),
                        rs.getInt("ReviewID"),
                        rs.getInt("Rating"),
                        rs.getString("ReviewText")

                    ));
                }
            }
        }

        return targets;
    }


    // ==========================================
    // 3. ADD NEW REVIEW
    // ==========================================

    @Override
    public boolean addReview(
            int userId,
            int orderId,
            int targetId,
            String type,
            int rating,
            String reviewText)
            throws SQLException {

        validateReview(
            userId, orderId, targetId,
            rating, reviewText
        );

        boolean restaurant = isRestaurant(type);

        String table = restaurant
            ? "restaurant_review"
            : "food_review";

        String column = restaurant
            ? "RestaurantID"
            : "MenuID";

        String eligibility = restaurant
            ? "o.RestaurantID = ?"
            : "EXISTS (SELECT 1 FROM orderitem oi " +
              "WHERE oi.OrderID = o.OrderID " +
              "AND oi.MenuID = ?)";

        String sql =
            "INSERT INTO " + table +
            " (UserID, OrderID, " + column +
            ", Rating, ReviewText) " +

            "SELECT o.UserID, o.OrderID, ?, ?, ? " +

            "FROM ordertable o " +

            "WHERE o.OrderID = ? " +
            "AND o.UserID = ? " +
            "AND o.Status = 'DELIVERED' " +
            "AND " + eligibility;

        try (Connection con = getConnection();
             PreparedStatement ps =
                 con.prepareStatement(sql)) {

            ps.setInt(1, targetId);
            ps.setInt(2, rating);
            ps.setString(3, reviewText);
            ps.setInt(4, orderId);
            ps.setInt(5, userId);
            ps.setInt(6, targetId);

            return ps.executeUpdate() == 1;

        } catch (SQLException e) {

            // MySQL duplicate unique-key violation
            if (e.getErrorCode() == 1062) {
                return false;
            }

            throw e;
        }
    }


    // ==========================================
    // 4. UPDATE EXISTING REVIEW
    // ==========================================

    @Override
    public boolean updateReview(
            int userId,
            int orderId,
            int targetId,
            String type,
            int rating,
            String reviewText)
            throws SQLException {

        validateReview(
            userId, orderId, targetId,
            rating, reviewText
        );

        boolean restaurant = isRestaurant(type);

        String table = restaurant
            ? "restaurant_review"
            : "food_review";

        String column = restaurant
            ? "RestaurantID"
            : "MenuID";

        String eligibility = restaurant
            ? "o.RestaurantID = rv.RestaurantID"
            : "EXISTS (SELECT 1 FROM orderitem oi " +
              "WHERE oi.OrderID = o.OrderID " +
              "AND oi.MenuID = rv.MenuID)";

        String sql =
            "UPDATE " + table + " rv " +

            "JOIN ordertable o " +
            "ON rv.OrderID = o.OrderID " +
            "AND rv.UserID = o.UserID " +

            "SET rv.Rating = ?, " +
            "rv.ReviewText = ? " +

            "WHERE rv.UserID = ? " +
            "AND rv.OrderID = ? " +
            "AND rv." + column + " = ? " +
            "AND o.Status = 'DELIVERED' " +
            "AND " + eligibility;

        try (Connection con = getConnection();
             PreparedStatement ps =
                 con.prepareStatement(sql)) {

            ps.setInt(1, rating);
            ps.setString(2, reviewText);
            ps.setInt(3, userId);
            ps.setInt(4, orderId);
            ps.setInt(5, targetId);

            return ps.executeUpdate() == 1;
        }
    }


    // ==========================================
    // 5. DELETE REVIEW WITH OWNERSHIP VALIDATION
    // ==========================================

    @Override
    public boolean deleteReview(
            int reviewId,
            int userId,
            String type)
            throws SQLException {

        String table = isRestaurant(type)
            ? "restaurant_review"
            : "food_review";

        String sql =
            "DELETE FROM " + table +
            " WHERE ReviewID = ? AND UserID = ?";

        try (Connection con = getConnection();
             PreparedStatement ps =
                 con.prepareStatement(sql)) {

            ps.setInt(1, reviewId);
            ps.setInt(2, userId);

            return ps.executeUpdate() == 1;
        }
    }


    // ==========================================
    // 6. GET CUSTOMER RESTAURANT REVIEWS
    // ==========================================

    @Override
    public List<RestaurantReview> getRestaurantReviews(
            int userId)
            throws SQLException {

        List<RestaurantReview> reviews =
            new ArrayList<>();

        String sql =
            "SELECT rv.*, r.Name AS RestaurantName " +

            "FROM restaurant_review rv " +

            "JOIN restaurant r " +
            "ON rv.RestaurantID = r.RestaurantID " +

            "WHERE rv.UserID = ? " +

            "ORDER BY rv.CreatedDate DESC, " +
            "rv.ReviewID DESC";

        try (Connection con = getConnection();
             PreparedStatement ps =
                 con.prepareStatement(sql)) {

            ps.setInt(1, userId);

            try (ResultSet rs = ps.executeQuery()) {

                while (rs.next()) {

                    reviews.add(new RestaurantReview(

                        rs.getInt("ReviewID"),
                        rs.getInt("UserID"),
                        rs.getInt("OrderID"),
                        rs.getInt("RestaurantID"),
                        rs.getString("RestaurantName"),
                        rs.getInt("Rating"),
                        rs.getString("ReviewText"),
                        rs.getTimestamp("CreatedDate"),
                        rs.getTimestamp("UpdatedDate")

                    ));
                }
            }
        }

        return reviews;
    }


    // ==========================================
    // 7. GET CUSTOMER FOOD REVIEWS
    // ==========================================

    @Override
    public List<FoodReview> getFoodReviews(
            int userId)
            throws SQLException {

        List<FoodReview> reviews = new ArrayList<>();

        String sql =
            "SELECT rv.*, m.ItemName, " +
            "r.Name AS RestaurantName " +

            "FROM food_review rv " +

            "JOIN menu m " +
            "ON rv.MenuID = m.MenuID " +

            "JOIN ordertable o " +
            "ON rv.OrderID = o.OrderID " +

            "JOIN restaurant r " +
            "ON o.RestaurantID = r.RestaurantID " +

            "WHERE rv.UserID = ? " +

            "ORDER BY rv.CreatedDate DESC, " +
            "rv.ReviewID DESC";

        try (Connection con = getConnection();
             PreparedStatement ps =
                 con.prepareStatement(sql)) {

            ps.setInt(1, userId);

            try (ResultSet rs = ps.executeQuery()) {

                while (rs.next()) {

                    reviews.add(new FoodReview(

                        rs.getInt("ReviewID"),
                        rs.getInt("UserID"),
                        rs.getInt("OrderID"),
                        rs.getInt("MenuID"),
                        rs.getString("ItemName"),
                        rs.getString("RestaurantName"),
                        rs.getInt("Rating"),
                        rs.getString("ReviewText"),
                        rs.getTimestamp("CreatedDate"),
                        rs.getTimestamp("UpdatedDate")

                    ));
                }
            }
        }

        return reviews;
    }


    // ==========================================
    // 8. RESTAURANT AVERAGE RATINGS
    // ==========================================

    @Override
    public Map<Integer, RatingSummary>
            getRestaurantRatings()
            throws SQLException {

        return getRatings(
            "restaurant_rating_summary",
            "RestaurantID"
        );
    }


    // ==========================================
    // 9. FOOD AVERAGE RATINGS
    // ==========================================

    @Override
    public Map<Integer, RatingSummary> getFoodRatings()
            throws SQLException {

        return getRatings(
            "food_rating_summary",
            "MenuID"
        );
    }


    // ==========================================
    // COMMON RATING SUMMARY METHOD
    // ==========================================

    private Map<Integer, RatingSummary> getRatings(
            String view,
            String idColumn)
            throws SQLException {

        Map<Integer, RatingSummary> ratings =
            new HashMap<>();

        String sql =
            "SELECT " + idColumn +
            ", AverageRating, ReviewCount FROM " + view;

        try (Connection con = getConnection();
             PreparedStatement ps =
                 con.prepareStatement(sql);
             ResultSet rs = ps.executeQuery()) {

            while (rs.next()) {

                ratings.put(

                    rs.getInt(idColumn),

                    new RatingSummary(
                    )
                );
            }
        }

        return ratings;
    }
}