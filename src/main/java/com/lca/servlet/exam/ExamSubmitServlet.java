package com.lca.servlet.exam;

import com.lca.dao.ExamDAO;
import com.lca.model.ExamAttempt;
import com.lca.model.User;

import javax.servlet.*;
import javax.servlet.http.*;
import java.io.IOException;

/**
 * ExamSubmitServlet - Handles manual and auto-submit.
 * Uses ExamDAO transaction (commit/rollback):
 *   1. Evaluate MCQ, calculate score
 *   2. Update exam_attempt (score, status, end_time)
 */
public class ExamSubmitServlet extends HttpServlet {

    private final ExamDAO examDAO = new ExamDAO();

    @Override
    protected void doPost(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException {

        User user = (User) req.getSession().getAttribute("user");
        String submitType = req.getParameter("submitType"); // "MANUAL" or "AUTO"

        try {
            ExamAttempt attempt = examDAO.findAttempt(user.getUserId(), 1);
            if (attempt == null || !"IN_PROGRESS".equals(attempt.getStatus())) {
                resp.sendRedirect(req.getContextPath() + "/student/dashboard");
                return;
            }

            String status = "AUTO".equals(submitType) ? "AUTO_SUBMITTED" : "SUBMITTED";
            examDAO.submitExam(attempt.getAttemptId(), status);

            resp.sendRedirect(req.getContextPath() + "/exam/result?attemptId=" + attempt.getAttemptId());

        } catch (Exception e) {
            throw new ServletException(e);
        }
    }
}
