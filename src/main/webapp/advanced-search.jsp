<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ page import="com.model.User" %>
<%
    User user = (User) session.getAttribute("user");
    if (user == null) {
        response.sendRedirect("login.jsp");
        return;
    }
%>
<!DOCTYPE html>
<html>
<head>
    <meta charset="UTF-8">
    <title>Search Cases - Court Case Tracking System</title>
    <link rel="stylesheet" href="<%=request.getContextPath()%>/css/style.css">
    <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.0.0/css/all.min.css">
</head>
<body class="dashboard">
    <div class="header">
        <h1><i class="fas fa-search"></i> Search Cases</h1>
        <div class="user-info">
            <span><i class="fas fa-user"></i> <%= user.getFullName() %> (<%= user.getRole() %>)</span>
            <% if ("JUDGE".equals(user.getRole())) { %>
                <a href="<%=request.getContextPath()%>/judge-dashboard" class="btn btn-secondary"><i class="fas fa-home"></i> Dashboard</a>
            <% } else { %>
                <a href="<%=request.getContextPath()%>/dashboard" class="btn btn-secondary"><i class="fas fa-home"></i> Dashboard</a>
            <% } %>
            <a href="<%=request.getContextPath()%>/case/" class="btn btn-primary"><i class="fas fa-list"></i> All Cases</a>
        </div>
    </div>
    
    <div class="dashboard-container">
        <div class="card">
            <h3><i class="fas fa-search"></i> Search Cases</h3>
            <p>Enter search criteria to find specific cases in the system.</p>
            
            <form action="<%=request.getContextPath()%>/case/search" method="get" style="margin-top: 2rem;">
                <div class="form-row">
                    <div class="form-col">
                        <label><i class="fas fa-hashtag"></i> Case Number</label>
                        <input type="text" name="caseNumber" placeholder="e.g., CIV/2024/0001" style="font-family: monospace;">
                    </div>
                    <div class="form-col">
                        <label><i class="fas fa-search"></i> Search Term</label>
                        <input type="text" name="q" placeholder="Search by title, plaintiff, defendant...">
                    </div>
                </div>
                
                <div class="form-row">
                    <div class="form-col">
                        <label><i class="fas fa-tag"></i> Case Type</label>
                        <select name="caseType">
                            <option value="">All Types</option>
                            <option value="CIVIL">Civil</option>
                            <option value="CRIMINAL">Criminal</option>
                        </select>
                    </div>
                    <div class="form-col">
                        <label><i class="fas fa-info-circle"></i> Status</label>
                        <select name="status">
                            <option value="">All Status</option>
                            <option value="FILED">Filed</option>
                            <option value="HEARING">Hearing</option>
                            <option value="EVIDENCE">Evidence</option>
                            <option value="JUDGMENT">Judgment</option>
                            <option value="CLOSED">Closed</option>
                        </select>
                    </div>
                </div>
                
                <button type="submit" class="btn btn-primary" style="margin-top: 1rem;">
                    <i class="fas fa-search"></i> Search Cases
                </button>
            </form>
        </div>
    </div>
</body>
</html>