<%@ page contentType="text/html;charset=UTF-8" %>
<!DOCTYPE html>
<html lang="en">
<head>
  <meta charset="UTF-8">
  <meta name="viewport" content="width=device-width, initial-scale=1.0">
  <title>Register – LCA System</title>
  <link rel="stylesheet" href="${pageContext.request.contextPath}/css/style.css">
</head>
<body>
<div class="auth-wrapper">
  <div class="auth-card" style="max-width:520px">
    <div class="auth-logo">
      <h1>🎓 Student Registration</h1>
      <p>Create your LCA System account</p>
    </div>

    <% if (request.getAttribute("error") != null) { %>
      <div class="alert alert-danger">${requestScope.error}</div>
    <% } %>

    <form action="${pageContext.request.contextPath}/register" method="post">
      <div class="form-row">
        <div class="form-group">
          <label class="form-label">Full Name *</label>
          <input type="text" name="name" class="form-control" placeholder="Parth Suryawanshi" required>
        </div>
        <div class="form-group">
          <label class="form-label">Email Address *</label>
          <input type="email" name="email" class="form-control" placeholder="you@student.com" required>
        </div>
      </div>
      <div class="form-row">
        <div class="form-group">
          <label class="form-label">Password *</label>
          <input type="password" name="password" class="form-control" placeholder="Min 6 characters" required minlength="6">
        </div>
        <div class="form-group">
          <label class="form-label">Phone Number</label>
          <input type="tel" name="phone" class="form-control" placeholder="9876543210">
        </div>
      </div>
      <div class="form-row">
        <div class="form-group">
          <label class="form-label">Course *</label>
          <select name="course" class="form-control" required>
            <option value="">Select course</option>
            <option value="MCA">MCA</option>
            <option value="BCA">BCA</option>
            <option value="B.Tech">B.Tech</option>
            <option value="M.Tech">M.Tech</option>
            <option value="MBA">MBA</option>
          </select>
        </div>
        <div class="form-group">
          <label class="form-label">CGPA (0–10) *</label>
          <input type="number" name="cgpa" class="form-control" placeholder="8.50"
                 step="0.01" min="0" max="10" required>
        </div>
      </div>
      <button type="submit" class="btn btn-primary btn-block btn-lg" style="margin-top:.5rem">
        ✅ Register
      </button>
    </form>

    <p style="text-align:center;margin-top:1rem;font-size:.875rem;color:var(--text-muted)">
      Already registered?
      <a href="${pageContext.request.contextPath}/jsp/auth/login.jsp"
         style="color:var(--primary);text-decoration:none">Sign in</a>
    </p>
  </div>
</div>
</body>
</html>
