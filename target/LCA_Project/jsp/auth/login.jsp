<%@ page contentType="text/html;charset=UTF-8" %>
<!DOCTYPE html>
<html lang="en">
<head>
  <meta charset="UTF-8">
  <meta name="viewport" content="width=device-width, initial-scale=1.0">
  <title>Login – LCA Management System</title>
  <link rel="stylesheet" href="${pageContext.request.contextPath}/css/style.css">
  <style>
    .divider { display:flex;align-items:center;gap:1rem;margin:1rem 0;color:var(--text-muted);font-size:.8rem; }
    .divider::before,.divider::after { content:'';flex:1;height:1px;background:var(--dark-border); }
  </style>
</head>
<body>
<div class="auth-wrapper">
  <div class="auth-card">
    <div class="auth-logo">
      <h1>🎓 LCA System</h1>
      <p>Integrated Internship &amp; Examination Platform</p>
    </div>

    <%-- Messages --%>
    <% String error = request.getParameter("error");
       String msg   = request.getParameter("msg"); %>
    <% if ("invalid".equals(error)) { %>
      <div class="alert alert-danger">❌ Invalid email or password. Please try again.</div>
    <% } else if ("already_logged_in".equals(error)) { %>
      <div class="alert alert-warning">⚠️ This account is already logged in from another session.</div>
    <% } else if ("security".equals(error)) { %>
      <div class="alert alert-danger">🔒 Security alert: Session terminated. Please log in again.</div>
    <% } else if ("registered".equals(msg)) { %>
      <div class="alert alert-success">✅ Registration successful! Please log in.</div>
    <% } else if ("logged_out".equals(msg)) { %>
      <div class="alert alert-info">👋 You have been logged out successfully.</div>
    <% } %>

    <form action="${pageContext.request.contextPath}/login" method="post">
      <div class="form-group">
        <label class="form-label" for="email">Email Address</label>
        <input type="email" id="email" name="email" class="form-control"
               placeholder="admin@lca.com" required autocomplete="email">
      </div>
      <div class="form-group">
        <label class="form-label" for="password">Password</label>
        <input type="password" id="password" name="password" class="form-control"
               placeholder="••••••••" required autocomplete="current-password">
      </div>
      <button type="submit" class="btn btn-primary btn-block btn-lg" id="loginBtn">
        🔐 Sign In
      </button>
    </form>

    <div class="divider">or</div>

    <div class="text-center" style="font-size:.875rem;color:var(--text-muted)">
      New student?
      <a href="${pageContext.request.contextPath}/register"
         style="color:var(--primary);text-decoration:none;">Register here</a>
    </div>

    <div class="mt-3" style="background:rgba(255,255,255,.03);border-radius:8px;padding:.75rem;font-size:.78rem;color:var(--text-muted)">
      <strong style="color:var(--text-primary)">Demo Credentials</strong><br>
      Admin: admin@lca.com / admin123<br>
      Student: parth@student.com / admin123
    </div>
  </div>
</div>
</body>
</html>
