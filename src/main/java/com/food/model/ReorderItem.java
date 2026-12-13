package com.food.model;

import java.math.BigDecimal;

public class ReorderItem {

    private int menuId;
    private String itemName;
    private int quantity;
    private BigDecimal previousItemTotal;
    private BigDecimal currentPrice;
    private boolean available;
    private String imagePath;

    // Default constructor

    public ReorderItem() {
    }

    // Getters and setters

    public int getMenuId() {
        return menuId;
    }

    public void setMenuId(int menuId) {
        this.menuId = menuId;
    }

    public String getItemName() {
        return itemName;
    }

    public void setItemName(String itemName) {
        this.itemName = itemName;
    }

    public int getQuantity() {
        return quantity;
    }

    public void setQuantity(int quantity) {
        this.quantity = quantity;
    }

    public BigDecimal getPreviousItemTotal() {
        return previousItemTotal;
    }

    public void setPreviousItemTotal(
            BigDecimal previousItemTotal) {

        this.previousItemTotal = previousItemTotal;
    }

    public BigDecimal getCurrentPrice() {
        return currentPrice;
    }

    public void setCurrentPrice(BigDecimal currentPrice) {
        this.currentPrice = currentPrice;
    }

    public boolean isAvailable() {
        return available;
    }

    public void setAvailable(boolean available) {
        this.available = available;
    }

    public String getImagePath() {
        return imagePath;
    }

    public void setImagePath(String imagePath) {
        this.imagePath = imagePath;
    }

    // Calculate current item total

    public BigDecimal getCurrentItemTotal() {

        return currentPrice.multiply(
            BigDecimal.valueOf(quantity)
        );
    }

    // Check whether price has changed

    public boolean isPriceChanged() {

        return getCurrentItemTotal()
            .compareTo(previousItemTotal) != 0;
    }
}