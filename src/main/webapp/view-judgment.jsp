<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ page import="com.model.User" %>
<%@ page import="com.model.Case" %>
<%@ page import="com.model.Judgment" %>
<%
    User user = (User) session.getAttribute("user");
    if (user == null) {
        response.sendRedirect("login.jsp");
        return;
    }
    
    Case caseObj = (Case) request.getAttribute("case");
    Judgment judgment = (Judgment) request.getAttribute("judgment");
%>
<!DOCTYPE html>
<html>
<head>
    <meta charset="UTF-8">
    <title>View Judgment - Court Case Tracking System</title>
    <link rel="stylesheet" href="<%=request.getContextPath()%>/css/style.css">
    <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.0.0/css/all.min.css">
</head>
<body class="dashboard">
    <div class="header">
        <h1><i class="fas fa-gavel"></i> Court Case Tracking System</h1>
        <div class="user-info">
            <span><i class="fas fa-user-circle"></i> <%= user.getFullName() %></span>
            <a href="<%=request.getContextPath()%>/dashboard" class="btn btn-sm"><i class="fas fa-home"></i> Dashboard</a>
        </div>
    </div>
    
    <div class="dashboard-container">
        <div class="card">
            <h3><i class="fas fa-balance-scale"></i> Final Judgment</h3>
            
            <% if (judgment != null) { %>
                <div class="judgment-header">
                    <h4>Case: <%= caseObj.getCaseNumber() %> - <%= caseObj.getTitle() %></h4>
                    <p><strong>Judgment Date:</strong> <%= judgment.getJudgmentDate() %></p>
                </div>
                
                <hr>
                
                <div class="judgment-section">
                    <h4><i class="fas fa-gavel"></i> Verdict</h4>
                    <p class="verdict-badge <%= judgment.getVerdict().toLowerCase() %>">
                        <%= judgment.getVerdict().replace("_", " ") %>
                    </p>
                </div>
                
                <hr>
                
                <div class="judgment-section">
                    <h4><i class="fas fa-file-alt"></i> Judgment Text</h4>
                    <div class="judgment-text">
                        <%= judgment.getJudgmentText() %>
                    </div>
                </div>
                
                <% if (judgment.getPenalties() != null && !judgment.getPenalties().isEmpty()) { %>
                <hr>
                
                <div class="judgment-section">
                    <h4><i class="fas fa-exclamation-circle"></i> Penalties/Orders</h4>
                    <div class="penalties-text">
                        <%= judgment.getPenalties() %>
                    </div>
                </div>
                <% } %>
                
                <hr>
                
                <div class="actions-section">
                    <button onclick="window.print()" class="btn btn-primary">
                        <i class="fas fa-print"></i> Print Judgment
                    </button>
                    <a href="<%=request.getContextPath()%>/case/view/<%= caseObj.getCaseId() %>" class="btn btn-secondary">
                        <i class="fas fa-arrow-left"></i> Back to Case
                    </a>
                </div>
            <% } else { %>
                <div class="alert alert-info">
                    <i class="fas fa-info-circle"></i> No judgment has been entered for this case yet.
                </div>
                <% if ("JUDGE".equals(user.getRole())) { %>
                    <a href="<%=request.getContextPath()%>/judgment/enter/<%= caseObj.getCaseId() %>" class="btn btn-primary">
                        <i class="fas fa-plus"></i> Enter Judgment
                    </a>
                <% } %>
                <a href="<%=request.getContextPath()%>/case/view/<%= caseObj.getCaseId() %>" class="btn btn-secondary">
                    <i class="fas fa-arrow-left"></i> Back to Case
                </a>
            <% } %>
        </div>
    </div>
    
    <style>
        .judgment-text, .penalties-text {
            background: #f8f9fa;
            padding: 1.5rem;
            border-left: 4px solid #007bff;
            margin: 1rem 0;
            white-space: pre-wrap;
            line-height: 1.8;
        }
        .verdict-badge {
            display: inline-block;
            padding: 0.5rem 1rem;
            font-size: 1.2rem;
            font-weight: bold;
            border-radius: 5px;
        }
        .verdict-badge.guilty { background: #dc3545; color: white; }
        .verdict-badge.not_guilty { background: #28a745; color: white; }
        .verdict-badge.favor_plaintiff { background: #007bff; color: white; }
        .verdict-badge.favor_defendant { background: #6c757d; color: white; }
        .verdict-badge.dismissed { background: #ffc107; color: black; }
        @media print {
            .header, .actions-section, .btn { display: none; }
        }
    </style>
</body>
</html>
