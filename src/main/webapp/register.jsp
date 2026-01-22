<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<!DOCTYPE html>
<html>
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Court Case Tracking System - Register</title>
    <link rel="stylesheet" href="css/style.css">
    <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.0.0/css/all.min.css">
</head>
<body>
    <div class="login-container">
        <div class="login-form">
            <div style="text-align: center; margin-bottom: 2rem;">
                <i class="fas fa-gavel" style="font-size: 3rem; color: var(--primary); margin-bottom: 1rem;"></i>
            </div>
            <h2>Court Case Tracking</h2>
            <h3>User Registration</h3>
            
            <% String error = request.getParameter("error");
               String message = request.getParameter("message");
               if (error != null) { %>
                <div class="error-message">
                    <i class="fas fa-exclamation-triangle"></i>
                    <% if ("username_exists".equals(error)) { %>
                        Username already exists. Please choose a different username.
                    <% } else if ("registration_failed".equals(error)) { %>
                        Registration failed. Please try again.
                    <% } %>
                </div>
            <% } %>
            
            <% if (message != null && "registration_success".equals(message)) { %>
                <div class="success-message">
                    <i class="fas fa-check-circle"></i>
                    Registration successful! You can now login.
                </div>
            <% } %>
            
            <form action="login" method="post">
                <input type="hidden" name="action" value="register">
                
                <div class="form-group">
                    <label for="fullName"><i class="fas fa-user"></i> Full Name</label>
                    <input type="text" id="fullName" name="fullName" placeholder="Enter your full name" required>
                </div>
                
                <div class="form-group">
                    <label for="username"><i class="fas fa-user-circle"></i> Username</label>
                    <input type="text" id="username" name="username" placeholder="Choose a username" required>
                </div>
                
                <div class="form-group">
                    <label for="email"><i class="fas fa-envelope"></i> Email</label>
                    <input type="email" id="email" name="email" placeholder="Enter your email" required>
                </div>
                
                <div class="form-group">
                    <label for="phone"><i class="fas fa-phone"></i> Phone</label>
                    <input type="tel" id="phone" name="phone" placeholder="Enter your phone number">
                </div>
                
                <div class="form-group">
                    <label for="password"><i class="fas fa-lock"></i> Password</label>
                    <input type="password" id="password" name="password" placeholder="Create a password" required>
                </div>
                
                <div class="form-group">
                    <label for="role"><i class="fas fa-user-tag"></i> Role</label>
                    <select id="role" name="role" required>
                        <option value="">Select your role</option>
                        <option value="JUDGE">Judge</option>
                        <option value="CLERK">Clerk</option>
                        <option value="LAWYER">Lawyer</option>
                        <option value="CITIZEN">Citizen</option>
                    </select>
                </div>
                
                <button type="submit" class="login-btn">
                    <i class="fas fa-user-plus"></i> Register
                </button>
            </form>
            
            <div class="register-link">
                <p>Already have an account? <a href="login.jsp">Login here</a></p>
            </div>
        </div>
    </div>
</body>
</html>