package com.lca.util;

import org.mindrot.jbcrypt.BCrypt;

/**
 * PasswordUtil - BCrypt password hashing and verification.
 */
public class PasswordUtil {

    private static final int BCRYPT_ROUNDS = 10;

    /** Hash a plaintext password using BCrypt. */
    public static String hash(String plainText) {
        return BCrypt.hashpw(plainText, BCrypt.gensalt(BCRYPT_ROUNDS));
    }

    /** Verify a plaintext password against a BCrypt hash. */
    public static boolean verify(String plainText, String hashed) {
        return BCrypt.checkpw(plainText, hashed);
    }
}
