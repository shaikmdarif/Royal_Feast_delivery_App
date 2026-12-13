package com.food.dao;

import java.util.List;

import com.food.model.Restaurant;

public interface RestaurantDAO {

    // Get all restaurants
    List<Restaurant> getAllRestaurants();

    // Get only active restaurants
    List<Restaurant> getActiveRestaurants();

    // Get a particular restaurant using ID
    Restaurant getRestaurantById(int restaurantId);

    // Search active restaurants by name or cuisine
    List<Restaurant> searchRestaurants(String keyword);

    // Filter active restaurants by cuisine
    List<Restaurant> getRestaurantsByCuisine(String cuisineType);

}