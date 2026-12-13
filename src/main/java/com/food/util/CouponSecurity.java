package com.food.util;

import java.security.SecureRandom;
import java.security.MessageDigest;

import java.nio.charset.StandardCharsets;
import java.util.Base64;

import com.food.model.User;

import jakarta.servlet.http.HttpSession;

public final class CouponSecurity {

    private static final SecureRandom RANDOM =
        new SecureRandom();

    private CouponSecurity() {
    }

    public static User getCustomer(HttpSession session) {

        if (session == null) {
            return null;
        }

        Object object =
            session.getAttribute("currentUser");

        if (!(object instanceof User)) {
            return null;
        }

        User user = (User) object;

        return "CUSTOMER".equals(user.getRole())
            ? user : null;
    }


    public static String getToken(HttpSession session) {

        synchronized (session) {

            String token = (String)
                session.getAttribute("couponCsrfToken");

            if (token == null) {

                byte[] bytes = new byte[32];

                RANDOM.nextBytes(bytes);

                token = Base64.getUrlEncoder()
                    .withoutPadding()
                    .encodeToString(bytes);

                session.setAttribute(
                    "couponCsrfToken",
                    token
                );
            }

            return token;
        }
    }


    public static boolean isValidToken(
            HttpSession session,
            String submittedToken) {

        if (session == null ||
            submittedToken == null) {

            return false;
        }

        String expectedToken = (String)
            session.getAttribute("couponCsrfToken");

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


    public static String escape(String value) {

        return value == null ? "" :

            value.replace("&", "&amp;")
                 .replace("<", "&lt;")
                 .replace(">", "&gt;")
                 .replace("\"", "&quot;")
                 .replace("'", "&#39;");
    }
}