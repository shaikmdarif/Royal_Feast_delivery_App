package com.food.util;

import java.util.UUID;
import java.nio.charset.StandardCharsets;
import java.security.MessageDigest;

import com.food.model.User;

import jakarta.servlet.http.HttpSession;

public final class ReviewSecurity {

    private ReviewSecurity() {
    }


    // ==========================================
    // GET AUTHENTICATED CUSTOMER
    // ==========================================

    public static User getCustomer(
            HttpSession session) {

        if (session == null) {
            return null;
        }

        Object obj =
            session.getAttribute("currentUser");

        if (!(obj instanceof User)) {
            return null;
        }

        User user = (User) obj;

        return "CUSTOMER".equals(user.getRole())
            ? user
            : null;
    }


    // ==========================================
    // GENERATE CSRF TOKEN
    // ==========================================

    public static String getToken(
            HttpSession session) {

        synchronized (session) {

            String token = (String)
                session.getAttribute("reviewToken");

            if (token == null) {

                token = UUID.randomUUID().toString();

                session.setAttribute(
                    "reviewToken", token
                );
            }

            return token;
        }
    }


    // ==========================================
    // VALIDATE CSRF TOKEN
    // ==========================================

    public static boolean validToken(
            HttpSession session,
            String submittedToken) {

        if (session == null ||
            submittedToken == null) {

            return false;
        }

        String storedToken = (String)
            session.getAttribute("reviewToken");

        if (storedToken == null) {
            return false;
        }

        return MessageDigest.isEqual(

            storedToken.getBytes(
                StandardCharsets.UTF_8
            ),

            submittedToken.getBytes(
                StandardCharsets.UTF_8
            )
        );
    }


    // ==========================================
    // VALIDATE TYPE
    // ==========================================

    public static boolean validType(String type) {

        return "RESTAURANT".equals(type) ||
               "FOOD".equals(type);
    }


    // ==========================================
    // VALIDATE POSITIVE INTEGER
    // ==========================================

    public static int positiveId(String value) {

        try {

            int id = Integer.parseInt(value);

            return id > 0 ? id : -1;

        } catch (NumberFormatException e) {

            return -1;
        }
    }


    // ==========================================
    // PREVENT HTML INJECTION
    // ==========================================

    public static String escape(String value) {

        return value == null ? "" :

            value.replace("&", "&amp;")
                 .replace("<", "&lt;")
                 .replace(">", "&gt;")
                 .replace("\"", "&quot;")
                 .replace("'", "&#39;");
    }
}