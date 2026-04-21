package com.lca.servlet.admin;

import com.lca.dao.CompanyDAO;
import com.lca.model.Company;

import javax.servlet.*;
import javax.servlet.http.*;
import java.io.IOException;
import java.util.List;

/**
 * CompanyServlet - Admin CRUD for companies.
 * GET  → list all companies
 * POST → add / update / delete based on 'action' param
 */
public class CompanyServlet extends HttpServlet {

    private final CompanyDAO companyDAO = new CompanyDAO();

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException {
        try {
            List<Company> companies = companyDAO.findAll();
            req.setAttribute("companies", companies);
            req.getRequestDispatcher("/jsp/admin/companies.jsp").forward(req, resp);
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
                    String name  = req.getParameter("companyName");
                    String loc   = req.getParameter("location");
                    double cgpa  = Double.parseDouble(req.getParameter("eligibilityCgpa"));
                    companyDAO.insert(name, loc, cgpa);
                    break;
                }
                case "update": {
                    int    id    = Integer.parseInt(req.getParameter("companyId"));
                    String name  = req.getParameter("companyName");
                    String loc   = req.getParameter("location");
                    double cgpa  = Double.parseDouble(req.getParameter("eligibilityCgpa"));
                    companyDAO.update(id, name, loc, cgpa);
                    break;
                }
                case "delete": {
                    int id = Integer.parseInt(req.getParameter("companyId"));
                    companyDAO.delete(id);
                    break;
                }
            }
            resp.sendRedirect(req.getContextPath() + "/admin/companies?msg=success");
        } catch (Exception e) {
            throw new ServletException(e);
        }
    }
}
