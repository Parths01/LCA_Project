<%@ page contentType="text/html;charset=UTF-8" %>
<!DOCTYPE html>
<html lang="en">
<head>
  <meta charset="UTF-8">
  <title>Page Not Found – LCA System</title>
  <link rel="stylesheet" href="${pageContext.request.contextPath}/css/style.css">
</head>
<body>
<div style="min-height:100vh;display:flex;align-items:center;justify-content:center;flex-direction:column;gap:1rem;text-align:center;background:var(--dark);padding:2rem">
  <div style="font-size:5rem">🔍</div>
  <h1 style="font-size:2rem;color:var(--warning)">404 – Page Not Found</h1>
  <p style="color:var(--text-muted);max-width:400px">
    The page you are looking for does not exist or has been moved.
  </p>
  <a href="${pageContext.request.contextPath}/jsp/auth/login.jsp" class="btn btn-primary">🏠 Go Home</a>
</div>
</body>
</html>
