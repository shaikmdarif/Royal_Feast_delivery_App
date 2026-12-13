package com.food.util;

import java.nio.charset.StandardCharsets;
import java.security.MessageDigest;
import java.security.SecureRandom;
import java.util.Base64;

import com.food.model.User;

import jakarta.servlet.http.HttpSession;

public final class ReviewManagementSecurity {

    private static final String TOKEN_KEY =
            "reviewManagementCsrfToken";

    private static final SecureRandom RANDOM =
            new SecureRandom();

    private ReviewManagementSecurity() {
    }

    public static User getCustomer(
            HttpSession session
    ) {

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
                ? user : null;
    }


    public static String getToken(
            HttpSession session
    ) {

        synchronized (session) {

            String token = (String)
                    session.getAttribute(TOKEN_KEY);

            if (token == null) {

                byte[] bytes = new byte[32];

                RANDOM.nextBytes(bytes);

                token = Base64.getUrlEncoder()
                        .withoutPadding()
                        .encodeToString(bytes);

                session.setAttribute(TOKEN_KEY, token);
            }

            return token;
        }
    }


    public static boolean validateToken(
            HttpSession session,
            String submittedToken
    ) {

        if (session == null
                || submittedToken == null) {

            return false;
        }

        String expectedToken = (String)
                session.getAttribute(TOKEN_KEY);

        if (expectedToken == null) {
            return false;
        }

        return MessageDigest.isEqual(
                expectedToken.getBytes(
                        StandardCharsets.UTF_8
                ),
                submittedToken.getBytes(
                        StandardCharsets.UTF_8
                )
        );
    }


    public static boolean isValidType(String type) {

        return "FOOD".equals(type)
                || "RESTAURANT".equals(type);
    }


    public static int parsePositiveId(String value) {

        int id = Integer.parseInt(value);

        if (id <= 0) {
            throw new NumberFormatException();
        }

        return id;
    }


    // Prevent HTML injection and stored XSS

    public static String esc(String value) {

        if (value == null) {
            return "";
        }

        return value.replace("&", "&amp;")
                .replace("<", "&lt;")
                .replace(">", "&gt;")
                .replace("\"", "&quot;")
                .replace("'", "&#39;");
    }
}