package com.lca.servlet.internship;

import com.lca.dao.InternshipDAO;
import com.lca.dao.StudentDAO;
import com.lca.model.Internship;
import com.lca.model.Student;
import com.lca.model.User;

import javax.servlet.*;
import javax.servlet.http.*;
import java.io.IOException;
import java.util.List;

/**
 * InternshipListServlet - Shows internships filtered by student's CGPA eligibility.
 */
public class InternshipListServlet extends HttpServlet {

    private final InternshipDAO internshipDAO = new InternshipDAO();
    private final StudentDAO    studentDAO    = new StudentDAO();

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException {

        User user = (User) req.getSession().getAttribute("user");
        try {
            Student student = studentDAO.findByUserId(user.getUserId());
            List<Internship> internships = internshipDAO.findEligibleForStudent(
                    student.getCgpa(), student.getStudentId());

            req.setAttribute("student", student);
            req.setAttribute("internships", internships);
            req.getRequestDispatcher("/jsp/internship/list.jsp").forward(req, resp);

        } catch (Exception e) {
            throw new ServletException(e);
        }
    }
}
