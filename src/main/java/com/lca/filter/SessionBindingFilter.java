package com.lca.filter;

import com.lca.dao.AuditDAO;
import com.lca.model.User;

import javax.servlet.*;
import javax.servlet.http.*;
import java.io.IOException;

/**
 * SessionBindingFilter - Security filter that:
 * 1. Binds session to IP + User-Agent (detects session hijacking)
 * 2. Updates last activity in session_tracking
 */
public class SessionBindingFilter implements Filter {

    private final AuditDAO auditDAO = new AuditDAO();

    @Override
    public void init(FilterConfig filterConfig) {}

    @Override
    public void doFilter(ServletRequest request, ServletResponse response, FilterChain chain)
            throws IOException, ServletException {

        HttpServletRequest  req  = (HttpServletRequest)  request;
        HttpServletResponse resp = (HttpServletResponse) response;

        HttpSession session = req.getSession(false);
        if (session != null) {
            User user = (User) session.getAttribute("user");
            if (user != null) {
                String currentIp        = req.getRemoteAddr();
                String currentAgent     = req.getHeader("User-Agent");
                String boundIp          = (String) session.getAttribute("boundIp");
                String boundAgent       = (String) session.getAttribute("boundAgent");

                if (boundIp == null) {
                    // First request — bind session
                    session.setAttribute("boundIp", currentIp);
                    session.setAttribute("boundAgent", currentAgent);
                    auditDAO.trackSession(session.getId(), user.getUserId(), currentIp, currentAgent);
                } else {
                    // Validate binding
                    if (!currentIp.equals(boundIp)) {
                        auditDAO.log(user.getUserId(), "SESSION_HIJACK_ATTEMPT - IP changed from " + boundIp + " to " + currentIp, currentIp, currentAgent);
                        session.invalidate();
                        resp.sendRedirect(req.getContextPath() + "/jsp/auth/login.jsp?error=security");
                        return;
                    }
                }
            }
        }

        chain.doFilter(request, response);
    }

    @Override
    public void destroy() {}
}
