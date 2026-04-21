package com.lca.servlet.admin;

import com.lca.dao.AuditDAO;
import com.lca.dao.ExamDAO;

import javax.servlet.*;
import javax.servlet.http.*;
import java.io.IOException;

/**
 * ReportServlet - Generates all 5 required reports.
 */
public class ReportServlet extends HttpServlet {

    private final AuditDAO auditDAO = new AuditDAO();
    private final ExamDAO  examDAO  = new ExamDAO();

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException {

        String type = req.getParameter("type");
        if (type == null) type = "1";

        try {
            switch (type) {
                case "1":
                    req.setAttribute("report1", auditDAO.getSelectedPerCompany());
                    break;
                case "2":
                    req.setAttribute("report2", auditDAO.getApplicationCountPerInternship());
                    break;
                case "3":
                    req.setAttribute("report3", examDAO.getRankList(1)); // exam_id=1
                    break;
                case "4":
                    req.setAttribute("report4", auditDAO.getQuestionPerformance(1));
                    break;
                case "5":
                    req.setAttribute("report5", auditDAO.findSuspiciousLogs());
                    break;
            }
            req.setAttribute("reportType", type);
            req.getRequestDispatcher("/jsp/admin/reports.jsp").forward(req, resp);
        } catch (Exception e) {
            throw new ServletException(e);
        }
    }
}
