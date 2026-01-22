<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<!DOCTYPE html>
<html>
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Court Case Tracking System - Login</title>
    <link rel="stylesheet" href="css/style.css">
    <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.0.0/css/all.min.css">
    <script>
        (function() {
            var theme = '<%= session.getAttribute("userTheme") != null ? session.getAttribute("userTheme") : "light" %>';
            if (theme === 'dark') {
                document.documentElement.classList.add('dark-theme');
            }
        })();
    </script>
</head>
<body <%= session.getAttribute("userTheme") != null && "dark".equals(session.getAttribute("userTheme")) ? "class=\"dark-theme\"" : "" %>>
    <script src="js/theme.js"></script>
    <div class="login-container">
        <div class="login-form">
            <div style="text-align: center; margin-bottom: 2rem;">
                <i class="fas fa-gavel" style="font-size: 3rem; color: var(--primary); margin-bottom: 1rem;"></i>
            </div>
            <h2>Court Case Tracking</h2>
            <h3>Secure Login Portal</h3>
            
            <% String error = request.getParameter("error");
               String message = request.getParameter("message");
               if (error != null) { %>
                <div class="error-message">
                    <i class="fas fa-exclamation-triangle"></i>
                    <% if ("invalid_credentials".equals(error)) { %>
                        Invalid username or password. Please try again.
                    <% } else if ("invalid_role".equals(error)) { %>
                        Invalid user role detected.
                    <% } %>
                </div>
            <% } %>
            
            <% if (message != null) { %>
                <div class="success-message">
                    <i class="fas fa-check-circle"></i>
                    <% if ("logged_out".equals(message)) { %>
                        You have been successfully logged out.
                    <% } else if ("registration_success".equals(message)) { %>
                        Registration successful! You can now login with your credentials.
                    <% } %>
                </div>
            <% } %>
            
            <form action="login" method="post">
                <input type="hidden" name="action" value="login">
                
                <div class="form-group">
                    <label for="username"><i class="fas fa-user"></i> Username</label>
                    <input type="text" id="username" name="username" placeholder="Enter your username" required>
                </div>
                
                <div class="form-group">
                    <label for="password"><i class="fas fa-lock"></i> Password</label>
                    <input type="password" id="password" name="password" placeholder="Enter your password" required>
                </div>
                
                <div class="form-group">
                    <label for="role"><i class="fas fa-user-tag"></i> Role</label>
                    <select id="role" name="role" required>
                        <option value="">Select your role</option>
                        <option value="ADMIN">Admin</option>
                        <option value="JUDGE">Judge</option>
                        <option value="CLERK">Clerk</option>
                        <option value="LAWYER">Lawyer</option>
                        <option value="CITIZEN">Citizen</option>
                    </select>
                </div>
                
                <button type="submit" class="login-btn">
                    <i class="fas fa-sign-in-alt"></i> Sign In
                </button>
            </form>
            
            <div class="register-link">
                <p>Don't have an account? <a href="register.jsp">Register here</a></p>
            </div>
        </div>
    </div>
    
    <script>
        // Add some interactive effects
        document.addEventListener('DOMContentLoaded', function() {
            const form = document.querySelector('form');
            const inputs = document.querySelectorAll('input[type="text"], input[type="password"]');
            
            inputs.forEach(input => {
                input.addEventListener('focus', function() {
                    this.parentElement.style.transform = 'translateY(-2px)';
                });
                
                input.addEventListener('blur', function() {
                    this.parentElement.style.transform = 'translateY(0)';
                });
            });
        });
    </script>
</body>
</html>