package com.food.model;

import java.math.BigDecimal;
import java.util.ArrayList;
import java.util.List;

public class ReorderDetails {

    private int orderId;
    private int userId;
    private int restaurantId;
    private String restaurantName;
    private String status;
    private boolean restaurantActive;
    private BigDecimal previousTotal;

    private List<ReorderItem> items =
        new ArrayList<>();

    public ReorderDetails() {
    }

    public int getOrderId() {
        return orderId;
    }

    public void setOrderId(int orderId) {
        this.orderId = orderId;
    }

    public int getUserId() {
        return userId;
    }

    public void setUserId(int userId) {
        this.userId = userId;
    }

    public int getRestaurantId() {
        return restaurantId;
    }

    public void setRestaurantId(int restaurantId) {
        this.restaurantId = restaurantId;
    }

    public String getRestaurantName() {
        return restaurantName;
    }

    public void setRestaurantName(
            String restaurantName) {

        this.restaurantName = restaurantName;
    }

    public String getStatus() {
        return status;
    }

    public void setStatus(String status) {
        this.status = status;
    }

    public boolean isRestaurantActive() {
        return restaurantActive;
    }

    public void setRestaurantActive(
            boolean restaurantActive) {

        this.restaurantActive = restaurantActive;
    }

    public BigDecimal getPreviousTotal() {
        return previousTotal;
    }

    public void setPreviousTotal(
            BigDecimal previousTotal) {

        this.previousTotal = previousTotal;
    }

    public List<ReorderItem> getItems() {
        return items;
    }

    public void setItems(List<ReorderItem> items) {
        this.items = items;
    }

    // Add an item to the list

    public void addItem(ReorderItem item) {
        items.add(item);
    }

    // Calculate current total amount

    public BigDecimal getCurrentTotal() {

        BigDecimal total = BigDecimal.ZERO;

        for (ReorderItem item : items) {

            total = total.add(
                item.getCurrentItemTotal()
            );
        }

        return total;
    }

    // Calculate total quantity

    public int getTotalQuantity() {

        int totalQuantity = 0;

        for (ReorderItem item : items) {
            totalQuantity += item.getQuantity();
        }

        return totalQuantity;
    }

    // Check whether any price changed

    public boolean hasPriceChanges() {

        for (ReorderItem item : items) {

            if (item.isPriceChanged()) {
                return true;
            }
        }

        return false;
    }

    // Check whether reorder is allowed

    public boolean canReorder() {

        if (!"DELIVERED".equals(status)) {
            return false;
        }

        if (!restaurantActive || items.isEmpty()) {
            return false;
        }

        for (ReorderItem item : items) {

            if (!item.isAvailable() ||
                item.getQuantity() < 1 ||
                item.getQuantity() > 99) {

                return false;
            }
        }

        return true;
    }
}