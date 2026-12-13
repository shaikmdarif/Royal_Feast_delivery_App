package com.food.model;

import java.math.BigDecimal;
import java.sql.Timestamp;

public class FavouriteFood {

    private int favouriteId;
    private int menuId;
    private int restaurantId;

    private String itemName;
    private String restaurantName;
    private String imagePath;

    private BigDecimal price;

    private boolean available;
    private boolean restaurantActive;

    private Timestamp createdDate;

    public FavouriteFood() {
    }

    public int getFavouriteId() {
        return favouriteId;
    }

    public void setFavouriteId(int favouriteId) {
        this.favouriteId = favouriteId;
    }

    public int getMenuId() {
        return menuId;
    }

    public void setMenuId(int menuId) {
        this.menuId = menuId;
    }

    public int getRestaurantId() {
        return restaurantId;
    }

    public void setRestaurantId(int restaurantId) {
        this.restaurantId = restaurantId;
    }

    public String getItemName() {
        return itemName;
    }

    public void setItemName(String itemName) {
        this.itemName = itemName;
    }

    public String getRestaurantName() {
        return restaurantName;
    }

    public void setRestaurantName(String restaurantName) {
        this.restaurantName = restaurantName;
    }

    public String getImagePath() {
        return imagePath;
    }

    public void setImagePath(String imagePath) {
        this.imagePath = imagePath;
    }

    public BigDecimal getPrice() {
        return price;
    }

    public void setPrice(BigDecimal price) {
        this.price = price;
    }

    public boolean isAvailable() {
        return available;
    }

    public void setAvailable(boolean available) {
        this.available = available;
    }

    public boolean isRestaurantActive() {
        return restaurantActive;
    }

    public void setRestaurantActive(boolean restaurantActive) {
        this.restaurantActive = restaurantActive;
    }

    public Timestamp getCreatedDate() {
        return createdDate;
    }

    public void setCreatedDate(Timestamp createdDate) {
        this.createdDate = createdDate;
    }

    public boolean isOrderable() {

        return available
            && restaurantActive
            && price != null
            && price.signum() > 0;
    }
}