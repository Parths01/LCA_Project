package com.lca.util;

import java.sql.Connection;
import java.sql.DriverManager;
import java.sql.SQLException;

/**
 * DBUtil - JDBC Connection Utility
 * Provides database connections for the LCA system.
 * Uses DriverManager (simple pool approach for Tomcat).
 */
public class DBUtil {

    private static final String JDBC_URL      = "jdbc:mysql://localhost:3306/lca_db?useSSL=false&serverTimezone=Asia/Kolkata&allowPublicKeyRetrieval=true";
    private static final String JDBC_USER     = "root";
    private static final String JDBC_PASSWORD = "Parth123";
    private static final String JDBC_DRIVER   = "com.mysql.cj.jdbc.Driver";

    static {
        try {
            Class.forName(JDBC_DRIVER);
        } catch (ClassNotFoundException e) {
            throw new RuntimeException("MySQL JDBC Driver not found!", e);
        }
    }

    /**
     * Returns a new JDBC connection.
     * Caller is responsible for closing the connection.
     */
    public static Connection getConnection() throws SQLException {
        return DriverManager.getConnection(JDBC_URL, JDBC_USER, JDBC_PASSWORD);
    }

    /**
     * Safely close a connection (null-safe).
     */
    public static void close(Connection conn) {
        if (conn != null) {
            try {
                conn.close();
            } catch (SQLException e) {
                e.printStackTrace();
            }
        }
    }
}
