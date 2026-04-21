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
  <title>Companies – LCA Admin</title>
  <link rel="stylesheet" href="${pageContext.request.contextPath}/css/style.css">
</head>
<body>
<div class="layout">
  <aside class="sidebar">
    <div class="sidebar-brand"><h2>🎓 LCA System</h2><p>Admin Panel</p></div>
    <nav class="sidebar-nav">
      <div class="nav-label">Management</div>
      <a href="${pageContext.request.contextPath}/admin/dashboard"    class="nav-link"><span class="icon">📊</span> Dashboard</a>
      <a href="${pageContext.request.contextPath}/admin/companies"    class="nav-link active"><span class="icon">🏢</span> Companies</a>
      <a href="${pageContext.request.contextPath}/admin/internships"  class="nav-link"><span class="icon">💼</span> Internships</a>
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
      <h1>🏢 Company Management</h1>
      <p>Add, edit, or delete companies and their eligibility criteria</p>
    </div>

    <% if ("success".equals(request.getParameter("msg"))) { %>
      <div class="alert alert-success">✅ Operation completed successfully.</div>
    <% } %>

    <!-- Add Company Form -->
    <div class="card">
      <div class="card-header"><h2>➕ Add New Company</h2></div>
      <form action="${pageContext.request.contextPath}/admin/companies" method="post">
        <input type="hidden" name="action" value="add">
        <div class="form-row">
          <div class="form-group">
            <label class="form-label">Company Name</label>
            <input type="text" name="companyName" class="form-control" placeholder="Infosys Ltd." required>
          </div>
          <div class="form-group">
            <label class="form-label">Location</label>
            <input type="text" name="location" class="form-control" placeholder="Pune" required>
          </div>
          <div class="form-group">
            <label class="form-label">Minimum CGPA</label>
            <input type="number" name="eligibilityCgpa" class="form-control"
                   placeholder="7.00" step="0.01" min="0" max="10" required>
          </div>
        </div>
        <button type="submit" class="btn btn-primary">➕ Add Company</button>
      </form>
    </div>

    <!-- Companies Table -->
    <div class="card">
      <div class="card-header"><h2>📋 All Companies (${requestScope.companies.size()})</h2></div>
      <div class="table-wrapper">
        <table>
          <thead>
            <tr><th>#</th><th>Company Name</th><th>Location</th><th>Min CGPA</th><th>Actions</th></tr>
          </thead>
          <tbody>
            <c:forEach items="${requestScope.companies}" var="c" varStatus="i">
              <tr>
                <td>${i.count}</td>
                <td><strong>${c.companyName}</strong></td>
                <td>📍 ${c.location}</td>
                <td><span class="badge badge-applied"><fmt:formatNumber value="${c.eligibilityCgpa}" pattern="0.00"/></span></td>
                <td>
                  <div class="d-flex gap-1">
                    <!-- Edit (inline form via modal would be ideal; using simple inline for simplicity) -->
                    <button class="btn btn-warning btn-sm"
                      onclick="editCompany(${c.companyId},'${c.companyName}','${c.location}',${c.eligibilityCgpa})">
                      ✏️ Edit
                    </button>
                    <form action="${pageContext.request.contextPath}/admin/companies" method="post"
                          style="display:inline"
                          onsubmit="return confirm('Delete ${c.companyName}? This will also delete related internships.')">
                      <input type="hidden" name="action"    value="delete">
                      <input type="hidden" name="companyId" value="${c.companyId}">
                      <button type="submit" class="btn btn-danger btn-sm">🗑️ Delete</button>
                    </form>
                  </div>
                </td>
              </tr>
            </c:forEach>
          </tbody>
        </table>
      </div>
    </div>

    <!-- Edit Modal (simple inline) -->
    <div id="editModal" class="hidden" style="position:fixed;inset:0;background:rgba(0,0,0,.7);display:none;align-items:center;justify-content:center;z-index:999">
      <div class="card" style="max-width:500px;width:100%;margin:0">
        <div class="card-header">
          <h2>✏️ Edit Company</h2>
          <button onclick="closeModal()" class="btn btn-secondary btn-sm">✕</button>
        </div>
        <form action="${pageContext.request.contextPath}/admin/companies" method="post">
          <input type="hidden" name="action" value="update">
          <input type="hidden" name="companyId" id="editId">
          <div class="form-group"><label class="form-label">Company Name</label>
            <input type="text" name="companyName" id="editName" class="form-control" required>
          </div>
          <div class="form-group"><label class="form-label">Location</label>
            <input type="text" name="location" id="editLoc" class="form-control" required>
          </div>
          <div class="form-group"><label class="form-label">Min CGPA</label>
            <input type="number" name="eligibilityCgpa" id="editCgpa" class="form-control"
                   step="0.01" min="0" max="10" required>
          </div>
          <div class="d-flex gap-2">
            <button type="submit" class="btn btn-primary">💾 Save</button>
            <button type="button" onclick="closeModal()" class="btn btn-secondary">Cancel</button>
          </div>
        </form>
      </div>
    </div>
    <script>
      function editCompany(id, name, loc, cgpa) {
        document.getElementById('editId').value   = id;
        document.getElementById('editName').value = name;
        document.getElementById('editLoc').value  = loc;
        document.getElementById('editCgpa').value = cgpa;
        document.getElementById('editModal').style.display = 'flex';
      }
      function closeModal() {
        document.getElementById('editModal').style.display = 'none';
      }
    </script>
  </main>
</div>
</body>
</html>
