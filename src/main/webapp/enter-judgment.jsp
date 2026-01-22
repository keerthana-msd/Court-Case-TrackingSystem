<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ page import="com.model.User" %>
<%@ page import="com.model.Case" %>
<%
    User user = (User) session.getAttribute("user");
    if (user == null || !"JUDGE".equals(user.getRole())) {
        response.sendRedirect("login.jsp");
        return;
    }
    
    Case caseObj = (Case) request.getAttribute("case");
%>
<!DOCTYPE html>
<html>
<head>
    <meta charset="UTF-8">
    <title>Enter Judgment - Court Case Tracking System</title>
    <link rel="stylesheet" href="<%=request.getContextPath()%>/css/style.css">
    <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.0.0/css/all.min.css">
</head>
<body class="dashboard">
    <div class="header">
        <h1><i class="fas fa-gavel"></i> Court Case Tracking System</h1>
        <div class="user-info">
            <span><i class="fas fa-user-tie"></i> <%= user.getFullName() %> (Judge)</span>
        </div>
    </div>
    
    <div class="dashboard-container">
        <div class="card">
            <h3><i class="fas fa-balance-scale"></i> Enter Final Judgment</h3>
            <p><strong>Case:</strong> <%= caseObj.getCaseNumber() %> - <%= caseObj.getTitle() %></p>
            
            <form action="<%=request.getContextPath()%>/judgment" method="post">
                <input type="hidden" name="caseId" value="<%= caseObj.getCaseId() %>">
                
                <div class="form-group">
                    <label for="verdict"><i class="fas fa-gavel"></i> Verdict *</label>
                    <select id="verdict" name="verdict" required>
                        <option value="">Select Verdict</option>
                        <% if ("CRIMINAL".equals(caseObj.getCaseType())) { %>
                            <option value="GUILTY">Guilty</option>
                            <option value="NOT_GUILTY">Not Guilty</option>
                        <% } else { %>
                            <option value="FAVOR_PLAINTIFF">In Favor of Plaintiff</option>
                            <option value="FAVOR_DEFENDANT">In Favor of Defendant</option>
                            <option value="DISMISSED">Case Dismissed</option>
                        <% } %>
                    </select>
                </div>
                
                <div class="form-group">
                    <label for="judgmentText"><i class="fas fa-file-alt"></i> Judgment Text *</label>
                    <textarea id="judgmentText" name="judgmentText" rows="10" required
                              placeholder="Enter the complete judgment text including reasoning, findings, and orders..."></textarea>
                </div>
                
                <div class="form-group">
                    <label for="penalties"><i class="fas fa-exclamation-circle"></i> Penalties/Orders</label>
                    <textarea id="penalties" name="penalties" rows="4"
                              placeholder="Enter any penalties, fines, compensation, or other orders (if applicable)..."></textarea>
                </div>
                
                <div class="alert alert-warning">
                    <i class="fas fa-info-circle"></i> <strong>Note:</strong> Once judgment is entered, the case will be automatically closed.
                </div>
                
                <button type="submit" class="btn btn-primary">
                    <i class="fas fa-check"></i> Enter Judgment & Close Case
                </button>
                <a href="<%=request.getContextPath()%>/case/view/<%= caseObj.getCaseId() %>" class="btn btn-secondary">
                    <i class="fas fa-times"></i> Cancel
                </a>
            </form>
        </div>
    </div>
</body>
</html>
