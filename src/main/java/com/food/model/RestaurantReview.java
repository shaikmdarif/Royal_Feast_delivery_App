package com.food.model;

import java.sql.Timestamp;

public record RestaurantReview(
    int reviewId,
    int userId,
    int orderId,
    int restaurantId,
    String restaurantName,
    int rating,
    String reviewText,
    Timestamp createdDate,
    Timestamp updatedDate
) {
}