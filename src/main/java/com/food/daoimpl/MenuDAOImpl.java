package com.food.daoimpl;

import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;

import java.util.ArrayList;
import java.util.List;

import com.food.dao.MenuDAO;
import com.food.model.MenuItem;
import com.food.model.Category;
import com.food.util.DBConnection;

//import java.math.BigDecimal;

public class MenuDAOImpl implements MenuDAO {

    // 1. Get all food items
    @Override
    public List<MenuItem> getAllMenuItems() {

        List<MenuItem> menuList = new ArrayList<>();

        String sql = "SELECT * FROM menu";

        try (Connection con = DBConnection.getConnection();
             PreparedStatement ps = con.prepareStatement(sql);
             ResultSet rs = ps.executeQuery()) {

            while (rs.next()) {
                menuList.add(mapMenuItem(rs));
            }

        } catch (SQLException e) {
            e.printStackTrace();
        }

        return menuList;
    }

    // 2. Get food items by category
    @Override
    public List<MenuItem> getMenuByCategory(int categoryId) {

        List<MenuItem> menuList = new ArrayList<>();

        String sql = "SELECT * FROM menu WHERE CategoryID = ?";

        try (Connection con = DBConnection.getConnection();
             PreparedStatement ps = con.prepareStatement(sql)) {

            ps.setInt(1, categoryId);

            try (ResultSet rs = ps.executeQuery()) {

                while (rs.next()) {
                    menuList.add(mapMenuItem(rs));
                }
            }

        } catch (SQLException e) {
            e.printStackTrace();
        }

        return menuList;
    }

    // 3. Search food items by name
    @Override
    public List<MenuItem> searchMenu(String itemName) {

        List<MenuItem> menuList = new ArrayList<>();

        String sql = "SELECT * FROM menu WHERE ItemName LIKE ?";

        try (Connection con = DBConnection.getConnection();
             PreparedStatement ps = con.prepareStatement(sql)) {

            ps.setString(1, "%" + itemName + "%");

            try (ResultSet rs = ps.executeQuery()) {

                while (rs.next()) {
                    menuList.add(mapMenuItem(rs));
                }
            }

        } catch (SQLException e) {
            e.printStackTrace();
        }

        return menuList;
    }

    // 4. Get food by type (VEG / NON-VEG)
    @Override
    public List<MenuItem> getMenuByFoodType(String foodType) {

        List<MenuItem> menuList = new ArrayList<>();

        String sql = "SELECT * FROM menu WHERE FoodType = ?";

        try (Connection con = DBConnection.getConnection();
             PreparedStatement ps = con.prepareStatement(sql)) {

            ps.setString(1, foodType);

            try (ResultSet rs = ps.executeQuery()) {

                while (rs.next()) {
                    menuList.add(mapMenuItem(rs));
                }
            }

        } catch (SQLException e) {
            e.printStackTrace();
        }

        return menuList;
    }

    // 5. Get only available food items
    @Override
    public List<MenuItem> getAvailableMenuItems() {

        List<MenuItem> menuList = new ArrayList<>();

        String sql = "SELECT * FROM menu WHERE IsAvailable = 1";

        try (Connection con = DBConnection.getConnection();
             PreparedStatement ps = con.prepareStatement(sql);
             ResultSet rs = ps.executeQuery()) {

            while (rs.next()) {
                menuList.add(mapMenuItem(rs));
            }

        } catch (SQLException e) {
            e.printStackTrace();
        }

        return menuList;
    }

    // 6. Get all categories
    @Override
    public List<Category> getAllCategories() {

        List<Category> categoryList = new ArrayList<>();

        String sql = "SELECT * FROM category";

        try (Connection con = DBConnection.getConnection();
             PreparedStatement ps = con.prepareStatement(sql);
             ResultSet rs = ps.executeQuery()) {

            while (rs.next()) {

                Category category = new Category();

                category.setCategoryId(rs.getInt("CategoryID"));
                category.setCategoryName(rs.getString("CategoryName"));
                category.setDescription(rs.getString("Description"));

                categoryList.add(category);
            }

        } catch (SQLException e) {
            e.printStackTrace();
        }

        return categoryList;
    }

    // Common method to convert ResultSet into MenuItem
    private MenuItem mapMenuItem(ResultSet rs) throws SQLException {

        MenuItem item = new MenuItem();

        item.setMenuId(rs.getInt("MenuID"));
        item.setRestaurantId(rs.getInt("RestaurantID"));
        item.setItemName(rs.getString("ItemName"));
        item.setDescription(rs.getString("Description"));
        item.setPrice(rs.getBigDecimal("Price"));
        item.setAvailable(rs.getBoolean("IsAvailable"));
        item.setImagePath(rs.getString("ImagePath"));
        item.setCategoryId(rs.getInt("CategoryID"));
        item.setFoodType(rs.getString("FoodType"));

        return item;
    }
}
