package com.food.controller;
import java.io.IOException;
import java.util.*;
import com.food.daoimpl.*;
import com.food.model.*;
import jakarta.servlet.*;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.*;
@WebServlet("/home")
public class HomeServlet extends HttpServlet {
 protected void doGet(HttpServletRequest req,HttpServletResponse res) throws ServletException,IOException {
  List<Restaurant> restaurants = new RestaurantDAOImpl().getActiveRestaurants();
  Set<Integer> ids = new HashSet<>();
  for(Restaurant r:restaurants) ids.add(r.getRestaurantId());
  MenuDAOImpl dao = new MenuDAOImpl();
  List<MenuItem> items = new ArrayList<>(dao.getAvailableMenuItems());
  items.removeIf(i -> !ids.contains(i.getRestaurantId()));
  req.setAttribute("restaurants",restaurants);
  req.setAttribute("items",items);
  req.setAttribute("categories",dao.getAllCategories());
  res.setHeader("Cache-Control","no-store");
  req.getRequestDispatcher("/WEB-INF/views/home.jsp").forward(req,res);
 }
}
