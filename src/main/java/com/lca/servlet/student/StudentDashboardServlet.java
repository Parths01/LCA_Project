package com.lca.servlet.student;

import com.lca.dao.ApplicationDAO;
import com.lca.dao.ExamDAO;
import com.lca.dao.StudentDAO;
import com.lca.model.Application;
import com.lca.model.ExamAttempt;
import com.lca.model.Student;
import com.lca.model.User;

import javax.servlet.*;
import javax.servlet.http.*;
import java.io.IOException;
import java.util.List;

/**
 * StudentDashboardServlet - Student home page with applications and exam status.
 */
public class StudentDashboardServlet extends HttpServlet {

    private final StudentDAO     studentDAO     = new StudentDAO();
    private final ApplicationDAO applicationDAO = new ApplicationDAO();
    private final ExamDAO        examDAO        = new ExamDAO();

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException {

        User user = (User) req.getSession().getAttribute("user");
        try {
            Student student = studentDAO.findByUserId(user.getUserId());
            List<Application> applications = applicationDAO.findByStudentId(student.getStudentId());
            ExamAttempt attempt = examDAO.findAttempt(user.getUserId(), 1); // exam_id=1

            req.setAttribute("student", student);
            req.setAttribute("applications", applications);
            req.setAttribute("attempt", attempt);
            req.getRequestDispatcher("/jsp/student/dashboard.jsp").forward(req, resp);

        } catch (Exception e) {
            throw new ServletException(e);
        }
    }
}
