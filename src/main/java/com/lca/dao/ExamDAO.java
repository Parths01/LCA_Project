package com.lca.dao;

import com.lca.model.Exam;
import com.lca.model.ExamAttempt;
import com.lca.model.Question;
import com.lca.model.Option;
import com.lca.util.DBUtil;

import java.sql.*;
import java.util.ArrayList;
import java.util.List;

/**
 * ExamDAO - JDBC DAO for exam operations.
 *
 * TRANSACTION: Exam Submission
 *   1. Save all answers (INSERT or UPDATE)
 *   2. Calculate total marks for MCQ
 *   3. UPDATE exam_attempts (score, status, end_time)
 *   Uses commit() / rollback().
 */
public class ExamDAO {

    /** Get exam details. */
    public Exam findById(int examId) throws SQLException {
        String sql = "SELECT * FROM exams WHERE exam_id = ?";
        try (Connection conn = DBUtil.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, examId);
            try (ResultSet rs = ps.executeQuery()) {
                if (rs.next()) return mapExam(rs);
            }
        }
        return null;
    }

    public List<Exam> findAll() throws SQLException {
        List<Exam> list = new ArrayList<>();
        String sql = "SELECT * FROM exams ORDER BY exam_id";
        try (Connection conn = DBUtil.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql);
             ResultSet rs = ps.executeQuery()) {
            while (rs.next()) list.add(mapExam(rs));
        }
        return list;
    }

    /** Get all questions for an exam with their options. */
    public List<Question> getQuestionsWithOptions(int examId) throws SQLException {
        List<Question> questions = new ArrayList<>();
        String qSql = "SELECT * FROM questions WHERE exam_id = ? ORDER BY question_id";
        try (Connection conn = DBUtil.getConnection();
             PreparedStatement ps = conn.prepareStatement(qSql)) {
            ps.setInt(1, examId);
            try (ResultSet rs = ps.executeQuery()) {
                while (rs.next()) {
                    Question q = mapQuestion(rs);
                    q.setOptions(getOptions(conn, q.getQuestionId()));
                    questions.add(q);
                }
            }
        }
        return questions;
    }

    private List<Option> getOptions(Connection conn, int questionId) throws SQLException {
        List<Option> opts = new ArrayList<>();
        String sql = "SELECT * FROM options WHERE question_id = ? ORDER BY option_id";
        try (PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, questionId);
            try (ResultSet rs = ps.executeQuery()) {
                while (rs.next()) {
                    Option o = new Option();
                    o.setOptionId(rs.getInt("option_id"));
                    o.setQuestionId(rs.getInt("question_id"));
                    o.setOptionText(rs.getString("option_text"));
                    o.setCorrect(rs.getBoolean("is_correct"));
                    opts.add(o);
                }
            }
        }
        return opts;
    }

    /** Start an exam attempt or resume existing one. */
    public ExamAttempt startOrResume(int userId, int examId) throws SQLException {
        // Check for existing IN_PROGRESS attempt
        String checkSql = "SELECT ea.*, e.exam_name, e.duration, e.total_marks, u.name AS student_name " +
                          "FROM exam_attempts ea JOIN exams e ON ea.exam_id = e.exam_id " +
                          "JOIN users u ON ea.user_id = u.user_id " +
                          "WHERE ea.user_id = ? AND ea.exam_id = ?";
        try (Connection conn = DBUtil.getConnection();
             PreparedStatement ps = conn.prepareStatement(checkSql)) {
            ps.setInt(1, userId);
            ps.setInt(2, examId);
            try (ResultSet rs = ps.executeQuery()) {
                if (rs.next()) {
                    return mapAttempt(rs);  // Resume existing
                }
            }
        }

        // Create new attempt
        String insertSql = "INSERT INTO exam_attempts (user_id, exam_id, status) VALUES (?, ?, 'IN_PROGRESS')";
        try (Connection conn = DBUtil.getConnection();
             PreparedStatement ps = conn.prepareStatement(insertSql)) {
            ps.setInt(1, userId);
            ps.setInt(2, examId);
            ps.executeUpdate();
        }
        return findAttempt(userId, examId);
    }

    public ExamAttempt findAttempt(int userId, int examId) throws SQLException {
        String sql = "SELECT ea.*, e.exam_name, e.duration, e.total_marks, u.name AS student_name " +
                     "FROM exam_attempts ea JOIN exams e ON ea.exam_id = e.exam_id " +
                     "JOIN users u ON ea.user_id = u.user_id " +
                     "WHERE ea.user_id = ? AND ea.exam_id = ?";
        try (Connection conn = DBUtil.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, userId);
            ps.setInt(2, examId);
            try (ResultSet rs = ps.executeQuery()) {
                if (rs.next()) return mapAttempt(rs);
            }
        }
        return null;
    }

    public ExamAttempt findAttemptById(int attemptId) throws SQLException {
        String sql = "SELECT ea.*, e.exam_name, e.duration, e.total_marks, u.name AS student_name " +
                     "FROM exam_attempts ea JOIN exams e ON ea.exam_id = e.exam_id " +
                     "JOIN users u ON ea.user_id = u.user_id " +
                     "WHERE ea.attempt_id = ?";
        try (Connection conn = DBUtil.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, attemptId);
            try (ResultSet rs = ps.executeQuery()) {
                if (rs.next()) return mapAttempt(rs);
            }
        }
        return null;
    }

    /** Auto-save a single answer (AJAX endpoint). */
    public void autoSaveAnswer(int attemptId, int questionId, Integer selectedOption, String descriptiveAnswer) throws SQLException {
        String sql = "INSERT INTO answers (attempt_id, question_id, selected_option, descriptive_answer) " +
                     "VALUES (?, ?, ?, ?) " +
                     "ON DUPLICATE KEY UPDATE selected_option = VALUES(selected_option), " +
                     "descriptive_answer = VALUES(descriptive_answer)";
        try (Connection conn = DBUtil.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, attemptId);
            ps.setInt(2, questionId);
            if (selectedOption != null) ps.setInt(3, selectedOption);
            else ps.setNull(3, Types.INTEGER);
            ps.setString(4, descriptiveAnswer);
            ps.executeUpdate();
        }
    }

    /**
     * Submit exam - TRANSACTION:
     * 1. Evaluate MCQ answers
     * 2. Update marks_awarded in answers
     * 3. Update exam_attempts with total score, status, end_time
     */
    public double submitExam(int attemptId, String submitStatus) throws SQLException {
        Connection conn = null;
        double totalScore = 0;
        try {
            conn = DBUtil.getConnection();
            conn.setAutoCommit(false);

            // Step 1: Auto-evaluate MCQ answers
            String evalSql = "UPDATE answers a " +
                             "JOIN questions q ON a.question_id = q.question_id " +
                             "JOIN options o ON a.selected_option = o.option_id " +
                             "SET a.marks_awarded = CASE WHEN o.is_correct = TRUE THEN q.marks ELSE 0 END " +
                             "WHERE a.attempt_id = ? AND q.type = 'MCQ'";
            try (PreparedStatement ps = conn.prepareStatement(evalSql)) {
                ps.setInt(1, attemptId);
                ps.executeUpdate();
            }

            // Step 2: Calculate total MCQ score
            String scoreSql = "SELECT COALESCE(SUM(marks_awarded), 0) FROM answers WHERE attempt_id = ?";
            try (PreparedStatement ps = conn.prepareStatement(scoreSql)) {
                ps.setInt(1, attemptId);
                try (ResultSet rs = ps.executeQuery()) {
                    if (rs.next()) totalScore = rs.getDouble(1);
                }
            }

            // Step 3: Update exam_attempts
            String updateSql = "UPDATE exam_attempts SET status = ?, end_time = NOW(), score = ? WHERE attempt_id = ?";
            try (PreparedStatement ps = conn.prepareStatement(updateSql)) {
                ps.setString(1, submitStatus);
                ps.setDouble(2, totalScore);
                ps.setInt(3, attemptId);
                ps.executeUpdate();
            }

            conn.commit();

        } catch (SQLException e) {
            if (conn != null) try { conn.rollback(); } catch (SQLException ex) { ex.printStackTrace(); }
            throw e;
        } finally {
            DBUtil.close(conn);
        }
        return totalScore;
    }

    /** Exam rank list for report. */
    public List<ExamAttempt> getRankList(int examId) throws SQLException {
        List<ExamAttempt> list = new ArrayList<>();
        String sql = "SELECT ea.*, e.exam_name, e.duration, e.total_marks, u.name AS student_name " +
                     "FROM exam_attempts ea JOIN exams e ON ea.exam_id = e.exam_id " +
                     "JOIN users u ON ea.user_id = u.user_id " +
                     "WHERE ea.exam_id = ? AND ea.status IN ('SUBMITTED','AUTO_SUBMITTED') " +
                     "ORDER BY ea.score DESC";
        try (Connection conn = DBUtil.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, examId);
            try (ResultSet rs = ps.executeQuery()) {
                while (rs.next()) list.add(mapAttempt(rs));
            }
        }
        return list;
    }

    private Exam mapExam(ResultSet rs) throws SQLException {
        Exam e = new Exam();
        e.setExamId(rs.getInt("exam_id"));
        e.setExamName(rs.getString("exam_name"));
        e.setDuration(rs.getInt("duration"));
        e.setStartTime(rs.getTimestamp("start_time"));
        e.setEndTime(rs.getTimestamp("end_time"));
        e.setTotalMarks(rs.getInt("total_marks"));
        return e;
    }

    private Question mapQuestion(ResultSet rs) throws SQLException {
        Question q = new Question();
        q.setQuestionId(rs.getInt("question_id"));
        q.setExamId(rs.getInt("exam_id"));
        q.setQuestionText(rs.getString("question_text"));
        q.setType(rs.getString("type"));
        q.setMarks(rs.getInt("marks"));
        return q;
    }

    private ExamAttempt mapAttempt(ResultSet rs) throws SQLException {
        ExamAttempt ea = new ExamAttempt();
        ea.setAttemptId(rs.getInt("attempt_id"));
        ea.setUserId(rs.getInt("user_id"));
        ea.setExamId(rs.getInt("exam_id"));
        ea.setStartTime(rs.getTimestamp("start_time"));
        ea.setEndTime(rs.getTimestamp("end_time"));
        ea.setStatus(rs.getString("status"));
        ea.setScore(rs.getDouble("score"));
        ea.setExamName(rs.getString("exam_name"));
        ea.setDuration(rs.getInt("duration"));
        ea.setTotalMarks(rs.getInt("total_marks"));
        ea.setStudentName(rs.getString("student_name"));
        return ea;
    }
}
