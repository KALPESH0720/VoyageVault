<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<!DOCTYPE html>
<html lang="en">
<head>
<meta charset="UTF-8"/>
<meta name="viewport" content="width=device-width, initial-scale=1"/>
<title>Register — Voyager</title>
<link rel="stylesheet" href="css/style.css"/>
</head>
<body>
<div class="auth-wrapper" style="background-image: url('images/bg4.jpg');background-repeat: no-repeat;background-size: cover;">
  <div class="auth-card" style=" background: rgba(255, 255, 255, 0.05);
  backdrop-filter: blur(20px);
  -webkit-backdrop-filter: blur(20px);
  border: 1px solid rgba(255, 255, 255, 0.2);

  box-shadow:
    0 8px 32px 0 rgba(138, 43, 226, 0.3),
    inset 0 0 10px rgba(255, 255, 255, 0.1);
  border-radius: 24px;">
    <div class="auth-logo">✈ VoyageVault</div>
    <p class="auth-sub">Create your travel account</p>

    <% if (request.getAttribute("error") != null) { %>
      <div class="alert alert-error">${error}</div>
    <% } %>

    <form action="register" method="post">
      <div class="form-group">
        <label>Full Name</label>
        <input type="text" name="fullName" placeholder="John Doe" required/>
      </div>
      <div class="form-group">
        <label>Email</label>
        <input type="email" name="email" placeholder="john@example.com" required/>
      </div>
      <div class="form-group">
        <label>Username</label>
        <input type="text" name="username" placeholder="john_doe" required autocomplete="username"/>
      </div>
      <div class="form-group">
        <label>Password</label>
        <input type="password" name="password" placeholder="••••••••" required autocomplete="new-password"/>
      </div>
      <button class="btn btn-primary btn-full"  type="submit" style="margin-top:8px;">Create Account</button>
    </form>

    <div class="auth-footer">
      Already have an account? <a href="login.jsp">Sign in</a>
    </div>
  </div>
</div>
</body>
</html>
