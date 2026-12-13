package com.food.model;

import java.sql.Timestamp;

public record FoodReview(
    int reviewId,
    int userId,
    int orderId,
    int menuId,
    String itemName,
    String restaurantName,
    int rating,
    String reviewText,
    Timestamp createdDate,
    Timestamp updatedDate
) {
}