<%@ page contentType="text/html;charset=UTF-8" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%
  com.lca.model.User sessionUser = (com.lca.model.User) session.getAttribute("user");
  if (sessionUser == null || !"ADMIN".equals(sessionUser.getRole())) {
    response.sendRedirect(request.getContextPath() + "/jsp/auth/login.jsp"); return;
  }
  String initials = sessionUser.getName().substring(0,1).toUpperCase();
%>
<!DOCTYPE html>
<html lang="en">
<head>
  <meta charset="UTF-8">
  <title>Admin Dashboard – LCA System</title>
  <link rel="stylesheet" href="${pageContext.request.contextPath}/css/style.css">
</head>
<body>
<div class="layout">
  <!-- Sidebar -->
  <aside class="sidebar">
    <div class="sidebar-brand"><h2>🎓 LCA System</h2><p>Admin Panel</p></div>
    <nav class="sidebar-nav">
      <div class="nav-label">Management</div>
      <a href="${pageContext.request.contextPath}/admin/dashboard"    class="nav-link active"><span class="icon">📊</span> Dashboard</a>
      <a href="${pageContext.request.contextPath}/admin/companies"    class="nav-link"><span class="icon">🏢</span> Companies</a>
      <a href="${pageContext.request.contextPath}/admin/internships"  class="nav-link"><span class="icon">💼</span> Internships</a>
      <a href="${pageContext.request.contextPath}/admin/applications" class="nav-link"><span class="icon">📋</span> Applications</a>
      <div class="nav-label" style="margin-top:1rem">Reports</div>
      <a href="${pageContext.request.contextPath}/admin/reports?type=1" class="nav-link"><span class="icon">📈</span> Reports</a>
    </nav>
    <div class="sidebar-footer">
      <div class="user-info">
        <div class="user-avatar"><%= initials %></div>
        <div class="user-details">
          <div class="name"><%= sessionUser.getName() %></div>
          <div class="role"><span class="badge badge-admin">Admin</span></div>
        </div>
      </div>
      <a href="${pageContext.request.contextPath}/logout" class="btn btn-outline btn-sm btn-block" style="margin-top:.75rem">
        🚪 Logout</a>
    </div>
  </aside>

  <main class="main-content">
    <div class="page-header">
      <h1>📊 Admin Dashboard</h1>
      <p>System overview and quick actions</p>
    </div>

    <!-- Stats -->
    <div class="stats-grid">
      <div class="stat-card">
        <div class="stat-icon cyan">👨‍🎓</div>
        <div>
          <div class="stat-value">${totalStudents}</div>
          <div class="stat-label">Total Students</div>
        </div>
      </div>
      <div class="stat-card">
        <div class="stat-icon purple">🏢</div>
        <div>
          <div class="stat-value">${totalCompanies}</div>
          <div class="stat-label">Companies</div>
        </div>
      </div>
      <div class="stat-card">
        <div class="stat-icon amber">💼</div>
        <div>
          <div class="stat-value">${totalInternships}</div>
          <div class="stat-label">Internship Listings</div>
        </div>
      </div>
      <div class="stat-card">
        <div class="stat-icon green">📋</div>
        <div>
          <div class="stat-value">${totalApplications}</div>
          <div class="stat-label">Total Applications</div>
        </div>
      </div>
      <div class="stat-card">
        <div class="stat-icon red">✅</div>
        <div>
          <div class="stat-value">${selectedCount}</div>
          <div class="stat-label">Students Selected</div>
        </div>
      </div>
    </div>

    <!-- Quick Actions -->
    <div class="card">
      <div class="card-header"><h2>⚡ Quick Actions</h2></div>
      <div class="d-flex gap-2" style="flex-wrap:wrap">
        <a href="${pageContext.request.contextPath}/admin/companies"    class="btn btn-primary">🏢 Manage Companies</a>
        <a href="${pageContext.request.contextPath}/admin/internships"  class="btn btn-secondary">💼 Post Internship</a>
        <a href="${pageContext.request.contextPath}/admin/applications" class="btn btn-secondary">📋 Review Applications</a>
        <a href="${pageContext.request.contextPath}/admin/reports?type=1" class="btn btn-outline">📊 View Reports</a>
        <a href="${pageContext.request.contextPath}/admin/reports?type=5" class="btn btn-outline">🔍 Security Logs</a>
      </div>
    </div>
  </main>
</div>
</body>
</html>
