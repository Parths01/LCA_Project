package com.lca.dao;

import com.lca.model.Application;
import com.lca.util.DBUtil;

import java.sql.*;
import java.util.ArrayList;
import java.util.List;

/**
 * ApplicationDAO - JDBC DAO for internship applications.
 *
 * TRANSACTION: Apply for internship
 *   1. INSERT into applications
 *   2. INSERT into application_logs
 *   Uses commit() / rollback() explicitly.
 */
public class ApplicationDAO {

    /**
     * Apply for an internship - uses explicit transaction.
     * Prevents duplicate applications via UNIQUE(student_id, internship_id) constraint.
     */
    public void applyForInternship(int studentId, int internshipId) throws SQLException {
        Connection conn = null;
        try {
            conn = DBUtil.getConnection();
            conn.setAutoCommit(false);   // BEGIN TRANSACTION

            // Step 1: Check deadline
            String deadlineCheck = "SELECT deadline FROM internships WHERE internship_id = ?";
            try (PreparedStatement ps = conn.prepareStatement(deadlineCheck)) {
                ps.setInt(1, internshipId);
                try (ResultSet rs = ps.executeQuery()) {
                    if (rs.next()) {
                        Date deadline = rs.getDate("deadline");
                        if (deadline.before(new Date(System.currentTimeMillis()))) {
                            throw new SQLException("Application deadline has passed.");
                        }
                    }
                }
            }

            // Step 2: Insert into applications
            String insertApp = "INSERT INTO applications (student_id, internship_id, status) VALUES (?, ?, 'APPLIED')";
            int applicationId;
            try (PreparedStatement ps = conn.prepareStatement(insertApp, Statement.RETURN_GENERATED_KEYS)) {
                ps.setInt(1, studentId);
                ps.setInt(2, internshipId);
                ps.executeUpdate();
                try (ResultSet keys = ps.getGeneratedKeys()) {
                    if (keys.next()) {
                        applicationId = keys.getInt(1);
                    } else {
                        throw new SQLException("Failed to get application_id");
                    }
                }
            }

            // Step 3: Insert into application_logs
            String insertLog = "INSERT INTO application_logs (application_id, action) VALUES (?, 'APPLICATION SUBMITTED')";
            try (PreparedStatement ps = conn.prepareStatement(insertLog)) {
                ps.setInt(1, applicationId);
                ps.executeUpdate();
            }

            conn.commit();   // COMMIT TRANSACTION

        } catch (SQLException e) {
            if (conn != null) {
                try { conn.rollback(); } catch (SQLException ex) { ex.printStackTrace(); }
            }
            throw e;  // re-throw so servlet can handle
        } finally {
            DBUtil.close(conn);
        }
    }

    /** Get all applications for a student. */
    public List<Application> findByStudentId(int studentId) throws SQLException {
        List<Application> list = new ArrayList<>();
        String sql = "SELECT a.*, u.name AS student_name, u.email AS student_email, " +
                     "s.cgpa AS student_cgpa, i.role AS internship_role, c.company_name " +
                     "FROM applications a " +
                     "JOIN students s ON a.student_id = s.student_id " +
                     "JOIN users u ON s.user_id = u.user_id " +
                     "JOIN internships i ON a.internship_id = i.internship_id " +
                     "JOIN companies c ON i.company_id = c.company_id " +
                     "WHERE a.student_id = ? ORDER BY a.applied_date DESC";
        try (Connection conn = DBUtil.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, studentId);
            try (ResultSet rs = ps.executeQuery()) {
                while (rs.next()) list.add(mapRow(rs));
            }
        }
        return list;
    }

    /** All applications (admin view). */
    public List<Application> findAll() throws SQLException {
        List<Application> list = new ArrayList<>();
        String sql = "SELECT a.*, u.name AS student_name, u.email AS student_email, " +
                     "s.cgpa AS student_cgpa, i.role AS internship_role, c.company_name " +
                     "FROM applications a " +
                     "JOIN students s ON a.student_id = s.student_id " +
                     "JOIN users u ON s.user_id = u.user_id " +
                     "JOIN internships i ON a.internship_id = i.internship_id " +
                     "JOIN companies c ON i.company_id = c.company_id " +
                     "ORDER BY a.applied_date DESC";
        try (Connection conn = DBUtil.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql);
             ResultSet rs = ps.executeQuery()) {
            while (rs.next()) list.add(mapRow(rs));
        }
        return list;
    }

    /** Update application status (SHORTLISTED/REJECTED/SELECTED) with log. */
    public void updateStatus(int applicationId, String newStatus) throws SQLException {
        Connection conn = null;
        try {
            conn = DBUtil.getConnection();
            conn.setAutoCommit(false);

            String updateSql = "UPDATE applications SET status = ? WHERE application_id = ?";
            try (PreparedStatement ps = conn.prepareStatement(updateSql)) {
                ps.setString(1, newStatus);
                ps.setInt(2, applicationId);
                ps.executeUpdate();
            }

            String logSql = "INSERT INTO application_logs (application_id, action) VALUES (?, ?)";
            try (PreparedStatement ps = conn.prepareStatement(logSql)) {
                ps.setInt(1, applicationId);
                ps.setString(2, "STATUS CHANGED TO " + newStatus);
                ps.executeUpdate();
            }

            conn.commit();
        } catch (SQLException e) {
            if (conn != null) try { conn.rollback(); } catch (SQLException ex) { ex.printStackTrace(); }
            throw e;
        } finally {
            DBUtil.close(conn);
        }
    }

    /** Count applications by status. */
    public int countByStatus(String status) throws SQLException {
        String sql = "SELECT COUNT(*) FROM applications WHERE status = ?";
        try (Connection conn = DBUtil.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setString(1, status);
            try (ResultSet rs = ps.executeQuery()) {
                if (rs.next()) return rs.getInt(1);
            }
        }
        return 0;
    }

    /** Check if duplicate application exists. */
    public boolean exists(int studentId, int internshipId) throws SQLException {
        String sql = "SELECT COUNT(*) FROM applications WHERE student_id = ? AND internship_id = ?";
        try (Connection conn = DBUtil.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, studentId);
            ps.setInt(2, internshipId);
            try (ResultSet rs = ps.executeQuery()) {
                return rs.next() && rs.getInt(1) > 0;
            }
        }
    }

    private Application mapRow(ResultSet rs) throws SQLException {
        Application a = new Application();
        a.setApplicationId(rs.getInt("application_id"));
        a.setStudentId(rs.getInt("student_id"));
        a.setInternshipId(rs.getInt("internship_id"));
        a.setStatus(rs.getString("status"));
        a.setAppliedDate(rs.getTimestamp("applied_date"));
        a.setStudentName(rs.getString("student_name"));
        a.setStudentEmail(rs.getString("student_email"));
        a.setStudentCgpa(rs.getDouble("student_cgpa"));
        a.setInternshipRole(rs.getString("internship_role"));
        a.setCompanyName(rs.getString("company_name"));
        return a;
    }
}
