package com.lca.servlet.student;

import com.lca.dao.StudentDAO;
import com.lca.dao.UserDAO;
import com.lca.util.PasswordUtil;

import javax.servlet.*;
import javax.servlet.http.*;
import java.io.IOException;
import java.sql.Connection;

/**
 * RegisterServlet - Handles new student registration.
 * Transaction: INSERT users + INSERT students in one atomic operation.
 */
public class RegisterServlet extends HttpServlet {

    private final UserDAO    userDAO    = new UserDAO();
    private final StudentDAO studentDAO = new StudentDAO();

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException {
        req.getRequestDispatcher("/jsp/student/register.jsp").forward(req, resp);
    }

    @Override
    protected void doPost(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException {

        String name    = req.getParameter("name").trim();
        String email   = req.getParameter("email").trim();
        String password= req.getParameter("password");
        String course  = req.getParameter("course").trim();
        String cgpaStr = req.getParameter("cgpa");
        String phone   = req.getParameter("phone").trim();

        // Basic validation
        if (name.isEmpty() || email.isEmpty() || password.isEmpty() || cgpaStr.isEmpty()) {
            req.setAttribute("error", "All fields are required.");
            req.getRequestDispatcher("/jsp/student/register.jsp").forward(req, resp);
            return;
        }

        double cgpa;
        try {
            cgpa = Double.parseDouble(cgpaStr);
            if (cgpa < 0 || cgpa > 10) throw new NumberFormatException();
        } catch (NumberFormatException e) {
            req.setAttribute("error", "CGPA must be between 0 and 10.");
            req.getRequestDispatcher("/jsp/student/register.jsp").forward(req, resp);
            return;
        }

        // Check duplicate email
        try {
            if (userDAO.findByEmail(email) != null) {
                req.setAttribute("error", "Email already registered. Please login.");
                req.getRequestDispatcher("/jsp/student/register.jsp").forward(req, resp);
                return;
            }

            // Transaction: insert user + student
            com.lca.util.DBUtil.getConnection(); // warm up
            try (Connection conn = com.lca.util.DBUtil.getConnection()) {
                conn.setAutoCommit(false);
                try {
                    String hashedPwd = PasswordUtil.hash(password);
                    int userId = userDAO.insertUser(conn, name, email, hashedPwd, "STUDENT");
                    studentDAO.insertStudent(conn, userId, course, cgpa, phone);
                    conn.commit();
                } catch (Exception ex) {
                    conn.rollback();
                    throw ex;
                }
            }

            resp.sendRedirect(req.getContextPath() + "/jsp/auth/login.jsp?msg=registered");

        } catch (Exception e) {
            req.setAttribute("error", "Registration failed: " + e.getMessage());
            req.getRequestDispatcher("/jsp/student/register.jsp").forward(req, resp);
        }
    }
}
