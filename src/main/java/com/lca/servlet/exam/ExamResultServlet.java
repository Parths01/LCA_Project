package com.lca.servlet.exam;

import com.lca.dao.ExamDAO;
import com.lca.model.ExamAttempt;

import javax.servlet.*;
import javax.servlet.http.*;
import java.io.IOException;

/**
 * ExamResultServlet - Displays exam result after submission.
 */
public class ExamResultServlet extends HttpServlet {

    private final ExamDAO examDAO = new ExamDAO();

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException {

        String attemptIdStr = req.getParameter("attemptId");
        if (attemptIdStr == null) {
            resp.sendRedirect(req.getContextPath() + "/student/dashboard");
            return;
        }

        try {
            int attemptId = Integer.parseInt(attemptIdStr);
            ExamAttempt attempt = examDAO.findAttemptById(attemptId);
            req.setAttribute("attempt", attempt);

            // Pass/Fail: 50% of total marks
            boolean passed = attempt.getScore() >= (attempt.getTotalMarks() * 0.5);
            req.setAttribute("passed", passed);

            req.getRequestDispatcher("/jsp/exam/result.jsp").forward(req, resp);
        } catch (Exception e) {
            throw new ServletException(e);
        }
    }
}
