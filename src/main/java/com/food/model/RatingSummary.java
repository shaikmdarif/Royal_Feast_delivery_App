package com.food.model;

public class RatingSummary {

    private double averageRating;

    private int totalReviews;

    private final int[] distribution = new int[6];

    public RatingSummary() {
    }

    public double getAverageRating() {
        return averageRating;
    }

    public void setAverageRating(double averageRating) {
        this.averageRating = averageRating;
    }

    public int getTotalReviews() {
        return totalReviews;
    }

    public void setTotalReviews(int totalReviews) {
        this.totalReviews = totalReviews;
    }

    public void setStarCount(int star, int count) {

        if (star >= 1 && star <= 5) {
            distribution[star] = count;
        }
    }

    public int getStarCount(int star) {

        if (star < 1 || star > 5) {
            return 0;
        }

        return distribution[star];
    }

    public double getPercentage(int star) {

        if (totalReviews == 0) {
            return 0;
        }

        return getStarCount(star) * 100.0
                / totalReviews;
    }

    public boolean hasReviews() {
        return totalReviews > 0;
    }
}