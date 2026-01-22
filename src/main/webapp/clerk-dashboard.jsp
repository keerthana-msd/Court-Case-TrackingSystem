<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ page import="com.model.User" %>
<%@ page import="com.model.Case" %>
<%@ page import="java.util.List" %>
<%@ page import="com.util.LanguageUtil" %>
<%
    User user = (User) session.getAttribute("user");
    if (user == null || !"CLERK".equals(user.getRole())) {
        response.sendRedirect("login.jsp");
        return;
    }
    
    List<Case> cases = (List<Case>) request.getAttribute("cases");
    List<User> judges = (List<User>) request.getAttribute("judges");
    Integer totalCases = (Integer) request.getAttribute("totalCases");
    
    String lang = (String) session.getAttribute("userLanguage");
    if (lang == null) lang = "en";
%>
<!DOCTYPE html>
<html>
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Clerk Dashboard - Court Case Tracking System</title>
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
        <h1><i class="fas fa-gavel"></i> <%= LanguageUtil.translate("court_case_tracking_system", lang) %></h1>
        <div class="user-info">
            <span><i class="fas fa-user-circle"></i> <%= LanguageUtil.translate("welcome", lang) %>, <%= user.getFullName() %> (Clerk)</span>
            <a href="settings" class="btn btn-sm" style="background: #6c757d; color: white; margin-right: 0.5rem;"><i class="fas fa-cog"></i> <%= LanguageUtil.translate("settings", lang) %></a>
            <form action="login" method="post" style="display: inline;">
                <input type="hidden" name="action" value="logout">
                <button type="submit" class="logout-btn"><i class="fas fa-sign-out-alt"></i> <%= LanguageUtil.translate("logout", lang) %></button>
            </form>
        </div>
    </div>
    
    <div class="dashboard-container">
        <% 
            String success = request.getParameter("success");
            String error = request.getParameter("error");
        %>
        <% if (success != null) { %>
            <div class="alert alert-success">
                <i class="fas fa-check-circle"></i> 
                <% if ("case_created".equals(success)) { %>
                    Case registered successfully!
                <% } else { %>
                    Operation completed successfully!
                <% } %>
            </div>
        <% } %>
        
        <% if (error != null) { %>
            <div class="alert alert-error">
                <i class="fas fa-exclamation-triangle"></i> 
                <% if ("creation_failed".equals(error)) { %>
                    Failed to create case. Please try again.
                <% } else { %>
                    An error occurred. Please try again.
                <% } %>
            </div>
        <% } %>
        <div class="card">
            <h3><i class="fas fa-tachometer-alt"></i> <%= LanguageUtil.translate("clerk_dashboard_title", lang) %></h3>
            <p><%= LanguageUtil.translate("clerk_dashboard_desc", lang) %></p>
        </div>
        
        <div class="card">
            <h3><i class="fas fa-bolt"></i> <%= LanguageUtil.translate("quick_actions", lang) %></h3>
            <div class="quick-actions">
                <a href="case/new" class="btn btn-primary">
                    <i class="fas fa-plus-circle"></i> <%= LanguageUtil.translate("register_new_case", lang) %>
                </a>
                <a href="case/" class="btn btn-success">
                    <i class="fas fa-list"></i> <%= LanguageUtil.translate("view_all_cases", lang) %>
                </a>
                <a href="case/search" class="btn btn-warning">
                    <i class="fas fa-search"></i> <%= LanguageUtil.translate("search_cases", lang) %>
                </a>
                <a href="reports.jsp" class="btn btn-primary">
                    <i class="fas fa-chart-bar"></i> Reports
                </a>
                <a href="notifications.jsp" class="btn btn-success">
                    <i class="fas fa-envelope"></i> Notifications
                </a>
            </div>
        </div>
        
        <div class="card">
            <h3><i class="fas fa-clock"></i> <%= LanguageUtil.translate("recent_activities", lang) %></h3>
            <div style="padding: 1rem; background: var(--light); border-radius: 12px; border-left: 4px solid var(--primary);">
                <p><i class="fas fa-info-circle"></i> <%= LanguageUtil.translate("recent_activities_desc", lang) %></p>
            </div>
        </div>
        
        <div class="card">
            <h3><i class="fas fa-chart-bar"></i> <%= LanguageUtil.translate("case_statistics", lang) %></h3>
            <div class="stats-grid">
                <div class="stat-card blue">
                    <h4><i class="fas fa-folder"></i> <%= LanguageUtil.translate("total_cases", lang) %></h4>
                    <div class="number"><%= totalCases != null ? totalCases : 0 %></div>
                    <p><%= LanguageUtil.translate("all_registered_cases", lang) %></p>
                </div>
                <div class="stat-card orange">
                    <h4><i class="fas fa-hourglass-half"></i> <%= LanguageUtil.translate("pending_cases", lang) %></h4>
                    <div class="number"><%= cases != null ? cases.stream().mapToInt(c -> "FILED".equals(c.getStatus()) || "HEARING".equals(c.getStatus()) ? 1 : 0).sum() : 0 %></div>
                    <p><%= LanguageUtil.translate("awaiting_action", lang) %></p>
                </div>
                <div class="stat-card green">
                    <h4><i class="fas fa-check-circle"></i> <%= LanguageUtil.translate("closed_cases", lang) %></h4>
                    <div class="number"><%= cases != null ? cases.stream().mapToInt(c -> "CLOSED".equals(c.getStatus()) ? 1 : 0).sum() : 0 %></div>
                    <p><%= LanguageUtil.translate("successfully_completed", lang) %></p>
                </div>
            </div>
        </div>
        
        <div class="card">
            <h3><i class="fas fa-lightbulb"></i> <%= LanguageUtil.translate("quick_tips", lang) %></h3>
            <div style="display: grid; grid-template-columns: repeat(auto-fit, minmax(300px, 1fr)); gap: 1rem;">
                <div style="padding: 1rem; background: #f0f9ff; border-radius: 8px; border-left: 3px solid #0ea5e9;">
                    <h4 style="color: #0369a1; margin-bottom: 0.5rem;"><i class="fas fa-file-alt"></i> <%= LanguageUtil.translate("case_registration", lang) %></h4>
                    <p style="font-size: 0.9rem; color: #0369a1;"><%= LanguageUtil.translate("case_registration_tip", lang) %></p>
                </div>
                <div style="padding: 1rem; background: #f0fdf4; border-radius: 8px; border-left: 3px solid #22c55e;">
                    <h4 style="color: #166534; margin-bottom: 0.5rem;"><i class="fas fa-users"></i> <%= LanguageUtil.translate("judge_assignment", lang) %></h4>
                    <p style="font-size: 0.9rem; color: #166534;"><%= LanguageUtil.translate("judge_assignment_tip", lang) %></p>
                </div>
            </div>
        </div>
    </div>
</body>
<style>
    .alert {
        padding: 1rem 1.5rem;
        margin-bottom: 1.5rem;
        border-radius: 8px;
        display: flex;
        align-items: center;
        gap: 0.75rem;
    }
    
    .alert-success {
        background: linear-gradient(135deg, #dcfce7 0%, #bbf7d0 100%);
        color: #166534;
        border: 1px solid #bbf7d0;
    }
    
    .alert-error {
        background: linear-gradient(135deg, #fee2e2 0%, #fecaca 100%);
        color: #dc2626;
        border: 1px solid #fecaca;
    }
</style>
</html>