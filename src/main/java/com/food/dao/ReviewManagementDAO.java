package com.food.dao;

import java.sql.SQLException;
import java.util.List;
import java.util.Map;

import com.food.model.ManagedReview;
import com.food.model.RatingSummary;

public interface ReviewManagementDAO {

    // Get review belonging to logged-in customer
    ManagedReview getOwnedReview(
            String type,
            int reviewId,
            int userId
    ) throws SQLException;

    // Update existing review
    boolean updateReview(
            String type,
            int reviewId,
            int userId,
            int rating,
            String reviewText
    ) throws SQLException;

    // Delete existing review
    boolean deleteReview(
            String type,
            int reviewId,
            int userId
    ) throws SQLException;

    // Get public verified reviews
    List<ManagedReview> getPublicReviews(
            String type,
            int targetId
    ) throws SQLException;

    // Get average rating and distribution
    RatingSummary getRatingSummary(
            String type,
            int targetId
    ) throws SQLException;

    // Get all rating summaries efficiently
    Map<Integer, RatingSummary> getAllRatingSummaries(
            String type
    ) throws SQLException;

    // Get food or restaurant name
    String getTargetName(
            String type,
            int targetId
    ) throws SQLException;
}