<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ page import="com.model.User" %>
<%@ page import="com.model.Case" %>
<%
    User user = (User) session.getAttribute("user");
    if (user == null || (!"JUDGE".equals(user.getRole()) && !"CLERK".equals(user.getRole()))) {
        response.sendRedirect("login.jsp");
        return;
    }
    
    Case caseObj = (Case) request.getAttribute("case");
%>
<!DOCTYPE html>
<html>
<head>
    <meta charset="UTF-8">
    <title>Schedule Hearing - Court Case Tracking System</title>
    <link rel="stylesheet" href="<%=request.getContextPath()%>/css/style.css">
    <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.0.0/css/all.min.css">
</head>
<body class="dashboard">
    <div class="header">
        <h1><i class="fas fa-gavel"></i> Court Case Tracking System</h1>
        <div class="user-info">
            <span><i class="fas fa-user-circle"></i> <%= user.getFullName() %></span>
        </div>
    </div>
    
    <div class="dashboard-container">
        <div class="card">
            <h3><i class="fas fa-calendar-plus"></i> Schedule Hearing</h3>
            <p><strong>Case:</strong> <%= caseObj.getCaseNumber() %> - <%= caseObj.getTitle() %></p>
            
            <form action="<%=request.getContextPath()%>/hearing" method="post">
                <input type="hidden" name="action" value="schedule">
                <input type="hidden" name="caseId" value="<%= caseObj.getCaseId() %>">
                
                <div class="form-group">
                    <label for="hearingDate"><i class="fas fa-calendar"></i> Hearing Date *</label>
                    <input type="date" id="hearingDate" name="hearingDate" required 
                           min="<%= java.time.LocalDate.now() %>">
                </div>
                
                <div class="form-group">
                    <label for="hearingTime"><i class="fas fa-clock"></i> Hearing Time *</label>
                    <input type="time" id="hearingTime" name="hearingTime" required>
                </div>
                
                <div class="form-group">
                    <label for="courtroom"><i class="fas fa-door-open"></i> Courtroom *</label>
                    <select id="courtroom" name="courtroom" required>
                        <option value="">Select Courtroom</option>
                        <option value="Court-1">Court Room 1</option>
                        <option value="Court-2">Court Room 2</option>
                        <option value="Court-3">Court Room 3</option>
                        <option value="Court-4">Court Room 4</option>
                        <option value="Court-5">Court Room 5</option>
                    </select>
                </div>
                
                <div class="form-group">
                    <label for="notes"><i class="fas fa-sticky-note"></i> Notes</label>
                    <textarea id="notes" name="notes" rows="4" 
                              placeholder="Enter any additional notes or instructions..."></textarea>
                </div>
                
                <button type="submit" class="btn btn-primary">
                    <i class="fas fa-check"></i> Schedule Hearing
                </button>
                <a href="<%=request.getContextPath()%>/case/view/<%= caseObj.getCaseId() %>" class="btn btn-secondary">
                    <i class="fas fa-times"></i> Cancel
                </a>
            </form>
        </div>
    </div>
</body>
</html>
