package com.lca.dao;

import com.lca.model.Internship;
import com.lca.util.DBUtil;

import java.sql.*;
import java.util.ArrayList;
import java.util.List;

/**
 * InternshipDAO - JDBC operations for internship management.
 */
public class InternshipDAO {

    /** All internships (joined with company). */
    public List<Internship> findAll() throws SQLException {
        List<Internship> list = new ArrayList<>();
        String sql = "SELECT i.*, c.company_name, c.location, c.eligibility_cgpa " +
                     "FROM internships i JOIN companies c ON i.company_id = c.company_id " +
                     "ORDER BY i.internship_id";
        try (Connection conn = DBUtil.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql);
             ResultSet rs = ps.executeQuery()) {
            while (rs.next()) list.add(mapRow(rs));
        }
        return list;
    }

    /** Internships eligible for a student's CGPA (not yet applied, not past deadline). */
    public List<Internship> findEligibleForStudent(double cgpa, int studentId) throws SQLException {
        List<Internship> list = new ArrayList<>();
        String sql = "SELECT i.*, c.company_name, c.location, c.eligibility_cgpa " +
                     "FROM internships i JOIN companies c ON i.company_id = c.company_id " +
                     "WHERE c.eligibility_cgpa <= ? AND i.deadline >= CURDATE() " +
                     "AND i.internship_id NOT IN " +
                     "  (SELECT internship_id FROM applications WHERE student_id = ?) " +
                     "ORDER BY i.stipend DESC";
        try (Connection conn = DBUtil.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setDouble(1, cgpa);
            ps.setInt(2, studentId);
            try (ResultSet rs = ps.executeQuery()) {
                while (rs.next()) list.add(mapRow(rs));
            }
        }
        return list;
    }

    public Internship findById(int id) throws SQLException {
        String sql = "SELECT i.*, c.company_name, c.location, c.eligibility_cgpa " +
                     "FROM internships i JOIN companies c ON i.company_id = c.company_id " +
                     "WHERE i.internship_id = ?";
        try (Connection conn = DBUtil.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, id);
            try (ResultSet rs = ps.executeQuery()) {
                if (rs.next()) return mapRow(rs);
            }
        }
        return null;
    }

    public void insert(int companyId, String role, double stipend, String deadline) throws SQLException {
        String sql = "INSERT INTO internships (company_id, role, stipend, deadline) VALUES (?, ?, ?, ?)";
        try (Connection conn = DBUtil.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, companyId);
            ps.setString(2, role);
            ps.setDouble(3, stipend);
            ps.setString(4, deadline);
            ps.executeUpdate();
        }
    }

    public void update(int id, String role, double stipend, String deadline) throws SQLException {
        String sql = "UPDATE internships SET role = ?, stipend = ?, deadline = ? WHERE internship_id = ?";
        try (Connection conn = DBUtil.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setString(1, role);
            ps.setDouble(2, stipend);
            ps.setString(3, deadline);
            ps.setInt(4, id);
            ps.executeUpdate();
        }
    }

    public void delete(int id) throws SQLException {
        String sql = "DELETE FROM internships WHERE internship_id = ?";
        try (Connection conn = DBUtil.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, id);
            ps.executeUpdate();
        }
    }

    public int count() throws SQLException {
        String sql = "SELECT COUNT(*) FROM internships";
        try (Connection conn = DBUtil.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql);
             ResultSet rs = ps.executeQuery()) {
            if (rs.next()) return rs.getInt(1);
        }
        return 0;
    }

    private Internship mapRow(ResultSet rs) throws SQLException {
        Internship i = new Internship();
        i.setInternshipId(rs.getInt("internship_id"));
        i.setCompanyId(rs.getInt("company_id"));
        i.setRole(rs.getString("role"));
        i.setStipend(rs.getDouble("stipend"));
        i.setDeadline(rs.getDate("deadline"));
        i.setCreatedAt(rs.getTimestamp("created_at"));
        i.setCompanyName(rs.getString("company_name"));
        i.setLocation(rs.getString("location"));
        i.setEligibilityCgpa(rs.getDouble("eligibility_cgpa"));
        return i;
    }
}
