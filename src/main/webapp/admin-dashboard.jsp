<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ page import="com.model.User" %>
<%@ page import="com.model.Case" %>
<%@ page import="java.util.List" %>
<%@ page import="com.util.LanguageUtil" %>
<%
    User user = (User) session.getAttribute("user");
    if (user == null || !"ADMIN".equals(user.getRole())) {
        response.sendRedirect("login.jsp");
        return;
    }
    
    List<Case> cases = (List<Case>) request.getAttribute("cases");
    List<User> users = (List<User>) request.getAttribute("users");
    Integer totalCases = (Integer) request.getAttribute("totalCases");
    
    String lang = (String) session.getAttribute("userLanguage");
    if (lang == null) lang = "en";
%>
<!DOCTYPE html>
<html>
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Admin Dashboard - Court Case Tracking System</title>
    <link rel="stylesheet" href="css/style.css">
    <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.0.0/css/all.min.css">
    <script>
        (function() {
            var theme = '<%= session.getAttribute("userTheme") != null ? session.getAttribute("userTheme") : "light" %>';
            if (theme === 'dark') {
                document.documentElement.classList.add('dark-theme');
                document.body.classList.add('dark-theme');
            }
        })();
    </script>
</head>
<body class="dashboard <%= session.getAttribute("userTheme") != null && "dark".equals(session.getAttribute("userTheme")) ? "dark-theme" : "" %>" data-theme="<%= session.getAttribute("userTheme") != null ? session.getAttribute("userTheme") : "light" %>">
    <script src="js/theme.js"></script>
    <div class="header">
        <h1><i class="fas fa-gavel"></i> Court Case Tracking System</h1>
        <div class="user-info">
            <span><i class="fas fa-user-shield"></i> <%= user.getFullName() %> (Admin)</span>
            <a href="settings" class="btn btn-sm" style="background: #6c757d; color: white; margin-right: 0.5rem;"><i class="fas fa-cog"></i> <%= LanguageUtil.translate("settings", lang) %></a>
            <form action="login" method="post" style="display: inline;">
                <input type="hidden" name="action" value="logout">
                <button type="submit" class="logout-btn"><i class="fas fa-sign-out-alt"></i> <%= LanguageUtil.translate("logout", lang) %></button>
            </form>
        </div>
    </div>
    
    <div class="dashboard-container">
        <div class="card">
            <h3><i class="fas fa-tachometer-alt"></i> <%= LanguageUtil.translate("dashboard", lang) %></h3>
            <p><%= LanguageUtil.translate("admin_dashboard_desc", lang) %></p>
        </div>
        
        <div class="card">
            <h3><i class="fas fa-bolt"></i> <%= LanguageUtil.translate("quick_actions", lang) %></h3>
            <div class="quick-actions">
                <a href="user-management" class="btn btn-primary"><i class="fas fa-users-cog"></i> <%= LanguageUtil.translate("manage_users", lang) %></a>
                <a href="case/" class="btn btn-success"><i class="fas fa-list"></i> <%= LanguageUtil.translate("all_cases", lang) %></a>
                <a href="reports.jsp" class="btn btn-warning"><i class="fas fa-chart-bar"></i> <%= LanguageUtil.translate("reports", lang) %></a>
                <a href="notifications.jsp" class="btn btn-primary"><i class="fas fa-envelope"></i> <%= LanguageUtil.translate("notifications", lang) %></a>
                <a href="case/search" class="btn btn-info"><i class="fas fa-search"></i> <%= LanguageUtil.translate("search_cases", lang) %></a>
            </div>
        </div>
        
        <div class="card">
            <h3><i class="fas fa-chart-bar"></i> <%= LanguageUtil.translate("system_overview", lang) %></h3>
            <div class="stats-grid">
                <div class="stat-card blue">
                    <h4><i class="fas fa-folder"></i> <%= LanguageUtil.translate("total_cases", lang) %></h4>
                    <div class="number"><%= totalCases != null ? totalCases : 0 %></div>
                </div>
                <div class="stat-card orange">
                    <h4><i class="fas fa-users"></i> <%= LanguageUtil.translate("users", lang) %></h4>
                    <div class="number"><%= users != null ? users.size() : 0 %></div>
                </div>
                <div class="stat-card green">
                    <h4><i class="fas fa-check"></i> <%= LanguageUtil.translate("active_cases", lang) %></h4>
                    <div class="number"><%= cases != null ? cases.stream().mapToInt(c -> "FILED".equals(c.getStatus()) || "HEARING".equals(c.getStatus()) ? 1 : 0).sum() : 0 %></div>
                </div>
            </div>
        </div>
        
        <div class="card">
            <h3><i class="fas fa-info-circle"></i> <%= LanguageUtil.translate("system_status", lang) %></h3>
            <p style="color: #22c55e;"><i class="fas fa-check-circle"></i> <%= LanguageUtil.translate("system_operational", lang) %></p>
        </div>
    </div>
</body>
</html>