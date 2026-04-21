<%@ page contentType="text/html;charset=UTF-8" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="fmt" uri="http://java.sun.com/jsp/jstl/fmt" %>
<%
  com.lca.model.User sessionUser = (com.lca.model.User) session.getAttribute("user");
  if (sessionUser == null) { response.sendRedirect(request.getContextPath() + "/jsp/auth/login.jsp"); return; }
  String initials = sessionUser.getName().substring(0,1).toUpperCase();
%>
<!DOCTYPE html>
<html lang="en">
<head>
  <meta charset="UTF-8">
  <title>Browse Internships – LCA System</title>
  <link rel="stylesheet" href="${pageContext.request.contextPath}/css/style.css">
</head>
<body>
<div class="layout">
  <aside class="sidebar">
    <div class="sidebar-brand"><h2>🎓 LCA System</h2><p>Student Portal</p></div>
    <nav class="sidebar-nav">
      <div class="nav-label">Navigation</div>
      <a href="${pageContext.request.contextPath}/student/dashboard" class="nav-link">
        <span class="icon">🏠</span> Dashboard</a>
      <a href="${pageContext.request.contextPath}/student/internships" class="nav-link active">
        <span class="icon">💼</span> Browse Internships</a>
      <a href="${pageContext.request.contextPath}/student/profile" class="nav-link">
        <span class="icon">👤</span> My Profile</a>
      <div class="nav-label" style="margin-top:1rem">Exam</div>
      <a href="${pageContext.request.contextPath}/exam/start" class="nav-link">
        <span class="icon">📝</span> Take Exam</a>
    </nav>
    <div class="sidebar-footer">
      <div class="user-info">
        <div class="user-avatar"><%= initials %></div>
        <div class="user-details">
          <div class="name">${requestScope.student.name}</div>
          <div class="role">CGPA: <fmt:formatNumber value="${requestScope.student.cgpa}" pattern="0.00"/></div>
        </div>
      </div>
      <a href="${pageContext.request.contextPath}/logout" class="btn btn-outline btn-sm btn-block" style="margin-top:.75rem">
        🚪 Logout</a>
    </div>
  </aside>

  <main class="main-content">
    <div class="page-header">
      <h1>💼 Available Internships</h1>
      <p>Showing internships eligible for your CGPA
        (<fmt:formatNumber value="${requestScope.student.cgpa}" pattern="0.00"/>).
        Already-applied internships are hidden.</p>
    </div>

    <% String error = request.getParameter("error"); %>
    <% if ("duplicate".equals(error)) { %>
      <div class="alert alert-warning">⚠️ You have already applied to this internship.</div>
    <% } else if ("deadline".equals(error)) { %>
      <div class="alert alert-danger">❌ The application deadline for this internship has passed.</div>
    <% } %>

    <c:choose>
      <c:when test="${empty requestScope.internships}">
        <div class="card" style="text-align:center;padding:3rem">
          <p style="font-size:3rem">🔍</p>
          <h3 style="margin:.5rem 0">No eligible internships found</h3>
          <p class="text-muted">Check back later or improve your CGPA for more opportunities.</p>
        </div>
      </c:when>
      <c:otherwise>
        <div class="internship-grid">
          <c:forEach items="${requestScope.internships}" var="intern">
            <div class="internship-card">
              <div class="company">🏢 ${intern.companyName}</div>
              <div class="role-title">${intern.role}</div>
              <div class="meta">
                <span>📍 <strong>${intern.location}</strong></span>
                <span>💰 <strong>₹<fmt:formatNumber value="${intern.stipend}" groupingUsed="true"/>/month</strong></span>
                <span>⭐ Min CGPA: <strong><fmt:formatNumber value="${intern.eligibilityCgpa}" pattern="0.00"/></strong></span>
                <span>📅 Deadline: <strong><fmt:formatDate value="${intern.deadline}" pattern="dd MMM yyyy"/></strong></span>
              </div>
              <form action="${pageContext.request.contextPath}/student/apply" method="post">
                <input type="hidden" name="internshipId" value="${intern.internshipId}">
                <button type="submit" class="btn btn-primary btn-block"
                        onclick="return confirm('Apply for ${intern.role} at ${intern.companyName}?')">
                  🚀 Apply Now
                </button>
              </form>
            </div>
          </c:forEach>
        </div>
      </c:otherwise>
    </c:choose>
  </main>
</div>
</body>
</html>
