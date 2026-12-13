package com.food.model;

public record ReviewTarget(
    int orderId,
    int targetId,
    String name,
    String restaurantName,
    String imagePath,
    int reviewId,
    int rating,
    String reviewText
) {
    public boolean reviewed() {
        return reviewId > 0;
    }
}