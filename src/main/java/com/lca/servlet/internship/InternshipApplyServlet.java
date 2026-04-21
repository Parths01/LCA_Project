package com.lca.servlet.internship;

import com.lca.dao.ApplicationDAO;
import com.lca.dao.StudentDAO;
import com.lca.model.Student;
import com.lca.model.User;

import javax.servlet.*;
import javax.servlet.http.*;
import java.io.IOException;
import java.sql.SQLIntegrityConstraintViolationException;

/**
 * InternshipApplyServlet - Handles student application for internship.
 * Uses ApplicationDAO transaction (commit/rollback).
 * Prevents duplicate applications.
 * Checks deadline before applying.
 */
public class InternshipApplyServlet extends HttpServlet {

    private final ApplicationDAO applicationDAO = new ApplicationDAO();
    private final StudentDAO     studentDAO     = new StudentDAO();

    @Override
    protected void doPost(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException {

        User   user         = (User) req.getSession().getAttribute("user");
        String internshipIdStr = req.getParameter("internshipId");

        if (internshipIdStr == null || internshipIdStr.isEmpty()) {
            resp.sendRedirect(req.getContextPath() + "/student/internships?error=invalid");
            return;
        }

        int internshipId = Integer.parseInt(internshipIdStr);

        try {
            Student student = studentDAO.findByUserId(user.getUserId());

            // Check duplicate (double-safety before DB UNIQUE constraint)
            if (applicationDAO.exists(student.getStudentId(), internshipId)) {
                resp.sendRedirect(req.getContextPath() + "/student/internships?error=duplicate");
                return;
            }

            // Transactional apply
            applicationDAO.applyForInternship(student.getStudentId(), internshipId);
            resp.sendRedirect(req.getContextPath() + "/student/dashboard?msg=applied");

        } catch (SQLIntegrityConstraintViolationException e) {
            // DB-level duplicate caught
            resp.sendRedirect(req.getContextPath() + "/student/internships?error=duplicate");
        } catch (Exception e) {
            String msg = e.getMessage();
            if (msg != null && msg.contains("deadline")) {
                resp.sendRedirect(req.getContextPath() + "/student/internships?error=deadline");
            } else {
                throw new ServletException(e);
            }
        }
    }
}
