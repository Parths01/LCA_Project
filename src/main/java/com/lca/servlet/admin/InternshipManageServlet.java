package com.lca.servlet.admin;

import com.lca.dao.CompanyDAO;
import com.lca.dao.InternshipDAO;
import com.lca.model.Company;
import com.lca.model.Internship;

import javax.servlet.*;
import javax.servlet.http.*;
import java.io.IOException;
import java.util.List;

/**
 * InternshipManageServlet - Admin CRUD for internship postings.
 */
public class InternshipManageServlet extends HttpServlet {

    private final InternshipDAO internshipDAO = new InternshipDAO();
    private final CompanyDAO    companyDAO    = new CompanyDAO();

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException {
        try {
            List<Internship> internships = internshipDAO.findAll();
            List<Company>    companies   = companyDAO.findAll();
            req.setAttribute("internships", internships);
            req.setAttribute("companies", companies);
            req.getRequestDispatcher("/jsp/admin/internships.jsp").forward(req, resp);
        } catch (Exception e) {
            throw new ServletException(e);
        }
    }

    @Override
    protected void doPost(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException {

        String action = req.getParameter("action");
        try {
            switch (action) {
                case "add": {
                    int    companyId = Integer.parseInt(req.getParameter("companyId"));
                    String role      = req.getParameter("role");
                    double stipend   = Double.parseDouble(req.getParameter("stipend"));
                    String deadline  = req.getParameter("deadline");
                    internshipDAO.insert(companyId, role, stipend, deadline);
                    break;
                }
                case "update": {
                    int    id       = Integer.parseInt(req.getParameter("internshipId"));
                    String role     = req.getParameter("role");
                    double stipend  = Double.parseDouble(req.getParameter("stipend"));
                    String deadline = req.getParameter("deadline");
                    internshipDAO.update(id, role, stipend, deadline);
                    break;
                }
                case "delete": {
                    int id = Integer.parseInt(req.getParameter("internshipId"));
                    internshipDAO.delete(id);
                    break;
                }
            }
            resp.sendRedirect(req.getContextPath() + "/admin/internships?msg=success");
        } catch (Exception e) {
            throw new ServletException(e);
        }
    }
}
