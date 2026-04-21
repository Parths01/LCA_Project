package com.lca.servlet.admin;

import com.lca.dao.*;
import com.lca.model.User;

import javax.servlet.*;
import javax.servlet.http.*;
import java.io.IOException;

/**
 * AdminDashboardServlet - Admin home with summary statistics.
 */
public class AdminDashboardServlet extends HttpServlet {

    private final StudentDAO     studentDAO     = new StudentDAO();
    private final CompanyDAO     companyDAO     = new CompanyDAO();
    private final InternshipDAO  internshipDAO  = new InternshipDAO();
    private final ApplicationDAO applicationDAO = new ApplicationDAO();

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException {

        try {
            req.setAttribute("totalStudents",    studentDAO.count());
            req.setAttribute("totalCompanies",   companyDAO.count());
            req.setAttribute("totalInternships", internshipDAO.count());
            req.setAttribute("totalApplications", applicationDAO.countByStatus("APPLIED") +
                                                  applicationDAO.countByStatus("SHORTLISTED") +
                                                  applicationDAO.countByStatus("SELECTED") +
                                                  applicationDAO.countByStatus("REJECTED"));
            req.setAttribute("selectedCount",    applicationDAO.countByStatus("SELECTED"));
            req.getRequestDispatcher("/jsp/admin/dashboard.jsp").forward(req, resp);
        } catch (Exception e) {
            throw new ServletException(e);
        }
    }
}
