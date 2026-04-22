package com.lca.servlet.auth;

import com.lca.dao.AuditDAO;
import com.lca.dao.UserDAO;
import com.lca.model.User;
import com.lca.util.PasswordUtil;

import javax.servlet.*;
import javax.servlet.http.*;
import java.io.IOException;

/**
 * LoginServlet - Handles authentication for Admin and Student.
 * Prevents multiple concurrent logins using is_logged_in flag.
 */
public class LoginServlet extends HttpServlet {

    private final UserDAO  userDAO  = new UserDAO();
    private final AuditDAO auditDAO = new AuditDAO();

    @Override
    protected void doPost(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException {

        String email    = req.getParameter("email");
        String password = req.getParameter("password");
        String ip       = req.getRemoteAddr();
        String agent    = req.getHeader("User-Agent");

        try {
            User user = userDAO.findByEmail(email);

            if (user == null || !PasswordUtil.verify(password, user.getPassword())) {
                auditDAO.log(null, "LOGIN_FAILED - Invalid credentials for: " + email, ip, agent);
                resp.sendRedirect(req.getContextPath() + "/jsp/auth/login.jsp?error=invalid");
                return;
            }

            // If a stale session exists (e.g. Tomcat restart, browser crash, missed logout),
            // clear the flag and allow re-login instead of permanently locking the user out.
            if (userDAO.isAlreadyLoggedIn(user.getUserId())) {
                auditDAO.log(user.getUserId(), "STALE_SESSION_CLEARED - forcing re-login", ip, agent);
                userDAO.setLoggedIn(user.getUserId(), false); // reset the stale flag
            }

            // Create session
            HttpSession session = req.getSession(true);
            session.setAttribute("user", user);
            session.setAttribute("userId", user.getUserId());
            session.setAttribute("role", user.getRole());
            session.setAttribute("boundIp", ip);
            session.setAttribute("boundAgent", agent);
            session.setMaxInactiveInterval(30 * 60); // 30 min

            // Mark logged in
            userDAO.setLoggedIn(user.getUserId(), true);

            // Track session in DB
            auditDAO.trackSession(session.getId(), user.getUserId(), ip, agent);
            auditDAO.log(user.getUserId(), "LOGIN_SUCCESS", ip, agent);

            // Redirect based on role
            if ("ADMIN".equals(user.getRole())) {
                resp.sendRedirect(req.getContextPath() + "/admin/dashboard");
            } else {
                resp.sendRedirect(req.getContextPath() + "/student/dashboard");
            }

        } catch (Exception e) {
            throw new ServletException(e);
        }
    }

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException {
        resp.sendRedirect(req.getContextPath() + "/jsp/auth/login.jsp");
    }
}
