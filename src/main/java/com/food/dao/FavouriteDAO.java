package com.food.dao;

import java.sql.SQLException;
import java.util.List;
import java.util.Set;

import com.food.model.FavouriteFood;
import com.food.model.FavouriteRestaurant;

public interface FavouriteDAO {

    boolean addFavouriteFood(
        int userId,
        int menuId
    ) throws SQLException;

    boolean removeFavouriteFood(
        int userId,
        int menuId
    ) throws SQLException;

    boolean addFavouriteRestaurant(
        int userId,
        int restaurantId
    ) throws SQLException;

    boolean removeFavouriteRestaurant(
        int userId,
        int restaurantId
    ) throws SQLException;

    List<FavouriteFood> getFavouriteFoods(
        int userId
    ) throws SQLException;

    List<FavouriteRestaurant> getFavouriteRestaurants(
        int userId
    ) throws SQLException;

    Set<Integer> getFavouriteFoodIds(
        int userId
    ) throws SQLException;

    Set<Integer> getFavouriteRestaurantIds(
        int userId
    ) throws SQLException;

    FavouriteFood getFavouriteFood(
        int userId,
        int menuId
    ) throws SQLException;

    int getOrderableRestaurantId(
        int menuId
    ) throws SQLException;
}