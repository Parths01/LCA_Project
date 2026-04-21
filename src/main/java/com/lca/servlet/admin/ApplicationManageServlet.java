package com.lca.servlet.admin;

import com.lca.dao.ApplicationDAO;
import com.lca.model.Application;

import javax.servlet.*;
import javax.servlet.http.*;
import java.io.IOException;
import java.util.List;

/**
 * ApplicationManageServlet - Admin view and status management for applications.
 */
public class ApplicationManageServlet extends HttpServlet {

    private final ApplicationDAO applicationDAO = new ApplicationDAO();

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException {
        try {
            List<Application> applications = applicationDAO.findAll();
            req.setAttribute("applications", applications);
            req.getRequestDispatcher("/jsp/admin/applications.jsp").forward(req, resp);
        } catch (Exception e) {
            throw new ServletException(e);
        }
    }

    @Override
    protected void doPost(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException {
        try {
            int    appId     = Integer.parseInt(req.getParameter("applicationId"));
            String newStatus = req.getParameter("status");  // SHORTLISTED, REJECTED, SELECTED
            applicationDAO.updateStatus(appId, newStatus);
            resp.sendRedirect(req.getContextPath() + "/admin/applications?msg=updated");
        } catch (Exception e) {
            throw new ServletException(e);
        }
    }
}
