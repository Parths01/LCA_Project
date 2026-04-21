package com.lca.servlet.exam;

import com.lca.dao.AuditDAO;
import com.lca.model.User;

import javax.servlet.*;
import javax.servlet.http.*;
import java.io.IOException;

/**
 * TabSwitchServlet - AJAX endpoint to log tab-switch events during exam.
 * Called by JavaScript visibilitychange event.
 */
public class TabSwitchServlet extends HttpServlet {

    private final AuditDAO auditDAO = new AuditDAO();

    @Override
    protected void doPost(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException {

        HttpSession session = req.getSession(false);
        if (session == null) { resp.setStatus(401); return; }

        User user = (User) session.getAttribute("user");
        if (user == null)     { resp.setStatus(401); return; }

        String examId = req.getParameter("examId");
        auditDAO.log(user.getUserId(),
                "TAB_SWITCH_DETECTED - Exam ID: " + examId,
                req.getRemoteAddr(),
                req.getHeader("User-Agent"));

        resp.setStatus(200);
        resp.setContentType("application/json");
        resp.getWriter().print("{\"logged\":true}");
    }
}
