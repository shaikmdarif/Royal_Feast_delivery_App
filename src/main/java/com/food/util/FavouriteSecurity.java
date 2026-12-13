package com.food.util;

import java.security.SecureRandom;
import java.security.MessageDigest;
import java.nio.charset.StandardCharsets;
import java.util.Base64;

import com.food.model.User;

import jakarta.servlet.http.HttpSession;

public final class FavouriteSecurity {

    private static final SecureRandom RANDOM =
        new SecureRandom();

    private static final String TOKEN_KEY =
        "favouriteCsrfToken";

    private FavouriteSecurity() {
    }


    // GET LOGGED-IN CUSTOMER

    public static User getCustomer(
            HttpSession session) {

        if (session == null) {

            return null;
        }

        Object value =
            session.getAttribute("currentUser");

        if (!(value instanceof User)) {

            return null;
        }

        User user = (User) value;

        return "CUSTOMER".equals(user.getRole())
            ? user
            : null;
    }


    // GENERATE SECURITY TOKEN

    public static String getToken(
            HttpSession session) {

        synchronized (session) {

            String token = (String)
                session.getAttribute(TOKEN_KEY);

            if (token == null) {

                byte[] bytes = new byte[32];

                RANDOM.nextBytes(bytes);

                token = Base64.getUrlEncoder()
                    .withoutPadding()
                    .encodeToString(bytes);

                session.setAttribute(
                    TOKEN_KEY, token
                );
            }

            return token;
        }
    }


    // VALIDATE SECURITY TOKEN

    public static boolean isValidToken(
            HttpSession session,
            String submittedToken) {

        if (session == null ||
            submittedToken == null) {

            return false;
        }

        String savedToken = (String)
            session.getAttribute(TOKEN_KEY);

        if (savedToken == null) {

            return false;
        }

        return MessageDigest.isEqual(

            savedToken.getBytes(
                StandardCharsets.UTF_8
            ),

            submittedToken.getBytes(
                StandardCharsets.UTF_8
            )
        );
    }


    // PREVENT HTML INJECTION

    public static String escape(String value) {

        if (value == null) {

            return "";
        }

        return value
            .replace("&", "&amp;")
            .replace("<", "&lt;")
            .replace(">", "&gt;")
            .replace("\"", "&quot;")
            .replace("'", "&#39;");
    }
}