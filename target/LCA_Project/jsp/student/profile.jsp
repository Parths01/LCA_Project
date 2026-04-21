<%@ page contentType="text/html;charset=UTF-8" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="fmt" uri="http://java.sun.com/jsp/jstl/fmt" %>
<%
  com.lca.model.User sessionUser = (com.lca.model.User) session.getAttribute("user");
  if (sessionUser == null || !"STUDENT".equals(sessionUser.getRole())) {
    response.sendRedirect(request.getContextPath() + "/jsp/auth/login.jsp"); return;
  }
  String initials = sessionUser.getName().substring(0,1).toUpperCase();
%>
<!DOCTYPE html>
<html lang="en">
<head>
  <meta charset="UTF-8">
  <title>Student Profile – LCA System</title>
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
      <a href="${pageContext.request.contextPath}/student/internships" class="nav-link">
        <span class="icon">💼</span> Browse Internships</a>
      <a href="${pageContext.request.contextPath}/student/profile" class="nav-link active">
        <span class="icon">👤</span> My Profile</a>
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
        🚪 Logout</a>
    </div>
  </aside>

  <main class="main-content">
    <div class="page-header">
      <h1>👤 My Profile</h1>
      <p>Update your personal information and academic details</p>
    </div>

    <% if ("updated".equals(request.getParameter("msg"))) { %>
      <div class="alert alert-success">✅ Profile updated successfully!</div>
    <% } %>
    <% if (request.getAttribute("error") != null) { %>
      <div class="alert alert-danger">${requestScope.error}</div>
    <% } %>

    <div class="card" style="max-width:600px">
      <div class="card-header"><h2>Edit Profile</h2></div>
      <form action="${pageContext.request.contextPath}/student/profile" method="post">
        <div class="form-row">
          <div class="form-group">
            <label class="form-label">Full Name</label>
            <input type="text" name="name" class="form-control"
                   value="${requestScope.student.name}" required>
          </div>
          <div class="form-group">
            <label class="form-label">Email</label>
            <input type="email" class="form-control"
                   value="${requestScope.student.email}" disabled
                   style="opacity:.6;cursor:not-allowed">
          </div>
        </div>
        <div class="form-row">
          <div class="form-group">
            <label class="form-label">Course</label>
            <select name="course" class="form-control" required>
              <c:forEach items="${['MCA','BCA','B.Tech','M.Tech','MBA']}" var="c">
                <option value="${c}" ${requestScope.student.course == c ? 'selected' : ''}>${c}</option>
              </c:forEach>
            </select>
          </div>
          <div class="form-group">
            <label class="form-label">CGPA</label>
            <input type="number" name="cgpa" class="form-control"
                   value="${requestScope.student.cgpa}" step="0.01" min="0" max="10" required>
          </div>
        </div>
        <div class="form-group">
          <label class="form-label">Phone Number</label>
          <input type="tel" name="phone" class="form-control"
                 value="${requestScope.student.phone}">
        </div>
        <button type="submit" class="btn btn-primary">💾 Save Changes</button>
      </form>
    </div>
  </main>
</div>
</body>
</html>
