package com.lca.dao;

import com.lca.model.Student;
import com.lca.util.DBUtil;

import java.sql.*;
import java.util.ArrayList;
import java.util.List;

/**
 * StudentDAO - JDBC operations for student data.
 */
public class StudentDAO {

    /** Insert a student record (called within a transaction). */
    public void insertStudent(Connection conn, int userId, String course, double cgpa, String phone) throws SQLException {
        String sql = "INSERT INTO students (user_id, course, cgpa, phone) VALUES (?, ?, ?, ?)";
        try (PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, userId);
            ps.setString(2, course);
            ps.setDouble(3, cgpa);
            ps.setString(4, phone);
            ps.executeUpdate();
        }
    }

    /** Find student by user_id (joins users table). */
    public Student findByUserId(int userId) throws SQLException {
        String sql = "SELECT s.*, u.name, u.email FROM students s " +
                     "JOIN users u ON s.user_id = u.user_id WHERE s.user_id = ?";
        try (Connection conn = DBUtil.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, userId);
            try (ResultSet rs = ps.executeQuery()) {
                if (rs.next()) return mapRow(rs);
            }
        }
        return null;
    }

    /** Find student by student_id. */
    public Student findById(int studentId) throws SQLException {
        String sql = "SELECT s.*, u.name, u.email FROM students s " +
                     "JOIN users u ON s.user_id = u.user_id WHERE s.student_id = ?";
        try (Connection conn = DBUtil.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, studentId);
            try (ResultSet rs = ps.executeQuery()) {
                if (rs.next()) return mapRow(rs);
            }
        }
        return null;
    }

    /** All students for admin view. */
    public List<Student> findAll() throws SQLException {
        List<Student> list = new ArrayList<>();
        String sql = "SELECT s.*, u.name, u.email FROM students s JOIN users u ON s.user_id = u.user_id ORDER BY s.student_id";
        try (Connection conn = DBUtil.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql);
             ResultSet rs = ps.executeQuery()) {
            while (rs.next()) list.add(mapRow(rs));
        }
        return list;
    }

    /** Update student profile. */
    public void updateProfile(int studentId, String course, double cgpa, String phone) throws SQLException {
        String sql = "UPDATE students SET course = ?, cgpa = ?, phone = ? WHERE student_id = ?";
        try (Connection conn = DBUtil.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setString(1, course);
            ps.setDouble(2, cgpa);
            ps.setString(3, phone);
            ps.setInt(4, studentId);
            ps.executeUpdate();
        }
    }

    /** Count total students. */
    public int count() throws SQLException {
        String sql = "SELECT COUNT(*) FROM students";
        try (Connection conn = DBUtil.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql);
             ResultSet rs = ps.executeQuery()) {
            if (rs.next()) return rs.getInt(1);
        }
        return 0;
    }

    private Student mapRow(ResultSet rs) throws SQLException {
        Student s = new Student();
        s.setStudentId(rs.getInt("student_id"));
        s.setUserId(rs.getInt("user_id"));
        s.setCourse(rs.getString("course"));
        s.setCgpa(rs.getDouble("cgpa"));
        s.setPhone(rs.getString("phone"));
        s.setName(rs.getString("name"));
        s.setEmail(rs.getString("email"));
        return s;
    }
}
