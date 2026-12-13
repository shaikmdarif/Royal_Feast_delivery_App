package com.food.daoimpl;

import java.sql.*;
import java.util.*;

import com.food.dao.FavouriteDAO;
import com.food.model.FavouriteFood;
import com.food.model.FavouriteRestaurant;
import com.food.util.DBConnection;

public class FavouriteDAOImpl implements FavouriteDAO {

    private static final String FOOD_SELECT =

        "SELECT f.FavouriteID, f.CreatedDate, " +
        "m.MenuID, m.RestaurantID, m.ItemName, " +
        "m.Price, m.ImagePath, m.IsAvailable, " +
        "r.Name AS RestaurantName, r.IsActive " +

        "FROM favourite_food f " +

        "INNER JOIN menu m " +
        "ON f.MenuID = m.MenuID " +

        "INNER JOIN restaurant r " +
        "ON m.RestaurantID = r.RestaurantID ";

    // DATABASE CONNECTION

    private Connection getConnection() throws SQLException {

        Connection con = DBConnection.getConnection();

        if (con == null) {

            throw new SQLException(
                "Database connection failed."
            );
        }

        return con;
    }


    // 1. ADD FAVOURITE FOOD

    @Override
    public boolean addFavouriteFood(
            int userId,
            int menuId) throws SQLException {

        String sql =

            "INSERT INTO favourite_food (UserID, MenuID) " +

            "SELECT u.UserID, m.MenuID " +

            "FROM `user` u CROSS JOIN menu m " +

            "INNER JOIN restaurant r " +
            "ON m.RestaurantID = r.RestaurantID " +

            "WHERE u.UserID = ? " +
            "AND u.Role = 'CUSTOMER' " +
            "AND m.MenuID = ? " +
            "AND m.IsAvailable = 1 " +
            "AND r.IsActive = 1";

        return executeInsert(sql, userId, menuId);
    }


    // 2. REMOVE FAVOURITE FOOD

    @Override
    public boolean removeFavouriteFood(
            int userId,
            int menuId) throws SQLException {

        String sql =

            "DELETE FROM favourite_food " +
            "WHERE UserID = ? AND MenuID = ?";

        return executeUpdate(sql, userId, menuId);
    }


    // 3. ADD FAVOURITE RESTAURANT

    @Override
    public boolean addFavouriteRestaurant(
            int userId,
            int restaurantId) throws SQLException {

        String sql =

            "INSERT INTO favourite_restaurant " +
            "(UserID, RestaurantID) " +

            "SELECT u.UserID, r.RestaurantID " +

            "FROM `user` u CROSS JOIN restaurant r " +

            "WHERE u.UserID = ? " +
            "AND u.Role = 'CUSTOMER' " +
            "AND r.RestaurantID = ? " +
            "AND r.IsActive = 1";

        return executeInsert(
            sql, userId, restaurantId
        );
    }


    // 4. REMOVE FAVOURITE RESTAURANT

    @Override
    public boolean removeFavouriteRestaurant(
            int userId,
            int restaurantId) throws SQLException {

        String sql =

            "DELETE FROM favourite_restaurant " +
            "WHERE UserID = ? AND RestaurantID = ?";

        return executeUpdate(
            sql, userId, restaurantId
        );
    }


    // 5. GET ALL FAVOURITE FOODS

    @Override
    public List<FavouriteFood> getFavouriteFoods(
            int userId) throws SQLException {

        List<FavouriteFood> foods = new ArrayList<>();

        String sql = FOOD_SELECT +

            "WHERE f.UserID = ? " +

            "ORDER BY f.CreatedDate DESC, " +
            "f.FavouriteID DESC";

        try (Connection con = getConnection();
             PreparedStatement ps =
                 con.prepareStatement(sql)) {

            ps.setInt(1, userId);

            try (ResultSet rs = ps.executeQuery()) {

                while (rs.next()) {

                    foods.add(mapFood(rs));
                }
            }
        }

        return foods;
    }


    // 6. GET ALL FAVOURITE RESTAURANTS

    @Override
    public List<FavouriteRestaurant>
            getFavouriteRestaurants(int userId)
            throws SQLException {

        List<FavouriteRestaurant> restaurants =
            new ArrayList<>();

        String sql =

            "SELECT f.FavouriteID, f.CreatedDate, " +

            "r.RestaurantID, r.Name, r.CuisineType, " +
            "r.Address, r.DeliveryTime, r.Rating, " +
            "r.IsActive, r.ImagePath " +

            "FROM favourite_restaurant f " +

            "INNER JOIN restaurant r " +
            "ON f.RestaurantID = r.RestaurantID " +

            "WHERE f.UserID = ? " +

            "ORDER BY f.CreatedDate DESC, " +
            "f.FavouriteID DESC";

        try (Connection con = getConnection();
             PreparedStatement ps =
                 con.prepareStatement(sql)) {

            ps.setInt(1, userId);

            try (ResultSet rs = ps.executeQuery()) {

                while (rs.next()) {

                    FavouriteRestaurant restaurant =
                        new FavouriteRestaurant();

                    restaurant.setFavouriteId(
                        rs.getInt("FavouriteID")
                    );

                    restaurant.setRestaurantId(
                        rs.getInt("RestaurantID")
                    );

                    restaurant.setName(
                        rs.getString("Name")
                    );

                    restaurant.setCuisineType(
                        rs.getString("CuisineType")
                    );

                    restaurant.setAddress(
                        rs.getString("Address")
                    );

                    restaurant.setDeliveryTime(
                        rs.getInt("DeliveryTime")
                    );

                    restaurant.setRating(
                        rs.getBigDecimal("Rating")
                    );

                    restaurant.setActive(
                        rs.getBoolean("IsActive")
                    );

                    restaurant.setImagePath(
                        rs.getString("ImagePath")
                    );

                    restaurant.setCreatedDate(
                        rs.getTimestamp("CreatedDate")
                    );

                    restaurants.add(restaurant);
                }
            }
        }

        return restaurants;
    }


    // 7. GET SAVED FOOD IDS

    @Override
    public Set<Integer> getFavouriteFoodIds(
            int userId) throws SQLException {

        return getIds(

            "SELECT MenuID FROM favourite_food " +
            "WHERE UserID = ?",

            userId
        );
    }


    // 8. GET SAVED RESTAURANT IDS

    @Override
    public Set<Integer> getFavouriteRestaurantIds(
            int userId) throws SQLException {

        return getIds(

            "SELECT RestaurantID " +
            "FROM favourite_restaurant " +
            "WHERE UserID = ?",

            userId
        );
    }


    // 9. GET SINGLE FAVOURITE FOOD

    @Override
    public FavouriteFood getFavouriteFood(
            int userId,
            int menuId) throws SQLException {

        String sql = FOOD_SELECT +

            "WHERE f.UserID = ? AND f.MenuID = ?";

        try (Connection con = getConnection();
             PreparedStatement ps =
                 con.prepareStatement(sql)) {

            ps.setInt(1, userId);
            ps.setInt(2, menuId);

            try (ResultSet rs = ps.executeQuery()) {

                if (rs.next()) {

                    return mapFood(rs);
                }
            }
        }

        return null;
    }


    // 10. CHECK CURRENT CART ITEM AVAILABILITY

    @Override
    public int getOrderableRestaurantId(
            int menuId) throws SQLException {

        String sql =

            "SELECT m.RestaurantID FROM menu m " +

            "INNER JOIN restaurant r " +
            "ON m.RestaurantID = r.RestaurantID " +

            "WHERE m.MenuID = ? " +
            "AND m.IsAvailable = 1 " +
            "AND m.Price > 0 " +
            "AND r.IsActive = 1";

        try (Connection con = getConnection();
             PreparedStatement ps =
                 con.prepareStatement(sql)) {

            ps.setInt(1, menuId);

            try (ResultSet rs = ps.executeQuery()) {

                if (rs.next()) {

                    return rs.getInt("RestaurantID");
                }
            }
        }

        return -1;
    }


    // COMMON INSERT METHOD

    private boolean executeInsert(
            String sql,
            int userId,
            int targetId) throws SQLException {

        try {

            return executeUpdate(
                sql, userId, targetId
            );

        } catch (SQLException e) {

            // MySQL duplicate unique-key error

            if (e.getErrorCode() == 1062) {

                return false;
            }

            throw e;
        }
    }


    // COMMON UPDATE METHOD

    private boolean executeUpdate(
            String sql,
            int userId,
            int targetId) throws SQLException {

        try (Connection con = getConnection();
             PreparedStatement ps =
                 con.prepareStatement(sql)) {

            ps.setInt(1, userId);
            ps.setInt(2, targetId);

            return ps.executeUpdate() > 0;
        }
    }


    // COMMON GET IDS METHOD

    private Set<Integer> getIds(
            String sql,
            int userId) throws SQLException {

        Set<Integer> ids = new HashSet<>();

        try (Connection con = getConnection();
             PreparedStatement ps =
                 con.prepareStatement(sql)) {

            ps.setInt(1, userId);

            try (ResultSet rs = ps.executeQuery()) {

                while (rs.next()) {

                    ids.add(rs.getInt(1));
                }
            }
        }

        return ids;
    }


    // RESULTSET TO FAVOURITE FOOD OBJECT

    private FavouriteFood mapFood(
            ResultSet rs) throws SQLException {

        FavouriteFood food = new FavouriteFood();

        food.setFavouriteId(
            rs.getInt("FavouriteID")
        );

        food.setMenuId(
            rs.getInt("MenuID")
        );

        food.setRestaurantId(
            rs.getInt("RestaurantID")
        );

        food.setItemName(
            rs.getString("ItemName")
        );

        food.setRestaurantName(
            rs.getString("RestaurantName")
        );

        food.setPrice(
            rs.getBigDecimal("Price")
        );

        food.setImagePath(
            rs.getString("ImagePath")
        );

        food.setAvailable(
            rs.getBoolean("IsAvailable")
        );

        food.setRestaurantActive(
            rs.getBoolean("IsActive")
        );

        food.setCreatedDate(
            rs.getTimestamp("CreatedDate")
        );

        return food;
    }
}