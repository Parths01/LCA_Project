package com.lca.servlet.auth;

import com.lca.dao.AuditDAO;
import com.lca.dao.UserDAO;
import com.lca.model.User;

import javax.servlet.*;
import javax.servlet.http.*;
import java.io.IOException;

/**
 * LogoutServlet - Invalidates session and clears is_logged_in flag.
 */
public class LogoutServlet extends HttpServlet {

    private final UserDAO  userDAO  = new UserDAO();
    private final AuditDAO auditDAO = new AuditDAO();

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException {

        HttpSession session = req.getSession(false);
        if (session != null) {
            User user = (User) session.getAttribute("user");
            if (user != null) {
                try {
                    userDAO.setLoggedIn(user.getUserId(), false);
                    auditDAO.removeSession(session.getId());
                    auditDAO.log(user.getUserId(), "LOGOUT", req.getRemoteAddr(), req.getHeader("User-Agent"));
                } catch (Exception e) {
                    e.printStackTrace();
                }
            }
            session.invalidate();
        }
        resp.sendRedirect(req.getContextPath() + "/jsp/auth/login.jsp?msg=logged_out");
    }
}
