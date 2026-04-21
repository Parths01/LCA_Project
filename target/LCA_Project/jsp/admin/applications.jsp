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
  <title>Applications – LCA Admin</title>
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
      <a href="${pageContext.request.contextPath}/admin/internships"  class="nav-link"><span class="icon">💼</span> Internships</a>
      <a href="${pageContext.request.contextPath}/admin/applications" class="nav-link active"><span class="icon">📋</span> Applications</a>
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
      <h1>📋 Application Management</h1>
      <p>Shortlist, select, or reject student internship applications</p>
    </div>

    <% if ("updated".equals(request.getParameter("msg"))) { %>
      <div class="alert alert-success">✅ Application status updated successfully.</div>
    <% } %>

    <div class="card">
      <div class="card-header">
        <h2>All Applications (${requestScope.applications.size()})</h2>
      </div>
      <div class="table-wrapper">
        <table>
          <thead>
            <tr>
              <th>#</th><th>Student</th><th>CGPA</th>
              <th>Internship</th><th>Company</th>
              <th>Applied Date</th><th>Status</th><th>Action</th>
            </tr>
          </thead>
          <tbody>
            <c:forEach items="${requestScope.applications}" var="app" varStatus="i">
              <tr>
                <td>${i.count}</td>
                <td>
                  <div><strong>${app.studentName}</strong></div>
                  <div style="font-size:.75rem;color:var(--text-muted)">${app.studentEmail}</div>
                </td>
                <td><span class="badge badge-applied"><fmt:formatNumber value="${app.studentCgpa}" pattern="0.00"/></span></td>
                <td>${app.internshipRole}</td>
                <td>${app.companyName}</td>
                <td style="font-size:.8rem"><fmt:formatDate value="${app.appliedDate}" pattern="dd MMM yyyy"/></td>
                <td>
                  <c:choose>
                    <c:when test="${app.status=='APPLIED'}">     <span class="badge badge-applied">Applied</span></c:when>
                    <c:when test="${app.status=='SHORTLISTED'}"> <span class="badge badge-shortlisted">Shortlisted</span></c:when>
                    <c:when test="${app.status=='SELECTED'}">    <span class="badge badge-selected">Selected ✓</span></c:when>
                    <c:when test="${app.status=='REJECTED'}">    <span class="badge badge-rejected">Rejected</span></c:when>
                  </c:choose>
                </td>
                <td>
                  <c:if test="${app.status != 'SELECTED' && app.status != 'REJECTED'}">
                    <div class="d-flex gap-1">
                      <form action="${pageContext.request.contextPath}/admin/applications" method="post" style="display:inline">
                        <input type="hidden" name="applicationId" value="${app.applicationId}">
                        <input type="hidden" name="status" value="SHORTLISTED">
                        <button type="submit" class="btn btn-warning btn-sm">📌 Shortlist</button>
                      </form>
                      <form action="${pageContext.request.contextPath}/admin/applications" method="post" style="display:inline">
                        <input type="hidden" name="applicationId" value="${app.applicationId}">
                        <input type="hidden" name="status" value="SELECTED">
                        <button type="submit" class="btn btn-success btn-sm"
                                onclick="return confirm('Select ${app.studentName} for ${app.internshipRole}?')">
                          ✅ Select
                        </button>
                      </form>
                      <form action="${pageContext.request.contextPath}/admin/applications" method="post" style="display:inline">
                        <input type="hidden" name="applicationId" value="${app.applicationId}">
                        <input type="hidden" name="status" value="REJECTED">
                        <button type="submit" class="btn btn-danger btn-sm"
                                onclick="return confirm('Reject this application?')">
                          ❌ Reject
                        </button>
                      </form>
                    </div>
                  </c:if>
                  <c:if test="${app.status == 'SELECTED' || app.status == 'REJECTED'}">
                    <span style="color:var(--text-muted);font-size:.8rem">Finalized</span>
                  </c:if>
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
