
package com.food.model;

import java.util.ArrayList;
import java.util.List;

public class OrderHistory {

    private Order order;

    private String restaurantName;

    private List<OrderHistoryItem> items =
        new ArrayList<>();

    public OrderHistory() {
    }

    public OrderHistory(
            Order order,
            String restaurantName) {

        this.order = order;
        this.restaurantName = restaurantName;
    }

    public Order getOrder() {
        return order;
    }

    public void setOrder(Order order) {
        this.order = order;
    }

    public String getRestaurantName() {
        return restaurantName;
    }

    public void setRestaurantName(
            String restaurantName) {

        this.restaurantName = restaurantName;
    }

    public List<OrderHistoryItem> getItems() {
        return items;
    }

    public void setItems(
            List<OrderHistoryItem> items) {

        this.items = items;
    }

    public void addItem(OrderHistoryItem item) {
        items.add(item);
    }

    public int getTotalQuantity() {

        int total = 0;

        for (OrderHistoryItem item : items) {

            total += item.getQuantity();
        }

        return total;
    }
}
