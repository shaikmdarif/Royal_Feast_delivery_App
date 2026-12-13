package com.food.controller;

import java.io.IOException;
import java.sql.SQLException;

import com.food.dao.CouponDAO;
import com.food.daoimpl.CouponDAOImpl;
import com.food.model.User;
import com.food.util.CouponSecurity;

import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.*;

@WebServlet("/coupons")
public class CouponServlet extends HttpServlet {

    private static final long serialVersionUID = 1L;

    private final CouponDAO couponDAO =
        new CouponDAOImpl();

    @Override
    protected void doGet(
            HttpServletRequest request,
            HttpServletResponse response)
            throws ServletException, IOException {

        HttpSession session =
            request.getSession(false);

        User user = CouponSecurity.getCustomer(session);

        if (user == null) {

            response.sendRedirect(
                request.getContextPath() + "/login"
            );

            return;
        }

        response.setHeader(
            "Cache-Control",
            "no-store"
        );

        try {

            request.setAttribute(
                "coupons",
                couponDAO.getActiveCoupons()
            );

            request.setAttribute(
                "couponToken",
                CouponSecurity.getToken(session)
            );

            request.getRequestDispatcher(
                "/WEB-INF/views/coupons.jsp"
            ).forward(request, response);

        } catch (SQLException e) {

            log("Unable to load coupons", e);

            response.sendError(
                500,
                "Unable to retrieve available offers."
            );
        }
    }
}