
package com.food.daoimpl;

import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;

import java.util.ArrayList;
import java.util.List;

import com.food.dao.RestaurantDAO;
import com.food.model.Restaurant;
import com.food.util.DBConnection;

public class RestaurantDAOImpl implements RestaurantDAO {

    private static final String GET_ALL =
            "SELECT * FROM restaurant";

    private static final String GET_ACTIVE =
            "SELECT * FROM restaurant WHERE IsActive = 1";

    private static final String GET_BY_ID =
            "SELECT * FROM restaurant WHERE RestaurantID = ?";

    private static final String SEARCH =
            "SELECT * FROM restaurant WHERE IsActive = 1 "
            + "AND (Name LIKE ? OR CuisineType LIKE ?)";

    private static final String GET_BY_CUISINE =
            "SELECT * FROM restaurant "
            + "WHERE IsActive = 1 AND CuisineType = ?";


    // 1. Get all restaurants
    @Override
    public List<Restaurant> getAllRestaurants() {

        List<Restaurant> restaurants = new ArrayList<>();

        try (Connection con = DBConnection.getConnection();
             PreparedStatement ps = con.prepareStatement(GET_ALL);
             ResultSet rs = ps.executeQuery()) {

            while (rs.next()) {
                restaurants.add(mapRestaurant(rs));
            }

        } catch (SQLException e) {
            throw new IllegalStateException(
                    "Unable to retrieve restaurants", e);
        }

        return restaurants;
    }


    // 2. Get only active restaurants
    @Override
    public List<Restaurant> getActiveRestaurants() {

        List<Restaurant> restaurants = new ArrayList<>();

        try (Connection con = DBConnection.getConnection();
             PreparedStatement ps = con.prepareStatement(GET_ACTIVE);
             ResultSet rs = ps.executeQuery()) {

            while (rs.next()) {
                restaurants.add(mapRestaurant(rs));
            }

        } catch (SQLException e) {
            throw new IllegalStateException(
                    "Unable to retrieve active restaurants", e);
        }

        return restaurants;
    }


    // 3. Get restaurant by ID
    @Override
    public Restaurant getRestaurantById(int restaurantId) {

        Restaurant restaurant = null;

        try (Connection con = DBConnection.getConnection();
             PreparedStatement ps = con.prepareStatement(GET_BY_ID)) {

            ps.setInt(1, restaurantId);

            try (ResultSet rs = ps.executeQuery()) {

                if (rs.next()) {
                    restaurant = mapRestaurant(rs);
                }
            }

        } catch (SQLException e) {
            throw new IllegalStateException(
                    "Unable to retrieve restaurant", e);
        }

        return restaurant;
    }


    // 4. Search restaurants by name or cuisine
    @Override
    public List<Restaurant> searchRestaurants(String keyword) {

        List<Restaurant> restaurants = new ArrayList<>();

        if (keyword == null || keyword.trim().isEmpty()) {
            return getActiveRestaurants();
        }

        try (Connection con = DBConnection.getConnection();
             PreparedStatement ps = con.prepareStatement(SEARCH)) {

            String searchValue = "%" + keyword.trim() + "%";

            ps.setString(1, searchValue);
            ps.setString(2, searchValue);

            try (ResultSet rs = ps.executeQuery()) {

                while (rs.next()) {
                    restaurants.add(mapRestaurant(rs));
                }
            }

        } catch (SQLException e) {
            throw new IllegalStateException(
                    "Unable to search restaurants", e);
        }

        return restaurants;
    }


    // 5. Filter restaurants by cuisine
    @Override
    public List<Restaurant> getRestaurantsByCuisine(
            String cuisineType) {

        List<Restaurant> restaurants = new ArrayList<>();

        if (cuisineType == null || cuisineType.trim().isEmpty()) {
            return getActiveRestaurants();
        }

        try (Connection con = DBConnection.getConnection();
             PreparedStatement ps =
                     con.prepareStatement(GET_BY_CUISINE)) {

            ps.setString(1, cuisineType.trim());

            try (ResultSet rs = ps.executeQuery()) {

                while (rs.next()) {
                    restaurants.add(mapRestaurant(rs));
                }
            }

        } catch (SQLException e) {
            throw new IllegalStateException(
                    "Unable to filter restaurants", e);
        }

        return restaurants;
    }


    // Convert database record into Restaurant object
    private Restaurant mapRestaurant(ResultSet rs)
            throws SQLException {

        Restaurant restaurant = new Restaurant();

        restaurant.setRestaurantId(
                rs.getInt("RestaurantID"));

        restaurant.setName(
                rs.getString("Name"));

        restaurant.setCuisineType(
                rs.getString("CuisineType"));

        restaurant.setDeliveryTime(
                rs.getInt("DeliveryTime"));

        restaurant.setAddress(
                rs.getString("Address"));

        restaurant.setRating(
                rs.getDouble("Rating"));

        restaurant.setActive(
                rs.getBoolean("IsActive"));

        restaurant.setImagePath(
                rs.getString("ImagePath"));

        return restaurant;
    }
}
