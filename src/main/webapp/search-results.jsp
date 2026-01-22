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
    String searchTerm = (String) request.getAttribute("searchTerm");
    String caseNumber = (String) request.getAttribute("caseNumber");
    
    String lang = (String) session.getAttribute("userLanguage");
    if (lang == null) lang = "en";
%>
<!DOCTYPE html>
<html>
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Search Results - Court Case Tracking System</title>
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
        <h1><i class="fas fa-search"></i> Case Search Results</h1>
        <div class="user-info">
            <span><i class="fas fa-user"></i> <%= user.getFullName() %> (<%= user.getRole() %>)</span>
            <% if ("JUDGE".equals(user.getRole())) { %>
                <a href="<%=request.getContextPath()%>/judge-dashboard" class="btn btn-secondary"><i class="fas fa-home"></i> Dashboard</a>
            <% } else if ("CITIZEN".equals(user.getRole())) { %>
                <a href="<%=request.getContextPath()%>/citizen-dashboard" class="btn btn-secondary"><i class="fas fa-home"></i> Dashboard</a>
            <% } else { %>
                <a href="<%=request.getContextPath()%>/dashboard" class="btn btn-secondary"><i class="fas fa-home"></i> Dashboard</a>
            <% } %>
            <a href="<%=request.getContextPath()%>/case/" class="btn btn-primary"><i class="fas fa-list"></i> All Cases</a>
            <form action="<%=request.getContextPath()%>/login" method="post" style="display: inline;">
                <input type="hidden" name="action" value="logout">
                <button type="submit" class="logout-btn"><i class="fas fa-sign-out-alt"></i> Logout</button>
            </form>
        </div>
    </div>
    
    <div class="dashboard-container">
        <div class="card">
            <h3><i class="fas fa-search"></i> Search Cases</h3>
            <p style="margin-bottom: 2rem; color: var(--text-light);">Enter a case number or search term to find specific cases in the system.</p>
            
            <form action="case/search" method="get" style="display: flex; gap: 1rem; align-items: end; flex-wrap: wrap; margin-bottom: 2rem;">
                <div class="form-col" style="flex: 1; min-width: 250px;">
                    <label for="caseNumber"><i class="fas fa-hashtag"></i> Case Number</label>
                    <input type="text" id="caseNumber" name="caseNumber" 
                           placeholder="e.g., CIV/2024/0001" 
                           value="<%= caseNumber != null ? caseNumber : "" %>"
                           style="font-family: monospace;">
                </div>
                <div class="form-col" style="flex: 1; min-width: 250px;">
                    <label for="q"><i class="fas fa-search"></i> Search Term</label>
                    <input type="text" id="q" name="q" 
                           placeholder="Search by title, plaintiff, defendant..." 
                           value="<%= searchTerm != null ? searchTerm : "" %>">
                </div>
                <button type="submit" class="btn btn-primary" style="height: fit-content;">
                    <i class="fas fa-search"></i> Search
                </button>
            </form>
            
            <% if (caseNumber != null || searchTerm != null) { %>
                <div style="padding: 1.5rem; background: linear-gradient(135deg, #dbeafe 0%, #bfdbfe 100%); border-radius: 12px; border-left: 4px solid #1d4ed8; margin-bottom: 2rem;">
                    <h4 style="color: #1d4ed8; margin-bottom: 0.5rem; display: flex; align-items: center; gap: 0.5rem;">
                        <i class="fas fa-info-circle"></i> Search Results
                    </h4>
                    <p style="color: #1e40af; margin: 0;">
                        <% if (caseNumber != null && !caseNumber.trim().isEmpty()) { %>
                            Showing results for Case Number: "<strong><%= caseNumber %></strong>"
                        <% } else if (searchTerm != null && !searchTerm.trim().isEmpty()) { %>
                            Showing results for: "<strong><%= searchTerm %></strong>"
                        <% } %>
                    </p>
                </div>
                
                <% if (cases != null && !cases.isEmpty()) { %>
                    <div class="table-container">
                        <table class="case-table">
                            <thead>
                                <tr>
                                    <th><i class="fas fa-hashtag"></i> Case Number</th>
                                    <th><i class="fas fa-file-alt"></i> Title</th>
                                    <th><i class="fas fa-tag"></i> Type</th>
                                    <th><i class="fas fa-user"></i> Plaintiff</th>
                                    <th><i class="fas fa-user-tie"></i> Defendant</th>
                                    <th><i class="fas fa-info-circle"></i> Status</th>
                                    <th><i class="fas fa-exclamation-triangle"></i> Priority</th>
                                    <th><i class="fas fa-calendar"></i> Filing Date</th>
                                    <th><i class="fas fa-cog"></i> Actions</th>
                                </tr>
                            </thead>
                            <tbody>
                                <% for (Case caseObj : cases) { %>
                                    <tr>
                                        <td><strong style="font-family: monospace; color: var(--primary);"><%= caseObj.getCaseNumber() %></strong></td>
                                        <td><%= caseObj.getTitle() %></td>
                                        <td><span class="badge <%= caseObj.getCaseType().toLowerCase() %>"><%= caseObj.getCaseType() %></span></td>
                                        <td><%= caseObj.getPlaintiff() %></td>
                                        <td><%= caseObj.getDefendant() %></td>
                                        <td><span class="status <%= caseObj.getStatus().toLowerCase() %>"><%= caseObj.getStatus() %></span></td>
                                        <td><span class="priority <%= caseObj.getPriority().toLowerCase() %>"><%= caseObj.getPriority() %></span></td>
                                        <td><%= caseObj.getFilingDate() %></td>
                                        <td>
                                            <a href="case/view/<%= caseObj.getCaseId() %>" class="btn btn-sm btn-primary" style="text-decoration: none;">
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
                        <i class="fas fa-search" style="font-size: 4rem; margin-bottom: 1.5rem; color: var(--text-light); opacity: 0.5;"></i>
                        <h4 style="color: var(--dark); margin-bottom: 1rem;">No Cases Found</h4>
                        <p style="color: var(--text-light); margin-bottom: 1.5rem;">No cases found matching your search criteria.</p>
                        <div style="background: #fef3c7; padding: 1rem; border-radius: 8px; border-left: 4px solid #f59e0b;">
                            <p style="color: #92400e; font-size: 0.9rem; margin: 0;">
                                <i class="fas fa-lightbulb"></i> <strong>Tips:</strong> Try searching with different keywords or check the case number format (e.g., CIV/2024/0001).
                            </p>
                        </div>
                    </div>
                <% } %>
            <% } else { %>
                <div style="text-align: center; padding: 3rem; background: var(--light); border-radius: 12px;">
                    <i class="fas fa-search" style="font-size: 4rem; margin-bottom: 1.5rem; color: var(--primary); opacity: 0.7;"></i>
                    <h4 style="color: var(--dark); margin-bottom: 1rem;">Ready to Search</h4>
                    <p style="color: var(--text-light);">Enter a case number or search term above to find cases in the system.</p>
                </div>
            <% } %>
        </div>
    </div>

    <script>
        document.addEventListener('DOMContentLoaded', function() {
            const caseNumberInput = document.getElementById('caseNumber');
            const searchInput = document.getElementById('q');
            
            // Format case number input
            caseNumberInput.addEventListener('input', function() {
                let value = this.value.toUpperCase();
                value = value.replace(/[^A-Z0-9\/]/g, '');
                this.value = value;
            });
            
            // Add focus effects
            [caseNumberInput, searchInput].forEach(input => {
                input.addEventListener('focus', function() {
                    this.style.transform = 'scale(1.02)';
                    this.style.boxShadow = '0 4px 12px rgba(0,0,0,0.1)';
                });
                
                input.addEventListener('blur', function() {
                    this.style.transform = 'scale(1)';
                    this.style.boxShadow = 'none';
                });
            });
        });
    </script>

    <style>
        .form-col {
            display: flex;
            flex-direction: column;
        }
        
        .form-col label {
            margin-bottom: 0.5rem;
            font-weight: 600;
            color: var(--dark);
            display: flex;
            align-items: center;
            gap: 0.5rem;
        }
        
        .form-col input {
            padding: 12px 16px;
            border: 2px solid var(--border);
            border-radius: 8px;
            font-size: 1rem;
            transition: all 0.3s ease;
            background: var(--white);
            color: var(--dark);
        }
        
        .form-col input:focus {
            outline: none;
            border-color: var(--primary);
        }
        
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
        }
        
        .case-table tr:last-child td {
            border-bottom: none;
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
            .form-col {
                min-width: 100% !important;
            }
            
            .case-table {
                font-size: 0.8rem;
            }
            
            .case-table th,
            .case-table td {
                padding: 8px;
            }
        }
    </style>
</body>
</html>