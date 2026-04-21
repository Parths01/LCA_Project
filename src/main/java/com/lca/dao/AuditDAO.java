package com.lca.dao;

import com.lca.model.AuditLog;
import com.lca.util.DBUtil;

import java.sql.*;
import java.util.ArrayList;
import java.util.List;
import java.util.Map;
import java.util.HashMap;

/**
 * AuditDAO - Logs suspicious activities and system events.
 */
public class AuditDAO {

    public void log(Integer userId, String action, String ipAddress, String userAgent) {
        String sql = "INSERT INTO audit_logs (user_id, action, ip_address, user_agent) VALUES (?, ?, ?, ?)";
        try (Connection conn = DBUtil.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            if (userId != null) ps.setInt(1, userId);
            else ps.setNull(1, Types.INTEGER);
            ps.setString(2, action);
            ps.setString(3, ipAddress);
            ps.setString(4, userAgent);
            ps.executeUpdate();
        } catch (SQLException e) {
            e.printStackTrace();  // Don't let audit failure crash the app
        }
    }

    /** Get all suspicious activity logs (tab switches etc). */
    public List<AuditLog> findSuspiciousLogs() throws SQLException {
        List<AuditLog> list = new ArrayList<>();
        String sql = "SELECT al.*, u.name AS user_name FROM audit_logs al " +
                     "LEFT JOIN users u ON al.user_id = u.user_id " +
                     "WHERE al.action LIKE '%TAB_SWITCH%' OR al.action LIKE '%MULTIPLE_LOGIN%' " +
                     "OR al.action LIKE '%SESSION_HIJACK%' " +
                     "ORDER BY al.log_time DESC";
        try (Connection conn = DBUtil.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql);
             ResultSet rs = ps.executeQuery()) {
            while (rs.next()) list.add(mapRow(rs));
        }
        return list;
    }

    /** Get all audit logs for report. */
    public List<AuditLog> findAll() throws SQLException {
        List<AuditLog> list = new ArrayList<>();
        String sql = "SELECT al.*, u.name AS user_name FROM audit_logs al " +
                     "LEFT JOIN users u ON al.user_id = u.user_id " +
                     "ORDER BY al.log_time DESC LIMIT 200";
        try (Connection conn = DBUtil.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql);
             ResultSet rs = ps.executeQuery()) {
            while (rs.next()) list.add(mapRow(rs));
        }
        return list;
    }

    /** Report: Students selected per company. */
    public List<Map<String, Object>> getSelectedPerCompany() throws SQLException {
        List<Map<String, Object>> result = new ArrayList<>();
        String sql = "SELECT c.company_name, COUNT(a.application_id) AS selected_count " +
                     "FROM applications a " +
                     "JOIN internships i ON a.internship_id = i.internship_id " +
                     "JOIN companies c ON i.company_id = c.company_id " +
                     "WHERE a.status = 'SELECTED' " +
                     "GROUP BY c.company_id, c.company_name ORDER BY selected_count DESC";
        try (Connection conn = DBUtil.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql);
             ResultSet rs = ps.executeQuery()) {
            while (rs.next()) {
                Map<String, Object> row = new HashMap<>();
                row.put("companyName", rs.getString("company_name"));
                row.put("selectedCount", rs.getInt("selected_count"));
                result.add(row);
            }
        }
        return result;
    }

    /** Report: Internship-wise application count. */
    public List<Map<String, Object>> getApplicationCountPerInternship() throws SQLException {
        List<Map<String, Object>> result = new ArrayList<>();
        String sql = "SELECT c.company_name, i.role, COUNT(a.application_id) AS app_count " +
                     "FROM applications a " +
                     "JOIN internships i ON a.internship_id = i.internship_id " +
                     "JOIN companies c ON i.company_id = c.company_id " +
                     "GROUP BY i.internship_id, c.company_name, i.role ORDER BY app_count DESC";
        try (Connection conn = DBUtil.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql);
             ResultSet rs = ps.executeQuery()) {
            while (rs.next()) {
                Map<String, Object> row = new HashMap<>();
                row.put("companyName", rs.getString("company_name"));
                row.put("role", rs.getString("role"));
                row.put("appCount", rs.getInt("app_count"));
                result.add(row);
            }
        }
        return result;
    }

    /** Report: Question-wise performance analysis. */
    public List<Map<String, Object>> getQuestionPerformance(int examId) throws SQLException {
        List<Map<String, Object>> result = new ArrayList<>();
        String sql = "SELECT q.question_text, q.marks, " +
                     "COUNT(a.answer_id) AS attempted, " +
                     "SUM(CASE WHEN a.marks_awarded > 0 THEN 1 ELSE 0 END) AS correct_count " +
                     "FROM questions q " +
                     "LEFT JOIN answers a ON q.question_id = a.question_id " +
                     "WHERE q.exam_id = ? AND q.type = 'MCQ' " +
                     "GROUP BY q.question_id, q.question_text, q.marks";
        try (Connection conn = DBUtil.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, examId);
            try (ResultSet rs = ps.executeQuery()) {
                while (rs.next()) {
                    Map<String, Object> row = new HashMap<>();
                    row.put("questionText", rs.getString("question_text"));
                    row.put("marks", rs.getInt("marks"));
                    row.put("attempted", rs.getInt("attempted"));
                    int correct = rs.getInt("correct_count");
                    int attempted = rs.getInt("attempted");
                    row.put("correctCount", correct);
                    row.put("accuracy", attempted > 0 ? (correct * 100.0 / attempted) : 0);
                    result.add(row);
                }
            }
        }
        return result;
    }

    /** Insert/update session tracking. */
    public void trackSession(String sessionId, int userId, String ip, String userAgent) {
        String sql = "INSERT INTO session_tracking (session_id, user_id, ip_address, user_agent, last_activity) " +
                     "VALUES (?, ?, ?, ?, NOW()) ON DUPLICATE KEY UPDATE last_activity = NOW()";
        try (Connection conn = DBUtil.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setString(1, sessionId);
            ps.setInt(2, userId);
            ps.setString(3, ip);
            ps.setString(4, userAgent);
            ps.executeUpdate();
        } catch (SQLException e) {
            e.printStackTrace();
        }
    }

    public void removeSession(String sessionId) {
        String sql = "DELETE FROM session_tracking WHERE session_id = ?";
        try (Connection conn = DBUtil.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setString(1, sessionId);
            ps.executeUpdate();
        } catch (SQLException e) {
            e.printStackTrace();
        }
    }

    private AuditLog mapRow(ResultSet rs) throws SQLException {
        AuditLog al = new AuditLog();
        al.setLogId(rs.getInt("log_id"));
        al.setUserId(rs.getInt("user_id"));
        al.setAction(rs.getString("action"));
        al.setIpAddress(rs.getString("ip_address"));
        al.setUserAgent(rs.getString("user_agent"));
        al.setLogTime(rs.getTimestamp("log_time"));
        al.setUserName(rs.getString("user_name"));
        return al;
    }
}
