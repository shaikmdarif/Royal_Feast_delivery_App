package com.food.dao;

import java.sql.SQLException;
import java.util.List;
import java.util.Map;

import com.food.model.RestaurantReview;
import com.food.model.FoodReview;
import com.food.model.ReviewTarget;
import com.food.model.RatingSummary;

public interface ReviewDAO {

    // Check delivered order ownership
    boolean isDeliveredOrder(int orderId, int userId)
            throws SQLException;

    // Retrieve eligible review targets
    List<ReviewTarget> getReviewTargets(
            int orderId, int userId, String type)
            throws SQLException;

    // Add a new review
    boolean addReview(
            int userId,
            int orderId,
            int targetId,
            String type,
            int rating,
            String reviewText)
            throws SQLException;

    // Update an existing review
    boolean updateReview(
            int userId,
            int orderId,
            int targetId,
            String type,
            int rating,
            String reviewText)
            throws SQLException;

    // Delete a customer's own review
    boolean deleteReview(
            int reviewId,
            int userId,
            String type)
            throws SQLException;

    // Retrieve customer reviews
    List<RestaurantReview> getRestaurantReviews(int userId)
            throws SQLException;

    List<FoodReview> getFoodReviews(int userId)
            throws SQLException;

    // Retrieve average ratings
    Map<Integer, RatingSummary> getRestaurantRatings()
            throws SQLException;

    Map<Integer, RatingSummary> getFoodRatings()
            throws SQLException;
}