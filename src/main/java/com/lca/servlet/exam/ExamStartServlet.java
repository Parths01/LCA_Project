package com.lca.servlet.exam;

import com.lca.dao.ApplicationDAO;
import com.lca.dao.ExamDAO;
import com.lca.dao.StudentDAO;
import com.lca.model.Application;
import com.lca.model.Exam;
import com.lca.model.ExamAttempt;
import com.lca.model.Question;
import com.lca.model.Student;
import com.lca.model.User;

import javax.servlet.*;
import javax.servlet.http.*;
import java.io.IOException;
import java.util.List;

/**
 * ExamStartServlet - Starts or resumes an exam attempt.
 * Only SELECTED students can take the exam.
 * Resumes if exam is already IN_PROGRESS (interrupted session).
 */
public class ExamStartServlet extends HttpServlet {

    private final ExamDAO        examDAO        = new ExamDAO();
    private final StudentDAO     studentDAO     = new StudentDAO();
    private final ApplicationDAO applicationDAO = new ApplicationDAO();

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException {

        User user = (User) req.getSession().getAttribute("user");
        int examId = 1; // single exam in system

        try {
            Student student = studentDAO.findByUserId(user.getUserId());

            // Check if student has a SELECTED application (exam eligibility)
            boolean eligible = false;
            for (Application app : applicationDAO.findByStudentId(student.getStudentId())) {
                if ("SELECTED".equals(app.getStatus())) {
                    eligible = true;
                    break;
                }
            }

            if (!eligible) {
                req.setAttribute("error", "You must be SELECTED for an internship to take the exam.");
                req.getRequestDispatcher("/jsp/student/dashboard.jsp").forward(req, resp);
                return;
            }

            // Check if already submitted
            ExamAttempt existing = examDAO.findAttempt(user.getUserId(), examId);
            if (existing != null && !"IN_PROGRESS".equals(existing.getStatus())) {
                resp.sendRedirect(req.getContextPath() + "/exam/result?attemptId=" + existing.getAttemptId());
                return;
            }

            Exam exam = examDAO.findById(examId);
            ExamAttempt attempt = examDAO.startOrResume(user.getUserId(), examId);
            List<Question> questions = examDAO.getQuestionsWithOptions(examId);

            // Calculate remaining time
            long startMs  = attempt.getStartTime().getTime();
            long durationMs = (long) exam.getDuration() * 60 * 1000;
            long elapsedMs = System.currentTimeMillis() - startMs;
            long remainingMs = Math.max(0, durationMs - elapsedMs);

            req.setAttribute("exam", exam);
            req.setAttribute("attempt", attempt);
            req.setAttribute("questions", questions);
            req.setAttribute("remainingSeconds", remainingMs / 1000);
            req.getRequestDispatcher("/jsp/exam/exam.jsp").forward(req, resp);

        } catch (Exception e) {
            throw new ServletException(e);
        }
    }
}
