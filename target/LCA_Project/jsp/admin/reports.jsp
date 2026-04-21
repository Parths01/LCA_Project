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
  <title>Reports – LCA Admin</title>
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
      <a href="${pageContext.request.contextPath}/admin/applications" class="nav-link"><span class="icon">📋</span> Applications</a>
      <div class="nav-label" style="margin-top:1rem">Reports</div>
      <a href="${pageContext.request.contextPath}/admin/reports?type=1" class="nav-link active"><span class="icon">📈</span> Reports</a>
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
      <h1>📊 Reports &amp; Analytics</h1>
      <p>View all 5 system reports</p>
    </div>

    <!-- Report Tabs -->
    <div class="report-tabs">
      <a href="?type=1" class="report-tab ${reportType=='1'?'active':''}">🏢 Selected per Company</a>
      <a href="?type=2" class="report-tab ${reportType=='2'?'active':''}">📋 Application Count</a>
      <a href="?type=3" class="report-tab ${reportType=='3'?'active':''}">🏆 Exam Rank List</a>
      <a href="?type=4" class="report-tab ${reportType=='4'?'active':''}">📈 Question Analysis</a>
      <a href="?type=5" class="report-tab ${reportType=='5'?'active':''}">🔒 Security Logs</a>
    </div>

    <!-- Report 1: Students selected per company -->
    <c:if test="${reportType=='1'}">
      <div class="card">
        <div class="card-header"><h2>Report 1: Students Selected Per Company</h2></div>
        <div class="table-wrapper">
          <table>
            <thead><tr><th>#</th><th>Company</th><th>Students Selected</th></tr></thead>
            <tbody>
              <c:forEach items="${report1}" var="row" varStatus="i">
                <tr>
                  <td>${i.count}</td>
                  <td><strong>${row.companyName}</strong></td>
                  <td><span class="badge badge-selected">${row.selectedCount}</span></td>
                </tr>
              </c:forEach>
              <c:if test="${empty report1}">
                <tr><td colspan="3" style="text-align:center;color:var(--text-muted);padding:2rem">No data yet.</td></tr>
              </c:if>
            </tbody>
          </table>
        </div>
      </div>
    </c:if>

    <!-- Report 2: Application count per internship -->
    <c:if test="${reportType=='2'}">
      <div class="card">
        <div class="card-header"><h2>Report 2: Internship-wise Application Count</h2></div>
        <div class="table-wrapper">
          <table>
            <thead><tr><th>#</th><th>Company</th><th>Role</th><th>Applications</th></tr></thead>
            <tbody>
              <c:forEach items="${report2}" var="row" varStatus="i">
                <tr>
                  <td>${i.count}</td>
                  <td>${row.companyName}</td>
                  <td><strong>${row.role}</strong></td>
                  <td><span class="badge badge-applied">${row.appCount}</span></td>
                </tr>
              </c:forEach>
              <c:if test="${empty report2}">
                <tr><td colspan="4" style="text-align:center;color:var(--text-muted);padding:2rem">No data yet.</td></tr>
              </c:if>
            </tbody>
          </table>
        </div>
      </div>
    </c:if>

    <!-- Report 3: Exam Rank List -->
    <c:if test="${reportType=='3'}">
      <div class="card">
        <div class="card-header"><h2>Report 3: Exam Rank List</h2></div>
        <div class="table-wrapper">
          <table>
            <thead><tr><th>Rank</th><th>Student</th><th>Exam</th><th>Score</th><th>Total</th><th>%</th><th>Status</th></tr></thead>
            <tbody>
              <c:forEach items="${report3}" var="row" varStatus="i">
                <tr>
                  <td><strong>#${i.count}</strong></td>
                  <td>${row.studentName}</td>
                  <td>${row.examName}</td>
                  <td><strong>${row.score}</strong></td>
                  <td>${row.totalMarks}</td>
                  <td><fmt:formatNumber value="${row.score * 100 / row.totalMarks}" pattern="0.0"/>%</td>
                  <td>
                    <c:choose>
                      <c:when test="${row.status=='SUBMITTED'}"><span class="badge badge-selected">Submitted</span></c:when>
                      <c:otherwise><span class="badge badge-shortlisted">Auto-Submitted</span></c:otherwise>
                    </c:choose>
                  </td>
                </tr>
              </c:forEach>
              <c:if test="${empty report3}">
                <tr><td colspan="7" style="text-align:center;color:var(--text-muted);padding:2rem">No exam submissions yet.</td></tr>
              </c:if>
            </tbody>
          </table>
        </div>
      </div>
    </c:if>

    <!-- Report 4: Question-wise performance -->
    <c:if test="${reportType=='4'}">
      <div class="card">
        <div class="card-header"><h2>Report 4: Question-wise Performance Analysis</h2></div>
        <div class="table-wrapper">
          <table>
            <thead><tr><th>#</th><th>Question</th><th>Marks</th><th>Attempted</th><th>Correct</th><th>Accuracy</th></tr></thead>
            <tbody>
              <c:forEach items="${report4}" var="row" varStatus="i">
                <tr>
                  <td>${i.count}</td>
                  <td style="max-width:300px;font-size:.82rem">${row.questionText}</td>
                  <td>${row.marks}</td>
                  <td>${row.attempted}</td>
                  <td>${row.correctCount}</td>
                  <td>
                    <c:set var="acc" value="${row.accuracy}"/>
                    <span class="badge ${acc >= 70 ? 'badge-selected' : acc >= 40 ? 'badge-shortlisted' : 'badge-rejected'}">
                      <fmt:formatNumber value="${acc}" pattern="0.0"/>%
                    </span>
                  </td>
                </tr>
              </c:forEach>
              <c:if test="${empty report4}">
                <tr><td colspan="6" style="text-align:center;color:var(--text-muted);padding:2rem">No submissions yet.</td></tr>
              </c:if>
            </tbody>
          </table>
        </div>
      </div>
    </c:if>

    <!-- Report 5: Suspicious activity logs -->
    <c:if test="${reportType=='5'}">
      <div class="card">
        <div class="card-header"><h2>Report 5: Suspicious Activity Logs</h2></div>
        <div class="table-wrapper">
          <table>
            <thead><tr><th>#</th><th>User</th><th>Action</th><th>IP Address</th><th>Time</th></tr></thead>
            <tbody>
              <c:forEach items="${report5}" var="log" varStatus="i">
                <tr>
                  <td>${i.count}</td>
                  <td>${log.userName != null ? log.userName : 'Unknown'}</td>
                  <td style="font-size:.8rem;color:var(--danger)">${log.action}</td>
                  <td style="font-family:monospace;font-size:.8rem">${log.ipAddress}</td>
                  <td style="font-size:.78rem"><fmt:formatDate value="${log.logTime}" pattern="dd/MM/yy HH:mm:ss"/></td>
                </tr>
              </c:forEach>
              <c:if test="${empty report5}">
                <tr><td colspan="5" style="text-align:center;color:var(--text-muted);padding:2rem">🎉 No suspicious activities detected.</td></tr>
              </c:if>
            </tbody>
          </table>
        </div>
      </div>
    </c:if>
  </main>
</div>
</body>
</html>
