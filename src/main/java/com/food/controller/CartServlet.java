package com.food.controller;
import java.io.IOException;
import java.util.*;
import java.math.BigDecimal;
import com.food.model.*;
import com.food.daoimpl.*;
import jakarta.servlet.*;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.*;
@WebServlet("/cart")
public class CartServlet extends HttpServlet {
 private boolean allowed(HttpSession s){return s!=null && s.getAttribute("currentUser") instanceof User && "CUSTOMER".equals(((User)s.getAttribute("currentUser")).getRole());}
 private Map<Integer,MenuItem> available(){Set<Integer> ids=new HashSet<>(); for(Restaurant r:new RestaurantDAOImpl().getActiveRestaurants())ids.add(r.getRestaurantId()); Map<Integer,MenuItem> result=new LinkedHashMap<>(); for(MenuItem i:new MenuDAOImpl().getAvailableMenuItems())if(ids.contains(i.getRestaurantId()))result.put(i.getMenuId(),i); return result;}
 @SuppressWarnings("unchecked") private Map<Integer,Integer> cart(HttpSession s){Map<Integer,Integer> c=(Map<Integer,Integer>)s.getAttribute("cart"); if(c==null){c=new LinkedHashMap<>();s.setAttribute("cart",c);}return c;}
 protected void doGet(HttpServletRequest req,HttpServletResponse res)throws ServletException,IOException{HttpSession s=req.getSession(false);if(!allowed(s)){res.sendRedirect(req.getContextPath()+"/login");return;} Map<Integer,MenuItem> items=available(); Map<Integer,Integer> quantities; synchronized(s){quantities=new LinkedHashMap<>(cart(s));} BigDecimal total=BigDecimal.ZERO; for(Map.Entry<Integer,Integer> e:quantities.entrySet()){MenuItem i=items.get(e.getKey());if(i!=null)total=total.add(i.getPrice().multiply(BigDecimal.valueOf(e.getValue())));} req.setAttribute("items",items);req.setAttribute("quantities",quantities);req.setAttribute("total",total);res.setHeader("Cache-Control","no-store");req.getRequestDispatcher("/WEB-INF/views/cart.jsp").forward(req,res);}
 protected void doPost(HttpServletRequest req,HttpServletResponse res)throws IOException{HttpSession s=req.getSession(false);if(!allowed(s)){res.sendRedirect(req.getContextPath()+"/login");return;} int id;try{id=Integer.parseInt(req.getParameter("menuId"));}catch(Exception e){res.sendError(400);return;} String action=req.getParameter("action"); Map<Integer,MenuItem> items=available(); synchronized(s){Map<Integer,Integer> c=cart(s);if("remove".equals(action)){c.remove(id);}else if("decrease".equals(action)){int n=c.getOrDefault(id,0);if(n<=1)c.remove(id);else c.put(id,n-1);}else if("add".equals(action)){MenuItem i=items.get(id);if(i==null){res.sendError(409,"Dish unavailable");return;}for(Integer existing:c.keySet()){MenuItem old=items.get(existing);if(old==null||old.getRestaurantId()!=i.getRestaurantId())
 {s.setAttribute("cartError",
		    "Your cart contains unavailable items or items from "
		    	    + "another restaurant. Please remove them first.");

		    	res.sendRedirect(req.getContextPath() + "/cart");
		    	return;}}c.put(id,Math.min(99,c.getOrDefault(id,0)+1));}else{res.sendError(400);return;}}res.sendRedirect(req.getContextPath()+"/cart");}
}
