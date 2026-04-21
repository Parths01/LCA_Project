<%@ page contentType="text/html;charset=UTF-8" %>
<!DOCTYPE html>
<html lang="en">
<head>
  <meta charset="UTF-8">
  <title>Access Denied – LCA System</title>
  <link rel="stylesheet" href="${pageContext.request.contextPath}/css/style.css">
</head>
<body>
<div style="min-height:100vh;display:flex;align-items:center;justify-content:center;flex-direction:column;gap:1rem;text-align:center;background:var(--dark);padding:2rem">
  <div style="font-size:5rem">🔒</div>
  <h1 style="font-size:2rem;color:var(--danger)">403 – Access Denied</h1>
  <p style="color:var(--text-muted);max-width:400px">
    You don't have permission to access this page. Please log in with the correct account.
  </p>
  <div class="d-flex gap-2">
    <a href="${pageContext.request.contextPath}/jsp/auth/login.jsp" class="btn btn-primary">🔐 Go to Login</a>
    <a href="javascript:history.back()" class="btn btn-secondary">← Go Back</a>
  </div>
</div>
</body>
</html>
