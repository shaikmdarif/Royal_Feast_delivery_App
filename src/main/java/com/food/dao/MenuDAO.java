
package com.food.dao;

import java.util.List;

import com.food.model.MenuItem;
import com.food.model.Category;

public interface MenuDAO {

    // 1. Get all food items
    List<MenuItem> getAllMenuItems();

    // 2. Get food items by category
    List<MenuItem> getMenuByCategory(int categoryId);

    // 3. Search food items by name
    List<MenuItem> searchMenu(String itemName);

    // 4. Filter vegetarian / non-vegetarian food
    List<MenuItem> getMenuByFoodType(String foodType);

    // 5. Get only available food items
    List<MenuItem> getAvailableMenuItems();

    // 6. Get all food categories
    List<Category> getAllCategories();
}
