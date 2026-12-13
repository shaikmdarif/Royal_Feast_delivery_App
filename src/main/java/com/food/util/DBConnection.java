package com.food.util;

import java.sql.Connection;
import java.sql.DriverManager;
import java.sql.SQLException;

public class DBConnection {

    private static final String URL =
        getConfig("DB_URL",
            "jdbc:mysql://localhost:3306/onlinefooddelivery");

    private static final String USERNAME =
        getConfig("DB_USERNAME", "root");

    private static final String PASSWORD =
        getConfig("DB_PASSWORD", null);

    private static String getConfig(
            String key, String defaultValue) {

        String value = System.getenv(key);

        if (value == null || value.isBlank()) {
            return defaultValue;
        }

        return value;
    }

    public static Connection getConnection() {

        try {

            if (PASSWORD == null) {
                throw new IllegalStateException(
                    "DB_PASSWORD environment variable is missing."
                );
            }

            Class.forName("com.mysql.cj.jdbc.Driver");

            Connection con = DriverManager.getConnection(
                URL, USERNAME, PASSWORD
            );

            System.out.println(
                "Database Connected Successfully!"
            );

            return con;

        } catch (ClassNotFoundException | SQLException e) {

            throw new IllegalStateException(
                "Unable to connect to Royal Feast database.", e
            );
        }
    }
}