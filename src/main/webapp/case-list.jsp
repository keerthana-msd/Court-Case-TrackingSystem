<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ page import="com.model.User" %>
<%@ page import="com.model.Case" %>
<%@ page import="java.util.List" %>
<%@ page import="com.util.LanguageUtil" %>
<%
    User user = (User) session.getAttribute("user");
    if (user == null) {
        response.sendRedirect("login.jsp");
        return;
    }
    
    List<Case> cases = (List<Case>) request.getAttribute("cases");
    
    String lang = (String) session.getAttribute("userLanguage");
    if (lang == null) lang = "en";
%>
<!DOCTYPE html>
<html>
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>My Assigned Cases - Court Case Tracking System</title>
    <link rel="stylesheet" href="<%=request.getContextPath()%>/css/style.css">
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
<body class="dashboard <%= session.getAttribute("userTheme") != null && "dark".equals(session.getAttribute("userTheme")) ? "dark-theme" : "" %>">
    <script src="<%=request.getContextPath()%>/js/theme.js"></script>
    <div class="header">
        <h1><i class="fas fa-briefcase"></i> My Assigned Cases</h1>
        <div class="user-info">
            <span><i class="fas fa-user"></i> <%= user.getFullName() %> (<%= user.getRole() %>)</span>
            <% if ("JUDGE".equals(user.getRole())) { %>
                <a href="<%=request.getContextPath()%>/judge-dashboard" class="btn btn-secondary"><i class="fas fa-home"></i> Dashboard</a>
            <% } else { %>
                <a href="<%=request.getContextPath()%>/dashboard" class="btn btn-secondary"><i class="fas fa-home"></i> Dashboard</a>
            <% } %>
            <a href="<%=request.getContextPath()%>/case/search" class="btn btn-primary"><i class="fas fa-search"></i> Search Cases</a>
            <form action="<%=request.getContextPath()%>/login" method="post" style="display: inline;">
                <input type="hidden" name="action" value="logout">
                <button type="submit" class="logout-btn"><i class="fas fa-sign-out-alt"></i> Logout</button>
            </form>
        </div>
    </div>
    
    <div class="dashboard-container">
        <div class="card">
            <div style="display: flex; justify-content: space-between; align-items: center; margin-bottom: 2rem; flex-wrap: wrap; gap: 1rem;">
                <div>
                    <h3><i class="fas fa-briefcase"></i> My Assigned Cases</h3>
                    <p style="color: var(--text-light); margin: 0;">Cases assigned to you for review and judgment</p>
                </div>
                <div style="display: flex; gap: 0.5rem; align-items: center;">
                    <% if ("CLERK".equals(user.getRole()) || "ADMIN".equals(user.getRole())) { %>
                        <a href="<%=request.getContextPath()%>/case/new" class="btn btn-success">
                            <i class="fas fa-plus"></i> New Case
                        </a>
                    <% } %>
                    <a href="<%=request.getContextPath()%>/case/search" class="btn btn-primary">
                        <i class="fas fa-search"></i> Search Cases
                    </a>
                </div>
            </div>
            
            <% if (cases != null && !cases.isEmpty()) { %>
                <div class="table-container">
                    <table class="case-table">
                        <thead>
                            <tr>
                                <th>Case Number</th>
                                <th>Title</th>
                                <th>Type</th>
                                <th>Plaintiff</th>
                                <th>Defendant</th>
                                <th>Status</th>
                                <th>Priority</th>
                                <th>Filing Date</th>
                                <th>Actions</th>
                            </tr>
                        </thead>
                        <tbody>
                            <% for (Case caseObj : cases) { %>
                                <tr style="transition: all 0.3s ease;">
                                    <td><strong style="color: var(--primary);"><%= caseObj.getCaseNumber() %></strong></td>
                                    <td style="max-width: 200px; overflow: hidden; text-overflow: ellipsis; white-space: nowrap;" title="<%= caseObj.getTitle() %>"><%= caseObj.getTitle() %></td>
                                    <td>
                                        <% if ("CIVIL".equals(caseObj.getCaseType())) { %>
                                            <span class="badge civil"><i class="fas fa-balance-scale"></i> Civil</span>
                                        <% } else if ("CRIMINAL".equals(caseObj.getCaseType())) { %>
                                            <span class="badge criminal"><i class="fas fa-gavel"></i> Criminal</span>
                                        <% } else { %>
                                            <span class="badge"><%= caseObj.getCaseType() %></span>
                                        <% } %>
                                    </td>
                                    <td><%= caseObj.getPlaintiff() %></td>
                                    <td><%= caseObj.getDefendant() %></td>
                                    <td>
                                        <% String status = caseObj.getStatus();
                                           if ("FILED".equals(status)) { %>
                                            <span class="status filed"><i class="fas fa-file-alt"></i> Filed</span>
                                        <% } else if ("HEARING".equals(status)) { %>
                                            <span class="status hearing"><i class="fas fa-calendar-alt"></i> Hearing</span>
                                        <% } else if ("EVIDENCE".equals(status)) { %>
                                            <span class="status evidence"><i class="fas fa-folder-open"></i> Evidence</span>
                                        <% } else if ("JUDGMENT".equals(status)) { %>
                                            <span class="status judgment"><i class="fas fa-gavel"></i> Judgment</span>
                                        <% } else if ("CLOSED".equals(status)) { %>
                                            <span class="status closed"><i class="fas fa-check-circle"></i> Closed</span>
                                        <% } else { %>
                                            <span class="status"><%= status %></span>
                                        <% } %>
                                    </td>
                                    <td>
                                        <% String priority = caseObj.getPriority();
                                           if ("HIGH".equals(priority)) { %>
                                            <span class="priority high"><i class="fas fa-exclamation-triangle"></i> High</span>
                                        <% } else if ("MEDIUM".equals(priority)) { %>
                                            <span class="priority medium"><i class="fas fa-circle"></i> Medium</span>
                                        <% } else if ("LOW".equals(priority)) { %>
                                            <span class="priority low"><i class="fas fa-circle"></i> Low</span>
                                        <% } else { %>
                                            <span class="priority"><%= priority %></span>
                                        <% } %>
                                    </td>
                                    <td><%= caseObj.getFilingDate() != null ? caseObj.getFilingDate() : "N/A" %></td>
                                    <td>
                                        <a href="<%=request.getContextPath()%>/case/view/<%= caseObj.getCaseId() %>" class="btn btn-sm btn-primary" style="text-decoration: none;">
                                            <i class="fas fa-eye"></i> View
                                        </a>
                                    </td>
                                </tr>
                            <% } %>
                        </tbody>
                    </table>
                </div>
            <% } else { %>
                <div style="text-align: center; padding: 3rem; background: var(--light); border-radius: 12px;">
                    <i class="fas fa-briefcase" style="font-size: 4rem; margin-bottom: 1.5rem; color: var(--text-light); opacity: 0.5;"></i>
                    <h4 style="color: var(--dark); margin-bottom: 1rem;">No Cases Assigned</h4>
                    <p style="color: var(--text-light); margin-bottom: 1.5rem;">You don't have any cases assigned to you at the moment.</p>
                    <% if ("CLERK".equals(user.getRole()) || "ADMIN".equals(user.getRole())) { %>
                        <a href="<%=request.getContextPath()%>/case/new" class="btn btn-primary">
                            <i class="fas fa-plus"></i> Register New Case
                        </a>
                    <% } %>
                </div>
            <% } %>
        </div>
    </div>

    <style>
        .table-container {
            overflow-x: auto;
            margin-top: 1rem;
            border-radius: 12px;
            box-shadow: 0 4px 20px rgba(0,0,0,0.1);
        }
        
        .case-table {
            width: 100%;
            border-collapse: collapse;
            background: var(--white);
            border-radius: 12px;
            overflow: hidden;
        }
        
        .case-table th,
        .case-table td {
            padding: 16px;
            text-align: left;
            border-bottom: 1px solid var(--border);
        }
        
        .case-table th {
            background: linear-gradient(135deg, #f8fafc 0%, #e2e8f0 100%);
            font-weight: 600;
            color: var(--dark);
            font-size: 0.9rem;
        }
        
        .case-table tr:hover {
            background: var(--light);
            transform: translateY(-1px);
            box-shadow: 0 4px 12px rgba(0,0,0,0.1);
        }
        
        .case-table tr:last-child td {
            border-bottom: none;
        }
        
        .case-table tr {
            transition: all 0.3s ease;
        }
        
        .badge {
            padding: 6px 12px;
            border-radius: 20px;
            font-size: 0.8rem;
            font-weight: 600;
            text-transform: uppercase;
            letter-spacing: 0.5px;
        }
        
        .badge.civil { 
            background: linear-gradient(135deg, #dbeafe 0%, #bfdbfe 100%); 
            color: #1d4ed8; 
        }
        .badge.criminal { 
            background: linear-gradient(135deg, #fce7f3 0%, #fbcfe8 100%); 
            color: #be185d; 
        }
        
        .status {
            padding: 6px 12px;
            border-radius: 20px;
            font-size: 0.8rem;
            font-weight: 600;
            text-transform: uppercase;
            letter-spacing: 0.5px;
        }
        
        .status.filed { 
            background: linear-gradient(135deg, #fed7aa 0%, #fdba74 100%); 
            color: #c2410c; 
        }
        .status.hearing { 
            background: linear-gradient(135deg, #dcfce7 0%, #bbf7d0 100%); 
            color: #166534; 
        }
        .status.evidence { 
            background: linear-gradient(135deg, #e0f2fe 0%, #b3e5fc 100%); 
            color: #0277bd; 
        }
        .status.judgment { 
            background: linear-gradient(135deg, #f3e8ff 0%, #e9d5ff 100%); 
            color: #7c3aed; 
        }
        .status.closed { 
            background: linear-gradient(135deg, #f1f5f9 0%, #e2e8f0 100%); 
            color: #475569; 
        }
        
        .priority {
            padding: 6px 12px;
            border-radius: 20px;
            font-size: 0.8rem;
            font-weight: 600;
            text-transform: uppercase;
            letter-spacing: 0.5px;
        }
        
        .priority.high { 
            background: linear-gradient(135deg, #fee2e2 0%, #fecaca 100%); 
            color: #dc2626; 
        }
        .priority.medium { 
            background: linear-gradient(135deg, #fef3c7 0%, #fde68a 100%); 
            color: #d97706; 
        }
        .priority.low { 
            background: linear-gradient(135deg, #dcfce7 0%, #bbf7d0 100%); 
            color: #16a34a; 
        }
        
        .btn-sm {
            padding: 8px 16px;
            font-size: 0.8rem;
            border-radius: 6px;
        }
        
        @media (max-width: 768px) {
            .case-table {
                font-size: 0.8rem;
            }
            
            .case-table th,
            .case-table td {
                padding: 8px 4px;
            }
            
            .case-table th:nth-child(3),
            .case-table td:nth-child(3),
            .case-table th:nth-child(7),
            .case-table td:nth-child(7),
            .case-table th:nth-child(8),
            .case-table td:nth-child(8) {
                display: none;
            }
            
            .badge, .status, .priority {
                font-size: 0.7rem;
                padding: 4px 8px;
            }
            
            .btn-sm {
                padding: 4px 8px;
                font-size: 0.7rem;
            }
        }
    </style>
</body>
</html>