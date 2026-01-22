<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ page import="com.model.User" %>
<%@ page import="com.util.LanguageUtil" %>
<%
    User user = (User) session.getAttribute("user");
    if (user == null) {
        response.sendRedirect("login.jsp");
        return;
    }
    
    String success = request.getParameter("success");
    String error = request.getParameter("error");
    
    String lang = (String) session.getAttribute("userLanguage");
    if (lang == null) lang = "en";
%>
<!DOCTYPE html>
<html>
<head>
    <meta charset="UTF-8">
    <title>Settings - Court Case Tracking System</title>
    <link rel="stylesheet" href="<%=request.getContextPath()%>/css/style.css">
    <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.0.0/css/all.min.css">
</head>
<body class="dashboard">
    <div class="header">
        <h1><i class="fas fa-gavel"></i> Court Case Tracking System</h1>
        <div class="user-info">
            <span><i class="fas fa-user-circle"></i> <%= user.getFullName() %> (<%= user.getRole() %>)</span>
            <a href="<%=request.getContextPath()%>/dashboard" class="btn btn-sm"><i class="fas fa-home"></i> <%= LanguageUtil.translate("dashboard", lang) %></a>
        </div>
    </div>
    
    <div class="dashboard-container">
        <% if (success != null) { %>
            <div class="alert alert-success">
                <i class="fas fa-check-circle"></i>
                <% if ("profile_updated".equals(success)) { %>
                    Profile updated successfully!
                <% } else if ("password_changed".equals(success)) { %>
                    Password changed successfully!
                <% } else if ("preferences_updated".equals(success)) { %>
                    Preferences updated successfully!
                <% } %>
            </div>
        <% } %>
        
        <% if (error != null) { %>
            <div class="alert alert-danger">
                <i class="fas fa-exclamation-triangle"></i>
                <% if ("update_failed".equals(error)) { %>
                    Failed to update profile. Please try again.
                <% } else if ("password_mismatch".equals(error)) { %>
                    New passwords do not match!
                <% } else if ("wrong_password".equals(error)) { %>
                    Current password is incorrect!
                <% } else if ("password_change_failed".equals(error)) { %>
                    Failed to change password. Please try again.
                <% } %>
            </div>
        <% } %>
        
        <!-- Profile Settings -->
        <div class="card">
            <h3><i class="fas fa-user-cog"></i> <%= LanguageUtil.translate("profile_settings", lang) %></h3>
            <form action="<%=request.getContextPath()%>/settings" method="post">
                <input type="hidden" name="action" value="updateProfile">
                
                <div class="form-group">
                    <label for="username"><i class="fas fa-user"></i> <%= LanguageUtil.translate("username", lang) %></label>
                    <input type="text" id="username" value="<%= user.getUsername() %>" disabled>
                    <small><%= lang.equals("en") ? "Username cannot be changed" : lang.equals("hi") ? "उपयोगकर्ता नाम नहीं बदला जा सकता" : lang.equals("te") ? "వినియోగదారు పేరు మార్చలేరు" : lang.equals("ta") ? "பயனர் பெயரை மாற்ற முடியாது" : "ব্যবহারকারীর নাম পরিবর্তন করা যাবে না" %></small>
                </div>
                
                <div class="form-group">
                    <label for="fullName"><i class="fas fa-id-card"></i> <%= LanguageUtil.translate("full_name", lang) %> *</label>
                    <input type="text" id="fullName" name="fullName" value="<%= user.getFullName() %>" required>
                </div>
                
                <div class="form-group">
                    <label for="email"><i class="fas fa-envelope"></i> <%= LanguageUtil.translate("email", lang) %> *</label>
                    <input type="email" id="email" name="email" value="<%= user.getEmail() %>" required>
                </div>
                
                <div class="form-group">
                    <label for="phone"><i class="fas fa-phone"></i> <%= LanguageUtil.translate("phone", lang) %></label>
                    <input type="tel" id="phone" name="phone" value="<%= user.getPhone() != null ? user.getPhone() : "" %>">
                </div>
                
                <div class="form-group">
                    <label for="role"><i class="fas fa-user-tag"></i> <%= LanguageUtil.translate("role", lang) %></label>
                    <input type="text" id="role" value="<%= user.getRole() %>" disabled>
                    <small><%= lang.equals("en") ? "Role cannot be changed" : lang.equals("hi") ? "भूमिका नहीं बदली जा सकती" : lang.equals("te") ? "పాత్ర మార్చలేరు" : lang.equals("ta") ? "பங்கை மாற்ற முடியாது" : "ভূমিকা পরিবর্তন করা যাবে না" %></small>
                </div>
                
                <button type="submit" class="btn btn-primary">
                    <i class="fas fa-save"></i> <%= LanguageUtil.translate("update_profile", lang) %>
                </button>
            </form>
        </div>
        
        <!-- Change Password -->
        <div class="card">
            <h3><i class="fas fa-key"></i> <%= LanguageUtil.translate("change_password", lang) %></h3>
            <form action="<%=request.getContextPath()%>/settings" method="post">
                <input type="hidden" name="action" value="changePassword">
                
                <div class="form-group">
                    <label for="currentPassword"><i class="fas fa-lock"></i> <%= LanguageUtil.translate("current_password", lang) %> *</label>
                    <input type="password" id="currentPassword" name="currentPassword" required>
                </div>
                
                <div class="form-group">
                    <label for="newPassword"><i class="fas fa-lock"></i> <%= LanguageUtil.translate("new_password", lang) %> *</label>
                    <input type="password" id="newPassword" name="newPassword" required minlength="6">
                    <small><%= lang.equals("en") ? "Minimum 6 characters" : lang.equals("hi") ? "न्यूनतम 6 वर्ण" : lang.equals("te") ? "కనీసం 6 అక్షరాలు" : lang.equals("ta") ? "குறைந்தது 6 எழுத்துக்கள்" : "সর্বনিম্ন ৬টি অক্ষর" %></small>
                </div>
                
                <div class="form-group">
                    <label for="confirmPassword"><i class="fas fa-lock"></i> <%= LanguageUtil.translate("confirm_password", lang) %> *</label>
                    <input type="password" id="confirmPassword" name="confirmPassword" required minlength="6">
                </div>
                
                <button type="submit" class="btn btn-warning">
                    <i class="fas fa-key"></i> <%= LanguageUtil.translate("change_password", lang) %>
                </button>
            </form>
        </div>
        
        <!-- Language & Theme Settings -->
        <div class="card">
            <h3><i class="fas fa-palette"></i> <%= LanguageUtil.translate("language_theme", lang) %></h3>
            <form action="<%=request.getContextPath()%>/settings" method="post">
                <input type="hidden" name="action" value="updatePreferences">
                
                <div class="form-group">
                    <label for="language"><i class="fas fa-globe"></i> <%= LanguageUtil.translate("language", lang) %></label>
                    <select id="language" name="language" class="form-control">
                        <option value="en" <%= "en".equals(session.getAttribute("userLanguage")) ? "selected" : "" %>>English</option>
                        <option value="hi" <%= "hi".equals(session.getAttribute("userLanguage")) ? "selected" : "" %>>हिंदी (Hindi)</option>
                        <option value="te" <%= "te".equals(session.getAttribute("userLanguage")) ? "selected" : "" %>>తెలుగు (Telugu)</option>
                        <option value="ta" <%= "ta".equals(session.getAttribute("userLanguage")) ? "selected" : "" %>>தமிழ் (Tamil)</option>
                        <option value="bn" <%= "bn".equals(session.getAttribute("userLanguage")) ? "selected" : "" %>>বাংলা (Bengali)</option>
                        <option value="kn" <%= "kn".equals(session.getAttribute("userLanguage")) ? "selected" : "" %>>ಕನ್ನಡ (Kannada)</option>
                    </select>
                </div>
                
                <div class="form-group">
                    <label for="theme"><i class="fas fa-moon"></i> <%= LanguageUtil.translate("theme", lang) %></label>
                    <select id="theme" name="theme" class="form-control">
                        <option value="light" <%= "light".equals(session.getAttribute("userTheme")) || session.getAttribute("userTheme") == null ? "selected" : "" %>><%= LanguageUtil.translate("light_mode", lang) %></option>
                        <option value="dark" <%= "dark".equals(session.getAttribute("userTheme")) ? "selected" : "" %>><%= LanguageUtil.translate("dark_mode", lang) %></option>
                    </select>
                </div>
                
                <button type="submit" class="btn btn-success">
                    <i class="fas fa-save"></i> <%= LanguageUtil.translate("save_preferences", lang) %>
                </button>
            </form>
        </div>
    </div>
    
    <style>
        .alert {
            padding: 1rem;
            margin-bottom: 1rem;
            border-radius: 5px;
            border-left: 4px solid;
        }
        .alert-success {
            background: #d4edda;
            border-color: #28a745;
            color: #155724;
        }
        .alert-danger {
            background: #f8d7da;
            border-color: #dc3545;
            color: #721c24;
        }
        .form-control {
            width: 100%;
            padding: 0.75rem;
            border: 1px solid #ddd;
            border-radius: 5px;
            font-size: 1rem;
        }
        .btn-success {
            background: #28a745;
            border-color: #28a745;
        }
        .btn-success:hover {
            background: #218838;
            border-color: #1e7e34;
        }
        small {
            display: block;
            margin-top: 0.25rem;
            color: #6c757d;
            font-size: 0.875rem;
        }
        
        /* Dark theme styles */
        body.dark-theme {
            background-color: #1a1a1a;
            color: #e0e0e0;
        }
        body.dark-theme .header {
            background: #2d2d2d;
            border-bottom: 1px solid #444;
        }
        body.dark-theme .card {
            background: #2d2d2d;
            border: 1px solid #444;
        }
        body.dark-theme .form-control {
            background: #3d3d3d;
            border-color: #555;
            color: #e0e0e0;
        }
        body.dark-theme .alert-success {
            background: #1e4d2b;
            border-color: #28a745;
            color: #a3d9a5;
        }
        body.dark-theme .alert-danger {
            background: #4d1e24;
            border-color: #dc3545;
            color: #f5a3a8;
        }
    </style>
    
    <script>
        // Apply theme on page load
        document.addEventListener('DOMContentLoaded', function() {
            const theme = '<%= session.getAttribute("userTheme") != null ? session.getAttribute("userTheme") : "light" %>';
            if (theme === 'dark') {
                document.body.classList.add('dark-theme');
            }
        });
        
        // Preview theme change
        document.addEventListener('DOMContentLoaded', function() {
            const themeSelect = document.getElementById('theme');
            if (themeSelect) {
                themeSelect.addEventListener('change', function() {
                    if (this.value === 'dark') {
                        document.body.classList.add('dark-theme');
                    } else {
                        document.body.classList.remove('dark-theme');
                    }
                });
            }
        });
    </script>
</body>
</html>
