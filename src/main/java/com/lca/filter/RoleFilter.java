package com.lca.filter;

import com.lca.model.User;

import javax.servlet.*;
import javax.servlet.http.*;
import java.io.IOException;

/**
 * RoleFilter - Enforces role-based access control.
 * /admin/* → ADMIN only
 * /student/*, /exam/* → STUDENT only
 */
public class RoleFilter implements Filter {

    @Override
    public void init(FilterConfig filterConfig) {}

    @Override
    public void doFilter(ServletRequest request, ServletResponse response, FilterChain chain)
            throws IOException, ServletException {

        HttpServletRequest  req  = (HttpServletRequest)  request;
        HttpServletResponse resp = (HttpServletResponse) response;

        HttpSession session = req.getSession(false);
        if (session == null) {
            chain.doFilter(request, response);
            return;
        }

        User user = (User) session.getAttribute("user");
        if (user == null) {
            chain.doFilter(request, response);
            return;
        }

        String uri = req.getRequestURI();
        String ctx = req.getContextPath();

        boolean isAdminPath   = uri.startsWith(ctx + "/admin/");
        boolean isStudentPath = uri.startsWith(ctx + "/student/") || uri.startsWith(ctx + "/exam/");

        if (isAdminPath && !"ADMIN".equals(user.getRole())) {
            resp.sendRedirect(ctx + "/jsp/error/access-denied.jsp");
            return;
        }

        if (isStudentPath && !"STUDENT".equals(user.getRole())) {
            resp.sendRedirect(ctx + "/jsp/error/access-denied.jsp");
            return;
        }

        chain.doFilter(request, response);
    }

    @Override
    public void destroy() {}
}
