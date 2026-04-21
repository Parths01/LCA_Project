package com.lca.servlet.student;

import com.lca.dao.StudentDAO;
import com.lca.dao.UserDAO;
import com.lca.model.Student;
import com.lca.model.User;

import javax.servlet.*;
import javax.servlet.http.*;
import java.io.IOException;

/**
 * StudentProfileServlet - View and update student profile.
 */
public class StudentProfileServlet extends HttpServlet {

    private final StudentDAO studentDAO = new StudentDAO();
    private final UserDAO    userDAO    = new UserDAO();

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException {
        User user = (User) req.getSession().getAttribute("user");
        try {
            Student student = studentDAO.findByUserId(user.getUserId());
            req.setAttribute("student", student);
            req.getRequestDispatcher("/jsp/student/profile.jsp").forward(req, resp);
        } catch (Exception e) {
            throw new ServletException(e);
        }
    }

    @Override
    protected void doPost(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException {
        User user = (User) req.getSession().getAttribute("user");
        String course = req.getParameter("course");
        String cgpaStr = req.getParameter("cgpa");
        String phone  = req.getParameter("phone");
        String name   = req.getParameter("name");

        try {
            Student student = studentDAO.findByUserId(user.getUserId());
            double cgpa = Double.parseDouble(cgpaStr);
            studentDAO.updateProfile(student.getStudentId(), course, cgpa, phone);
            userDAO.updateName(user.getUserId(), name);

            // Refresh session user name
            user.setName(name);
            req.getSession().setAttribute("user", user);

            resp.sendRedirect(req.getContextPath() + "/student/profile?msg=updated");
        } catch (Exception e) {
            throw new ServletException(e);
        }
    }
}
