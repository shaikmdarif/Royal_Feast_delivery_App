
package com.food.model;

import java.math.BigDecimal;

public class OrderHistoryItem {

    private int menuId;
    private String itemName;
    private String imagePath;
    private int quantity;
    private BigDecimal itemTotal;

    public OrderHistoryItem() {
    }

    public OrderHistoryItem(
            int menuId,
            String itemName,
            String imagePath,
            int quantity,
            BigDecimal itemTotal) {

        this.menuId = menuId;
        this.itemName = itemName;
        this.imagePath = imagePath;
        this.quantity = quantity;
        this.itemTotal = itemTotal;
    }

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

    public String getImagePath() {
        return imagePath;
    }

    public void setImagePath(String imagePath) {
        this.imagePath = imagePath;
    }

    public int getQuantity() {
        return quantity;
    }

    public void setQuantity(int quantity) {
        this.quantity = quantity;
    }

    public BigDecimal getItemTotal() {
        return itemTotal;
    }

    public void setItemTotal(BigDecimal itemTotal) {
        this.itemTotal = itemTotal;
    }
}
