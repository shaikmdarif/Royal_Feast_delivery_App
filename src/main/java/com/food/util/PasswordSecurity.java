package com.food.util;

import java.security.SecureRandom;
import java.security.MessageDigest;
import java.security.GeneralSecurityException;
import java.util.Base64;

import javax.crypto.SecretKeyFactory;
import javax.crypto.spec.PBEKeySpec;

public final class PasswordSecurity {

    private static final int ITERATIONS = 600000;

    private static final int SALT_LENGTH = 16;

    private static final int KEY_LENGTH = 256;

    private static final String ALGORITHM =
        "PBKDF2WithHmacSHA256";

    private static final String PREFIX = "pbkdf2_sha256";

    private static final SecureRandom RANDOM =
        new SecureRandom();

    private PasswordSecurity() {
    }

    // Generate secure password hash

    public static String hashPassword(String password) {

        if (password == null || password.isEmpty()) {

            throw new IllegalArgumentException(
                "Password cannot be empty."
            );
        }

        byte[] salt = new byte[SALT_LENGTH];

        RANDOM.nextBytes(salt);

        byte[] hash = deriveKey(
            password, salt, ITERATIONS
        );

        return PREFIX + "$"
            + ITERATIONS + "$"
            + Base64.getEncoder().encodeToString(salt)
            + "$"
            + Base64.getEncoder().encodeToString(hash);
    }


    // Check whether password is already hashed

    public static boolean isHashed(String storedPassword) {

        return storedPassword != null
            && storedPassword.startsWith(PREFIX + "$");
    }


    // Verify password against stored hash

    public static boolean verifyPassword(
            String password,
            String storedPassword) {

        if (password == null
                || storedPassword == null
                || !isHashed(storedPassword)) {

            return false;
        }

        try {

            String[] parts = storedPassword.split("\\$");

            if (parts.length != 4) {
                return false;
            }

            int iterations = Integer.parseInt(parts[1]);

            if (iterations < ITERATIONS
                    || iterations > 2000000) {

                return false;
            }

            byte[] salt = Base64.getDecoder()
                .decode(parts[2]);

            byte[] expectedHash = Base64.getDecoder()
                .decode(parts[3]);

            if (salt.length != SALT_LENGTH
                    || expectedHash.length != KEY_LENGTH / 8) {

                return false;
            }

            byte[] actualHash = deriveKey(
                password, salt, iterations
            );

            return MessageDigest.isEqual(
                expectedHash, actualHash
            );

        } catch (IllegalArgumentException e) {

            return false;
        }
    }


    // Internal key derivation

    private static byte[] deriveKey(
            String password,
            byte[] salt,
            int iterations) {

        PBEKeySpec spec = new PBEKeySpec(
            password.toCharArray(),
            salt,
            iterations,
            KEY_LENGTH
        );

        try {

            SecretKeyFactory factory =
                SecretKeyFactory.getInstance(ALGORITHM);

            return factory.generateSecret(spec)
                          .getEncoded();

        } catch (GeneralSecurityException e) {

            throw new IllegalStateException(
                "Password hashing failed.", e
            );

        } finally {

            spec.clearPassword();
        }
    }
}