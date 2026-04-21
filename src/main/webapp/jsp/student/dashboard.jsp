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
  <meta name="viewport" content="width=device-width, initial-scale=1.0">
  <title>Student Dashboard – LCA System</title>
  <link rel="stylesheet" href="${pageContext.request.contextPath}/css/style.css">
</head>
<body>
<div class="layout">
  <!-- Sidebar -->
  <aside class="sidebar">
    <div class="sidebar-brand">
      <h2>🎓 LCA System</h2>
      <p>Student Portal</p>
    </div>
    <nav class="sidebar-nav">
      <div class="nav-label">Navigation</div>
      <a href="${pageContext.request.contextPath}/student/dashboard" class="nav-link active">
        <span class="icon">🏠</span> Dashboard
      </a>
      <a href="${pageContext.request.contextPath}/student/internships" class="nav-link">
        <span class="icon">💼</span> Browse Internships
      </a>
      <a href="${pageContext.request.contextPath}/student/profile" class="nav-link">
        <span class="icon">👤</span> My Profile
      </a>
      <div class="nav-label" style="margin-top:1rem">Exam</div>
      <a href="${pageContext.request.contextPath}/exam/start" class="nav-link">
        <span class="icon">📝</span> Take Exam
      </a>
    </nav>
    <div class="sidebar-footer">
      <div class="user-info">
        <div class="user-avatar"><%= initials %></div>
        <div class="user-details">
          <div class="name"><%= sessionUser.getName() %></div>
          <div class="role">Student</div>
        </div>
      </div>
      <a href="${pageContext.request.contextPath}/logout" class="btn btn-outline btn-sm btn-block" style="margin-top:.75rem">
        🚪 Logout
      </a>
    </div>
  </aside>

  <!-- Main -->
  <main class="main-content">
    <div class="page-header">
      <h1>Welcome back, ${requestScope.student.name}! 👋</h1>
      <p>Track your internship applications and exam status</p>
    </div>

    <%-- Messages --%>
    <% if ("applied".equals(request.getParameter("msg"))) { %>
      <div class="alert alert-success">✅ Application submitted successfully!</div>
    <% } %>

    <!-- Stats -->
    <div class="stats-grid">
      <div class="stat-card">
        <div class="stat-icon purple">🎓</div>
        <div>
          <div class="stat-value"><fmt:formatNumber value="${requestScope.student.cgpa}" pattern="0.00"/></div>
          <div class="stat-label">Current CGPA</div>
        </div>
      </div>
      <div class="stat-card">
        <div class="stat-icon cyan">📋</div>
        <div>
          <div class="stat-value">${requestScope.applications.size()}</div>
          <div class="stat-label">Total Applications</div>
        </div>
      </div>
      <div class="stat-card">
        <div class="stat-icon green">✅</div>
        <div>
          <div class="stat-value">
            <c:set var="selCount" value="0"/>
            <c:forEach items="${requestScope.applications}" var="app">
              <c:if test="${app.status == 'SELECTED'}"><c:set var="selCount" value="${selCount + 1}"/></c:if>
            </c:forEach>
            ${selCount}
          </div>
          <div class="stat-label">Selections</div>
        </div>
      </div>
      <div class="stat-card">
        <div class="stat-icon amber">📝</div>
        <div>
          <div class="stat-value">
            <c:choose>
              <c:when test="${requestScope.attempt != null}">${requestScope.attempt.status}</c:when>
              <c:otherwise>Not Taken</c:otherwise>
            </c:choose>
          </div>
          <div class="stat-label">Exam Status</div>
        </div>
      </div>
    </div>

    <!-- Applications Table -->
    <div class="card">
      <div class="card-header">
        <h2>📋 My Applications</h2>
        <a href="${pageContext.request.contextPath}/student/internships" class="btn btn-primary btn-sm">
          + Apply New
        </a>
      </div>
      <div class="table-wrapper">
        <c:choose>
          <c:when test="${empty requestScope.applications}">
            <div style="padding:2rem;text-align:center;color:var(--text-muted)">
              No applications yet. <a href="${pageContext.request.contextPath}/student/internships" style="color:var(--primary)">Browse internships</a>
            </div>
          </c:when>
          <c:otherwise>
            <table>
              <thead>
                <tr>
                  <th>#</th>
                  <th>Company</th>
                  <th>Role</th>
                  <th>Applied Date</th>
                  <th>Status</th>
                </tr>
              </thead>
              <tbody>
                <c:forEach items="${requestScope.applications}" var="app" varStatus="i">
                  <tr>
                    <td>${i.count}</td>
                    <td><strong>${app.companyName}</strong></td>
                    <td>${app.internshipRole}</td>
                    <td><fmt:formatDate value="${app.appliedDate}" pattern="dd MMM yyyy"/></td>
                    <td>
                      <c:choose>
                        <c:when test="${app.status == 'APPLIED'}">      <span class="badge badge-applied">Applied</span></c:when>
                        <c:when test="${app.status == 'SHORTLISTED'}">  <span class="badge badge-shortlisted">Shortlisted</span></c:when>
                        <c:when test="${app.status == 'SELECTED'}">     <span class="badge badge-selected">Selected ✓</span></c:when>
                        <c:when test="${app.status == 'REJECTED'}">     <span class="badge badge-rejected">Rejected</span></c:when>
                      </c:choose>
                    </td>
                  </tr>
                </c:forEach>
              </tbody>
            </table>
          </c:otherwise>
        </c:choose>
      </div>
    </div>

    <!-- Exam Card -->
    <div class="card">
      <div class="card-header">
        <h2>📝 Certification Exam</h2>
      </div>
      <c:choose>
        <c:when test="${requestScope.attempt == null}">
          <p style="color:var(--text-muted);margin-bottom:1rem">
            You haven't started the exam yet. You must be <span class="badge badge-selected">SELECTED</span> for an internship to take the exam.
          </p>
          <a href="${pageContext.request.contextPath}/exam/start" class="btn btn-primary">
            🚀 Start Exam
          </a>
        </c:when>
        <c:when test="${requestScope.attempt.status == 'IN_PROGRESS'}">
          <div class="alert alert-warning">⚠️ Exam in progress. Resume where you left off.</div>
          <a href="${pageContext.request.contextPath}/exam/start" class="btn btn-warning">▶ Resume Exam</a>
        </c:when>
        <c:otherwise>
          <div class="alert alert-success">
            ✅ Exam submitted. Score: <strong>${requestScope.attempt.score}</strong> / ${requestScope.attempt.totalMarks}
          </div>
          <a href="${pageContext.request.contextPath}/exam/result?attemptId=${requestScope.attempt.attemptId}"
             class="btn btn-secondary">📊 View Result</a>
        </c:otherwise>
      </c:choose>
    </div>
  </main>
</div>
</body>
</html>
