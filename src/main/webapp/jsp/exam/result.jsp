<%@ page contentType="text/html;charset=UTF-8" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="fmt" uri="http://java.sun.com/jsp/jstl/fmt" %>
<%
  com.lca.model.User sessionUser = (com.lca.model.User) session.getAttribute("user");
  if (sessionUser == null) { response.sendRedirect(request.getContextPath()+"/jsp/auth/login.jsp"); return; }
%>
<!DOCTYPE html>
<html lang="en">
<head>
  <meta charset="UTF-8">
  <title>Exam Result – LCA System</title>
  <link rel="stylesheet" href="${pageContext.request.contextPath}/css/style.css">
</head>
<body>
<div style="min-height:100vh;display:flex;align-items:center;justify-content:center;padding:2rem;background:var(--dark)">
  <div style="width:100%;max-width:600px">

    <!-- Result Hero -->
    <c:choose>
      <c:when test="${requestScope.passed}">
        <div class="result-hero pass">
          <div style="font-size:4rem">🎉</div>
          <div class="result-score" style="color:var(--success)">
            ${requestScope.attempt.score} / ${requestScope.attempt.totalMarks}
          </div>
          <div class="result-label text-success">🏆 Congratulations! You PASSED!</div>
          <p style="color:var(--text-muted);margin-top:.5rem">
            <fmt:formatNumber value="${requestScope.attempt.score * 100 / requestScope.attempt.totalMarks}" pattern="0.0"/>%
            — Your internship is confirmed!
          </p>
        </div>
      </c:when>
      <c:otherwise>
        <div class="result-hero fail">
          <div style="font-size:4rem">😔</div>
          <div class="result-score" style="color:var(--danger)">
            ${requestScope.attempt.score} / ${requestScope.attempt.totalMarks}
          </div>
          <div class="result-label text-danger">❌ You did not pass this time.</div>
          <p style="color:var(--text-muted);margin-top:.5rem">
            <fmt:formatNumber value="${requestScope.attempt.score * 100 / requestScope.attempt.totalMarks}" pattern="0.0"/>%
            — Required: 50%
          </p>
        </div>
      </c:otherwise>
    </c:choose>

    <!-- Summary -->
    <div class="card">
      <div class="card-header"><h2>📋 Exam Summary</h2></div>
      <table>
        <tbody>
          <tr><td style="color:var(--text-muted)">Exam</td><td><strong>${requestScope.attempt.examName}</strong></td></tr>
          <tr><td style="color:var(--text-muted)">Student</td><td>${requestScope.attempt.studentName}</td></tr>
          <tr><td style="color:var(--text-muted)">Score</td><td><strong>${requestScope.attempt.score} / ${requestScope.attempt.totalMarks}</strong></td></tr>
          <tr><td style="color:var(--text-muted)">Percentage</td>
              <td><fmt:formatNumber value="${requestScope.attempt.score * 100 / requestScope.attempt.totalMarks}" pattern="0.0"/>%</td></tr>
          <tr><td style="color:var(--text-muted)">Start Time</td>
              <td><fmt:formatDate value="${requestScope.attempt.startTime}" pattern="dd MMM yyyy, HH:mm"/></td></tr>
          <tr><td style="color:var(--text-muted)">End Time</td>
              <td><fmt:formatDate value="${requestScope.attempt.endTime}" pattern="dd MMM yyyy, HH:mm"/></td></tr>
          <tr><td style="color:var(--text-muted)">Submit Type</td>
              <td>
                <c:choose>
                  <c:when test="${requestScope.attempt.status=='AUTO_SUBMITTED'}">
                    <span class="badge badge-shortlisted">⏱ Auto-Submitted</span>
                  </c:when>
                  <c:otherwise>
                    <span class="badge badge-selected">✅ Manually Submitted</span>
                  </c:otherwise>
                </c:choose>
              </td></tr>
          <tr><td style="color:var(--text-muted)">Result</td>
              <td>
                <c:choose>
                  <c:when test="${requestScope.passed}"><span class="badge badge-selected">PASS ✓</span></c:when>
                  <c:otherwise><span class="badge badge-rejected">FAIL ✗</span></c:otherwise>
                </c:choose>
              </td></tr>
        </tbody>
      </table>
    </div>

    <div class="d-flex gap-2 justify-between mt-2">
      <a href="${pageContext.request.contextPath}/student/dashboard" class="btn btn-primary">
        🏠 Back to Dashboard
      </a>
      <a href="${pageContext.request.contextPath}/logout" class="btn btn-outline">
        🚪 Logout
      </a>
    </div>
  </div>
</div>
</body>
</html>
