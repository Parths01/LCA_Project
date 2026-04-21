<%@ page contentType="text/html;charset=UTF-8" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="fmt" uri="http://java.sun.com/jsp/jstl/fmt" %>
<%
  com.lca.model.User sessionUser = (com.lca.model.User) session.getAttribute("user");
  if (sessionUser == null || !"ADMIN".equals(sessionUser.getRole())) {
    response.sendRedirect(request.getContextPath()+"/jsp/auth/login.jsp"); return;
  }
  String initials = sessionUser.getName().substring(0,1).toUpperCase();
%>
<!DOCTYPE html>
<html lang="en">
<head>
  <meta charset="UTF-8">
  <title>Internships – LCA Admin</title>
  <link rel="stylesheet" href="${pageContext.request.contextPath}/css/style.css">
</head>
<body>
<div class="layout">
  <aside class="sidebar">
    <div class="sidebar-brand"><h2>🎓 LCA System</h2><p>Admin Panel</p></div>
    <nav class="sidebar-nav">
      <div class="nav-label">Management</div>
      <a href="${pageContext.request.contextPath}/admin/dashboard"    class="nav-link"><span class="icon">📊</span> Dashboard</a>
      <a href="${pageContext.request.contextPath}/admin/companies"    class="nav-link"><span class="icon">🏢</span> Companies</a>
      <a href="${pageContext.request.contextPath}/admin/internships"  class="nav-link active"><span class="icon">💼</span> Internships</a>
      <a href="${pageContext.request.contextPath}/admin/applications" class="nav-link"><span class="icon">📋</span> Applications</a>
      <div class="nav-label" style="margin-top:1rem">Reports</div>
      <a href="${pageContext.request.contextPath}/admin/reports?type=1" class="nav-link"><span class="icon">📈</span> Reports</a>
    </nav>
    <div class="sidebar-footer">
      <div class="user-info">
        <div class="user-avatar"><%= initials %></div>
        <div class="user-details"><div class="name"><%= sessionUser.getName() %></div><div class="role"><span class="badge badge-admin">Admin</span></div></div>
      </div>
      <a href="${pageContext.request.contextPath}/logout" class="btn btn-outline btn-sm btn-block" style="margin-top:.75rem">🚪 Logout</a>
    </div>
  </aside>

  <main class="main-content">
    <div class="page-header">
      <h1>💼 Internship Management</h1>
      <p>Post new internship openings and manage existing listings</p>
    </div>

    <% if ("success".equals(request.getParameter("msg"))) { %>
      <div class="alert alert-success">✅ Operation completed.</div>
    <% } %>

    <!-- Post New Internship -->
    <div class="card">
      <div class="card-header"><h2>➕ Post New Internship</h2></div>
      <form action="${pageContext.request.contextPath}/admin/internships" method="post">
        <input type="hidden" name="action" value="add">
        <div class="form-row">
          <div class="form-group">
            <label class="form-label">Company</label>
            <select name="companyId" class="form-control" required>
              <option value="">Select company</option>
              <c:forEach items="${requestScope.companies}" var="c">
                <option value="${c.companyId}">${c.companyName}</option>
              </c:forEach>
            </select>
          </div>
          <div class="form-group">
            <label class="form-label">Role / Position</label>
            <input type="text" name="role" class="form-control" placeholder="Java Developer Intern" required>
          </div>
        </div>
        <div class="form-row">
          <div class="form-group">
            <label class="form-label">Stipend (₹/month)</label>
            <input type="number" name="stipend" class="form-control" placeholder="15000" min="0" step="100" required>
          </div>
          <div class="form-group">
            <label class="form-label">Application Deadline</label>
            <input type="date" name="deadline" class="form-control" required>
          </div>
        </div>
        <button type="submit" class="btn btn-primary">📤 Post Internship</button>
      </form>
    </div>

    <!-- Internship Listings -->
    <div class="card">
      <div class="card-header"><h2>📋 All Listings (${requestScope.internships.size()})</h2></div>
      <div class="table-wrapper">
        <table>
          <thead>
            <tr><th>#</th><th>Company</th><th>Role</th><th>Location</th><th>Stipend</th><th>Min CGPA</th><th>Deadline</th><th>Actions</th></tr>
          </thead>
          <tbody>
            <c:forEach items="${requestScope.internships}" var="intern" varStatus="i">
              <tr>
                <td>${i.count}</td>
                <td><strong>${intern.companyName}</strong></td>
                <td>${intern.role}</td>
                <td>${intern.location}</td>
                <td>₹<fmt:formatNumber value="${intern.stipend}" groupingUsed="true"/></td>
                <td><span class="badge badge-applied"><fmt:formatNumber value="${intern.eligibilityCgpa}" pattern="0.00"/></span></td>
                <td><fmt:formatDate value="${intern.deadline}" pattern="dd MMM yyyy"/></td>
                <td>
                  <form action="${pageContext.request.contextPath}/admin/internships" method="post"
                        style="display:inline"
                        onsubmit="return confirm('Delete this internship? All applications will be removed.')">
                    <input type="hidden" name="action"       value="delete">
                    <input type="hidden" name="internshipId" value="${intern.internshipId}">
                    <button type="submit" class="btn btn-danger btn-sm">🗑️ Delete</button>
                  </form>
                </td>
              </tr>
            </c:forEach>
          </tbody>
        </table>
      </div>
    </div>
  </main>
</div>
</body>
</html>
