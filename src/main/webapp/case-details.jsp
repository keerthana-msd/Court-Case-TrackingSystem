<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ page import="com.model.User" %>
<%@ page import="com.model.Case" %>
<%@ page import="com.util.LanguageUtil" %>
<%
    User user = (User) session.getAttribute("user");
    if (user == null) {
        response.sendRedirect("login.jsp");
        return;
    }
    
    Case caseObj = (Case) request.getAttribute("case");
    String role = user.getRole();
    boolean canEdit = "JUDGE".equals(role) || "CLERK".equals(role);
    
    String lang = (String) session.getAttribute("userLanguage");
    if (lang == null) lang = "en";
%>
<!DOCTYPE html>
<html>
<head>
    <meta charset="UTF-8">
    <title>Case Details - Court Case Tracking System</title>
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
        <h1><i class="fas fa-folder-open"></i> Case Details</h1>
        <div class="user-info">
            <span><i class="fas fa-user-circle"></i> <%= user.getFullName() %> (<%= user.getRole() %>)</span>
            <% if ("JUDGE".equals(user.getRole())) { %>
                <a href="judge-dashboard" class="btn btn-secondary"><i class="fas fa-home"></i> Dashboard</a>
            <% } else { %>
                <a href="dashboard" class="btn btn-secondary"><i class="fas fa-home"></i> Dashboard</a>
            <% } %>
            <a href="case/" class="btn btn-primary"><i class="fas fa-list"></i> All Cases</a>
            <form action="login" method="post" style="display: inline;">
                <input type="hidden" name="action" value="logout">
                <button type="submit" class="logout-btn"><i class="fas fa-sign-out-alt"></i> Logout</button>
            </form>
        </div>
    </div>
    
    <div class="dashboard-container">
        <div class="card">
            <% if (caseObj != null) { %>
                <div style="display: flex; justify-content: space-between; align-items: flex-start; margin-bottom: 2rem; flex-wrap: wrap; gap: 1rem;">
                    <div>
                        <h2 style="color: var(--primary); font-family: monospace; margin-bottom: 0.5rem;"><i class="fas fa-hashtag"></i> <%= caseObj.getCaseNumber() %></h2>
                        <h3 style="color: var(--dark); margin-bottom: 1rem;"><%= caseObj.getTitle() %></h3>
                    </div>
                    <div style="display: flex; gap: 0.5rem; flex-wrap: wrap;">
                        <span class="badge <%= caseObj.getCaseType().toLowerCase() %>"><%= caseObj.getCaseType() %></span>
                        <span class="status <%= caseObj.getStatus().toLowerCase() %>"><%= caseObj.getStatus() %></span>
                        <span class="priority <%= caseObj.getPriority().toLowerCase() %>"><%= caseObj.getPriority() %></span>
                    </div>
                </div>
                
                <div style="display: grid; grid-template-columns: repeat(auto-fit, minmax(300px, 1fr)); gap: 2rem; margin-bottom: 2rem;">
                    <div style="padding: 1.5rem; background: linear-gradient(135deg, #f0f9ff 0%, #e0f2fe 100%); border-radius: 12px; border-left: 4px solid #0ea5e9;">
                        <h4 style="color: #0369a1; margin-bottom: 1rem; display: flex; align-items: center; gap: 0.5rem;">
                            <i class="fas fa-user"></i> Plaintiff Details
                        </h4>
                        <p style="color: #0369a1; margin-bottom: 0.5rem;"><strong>Name:</strong> <%= caseObj.getPlaintiff() %></p>
                        <% if (caseObj.getPlaintiffLawyer() != null && !caseObj.getPlaintiffLawyer().isEmpty()) { %>
                            <p style="color: #0369a1; margin: 0;"><strong>Lawyer:</strong> <%= caseObj.getPlaintiffLawyer() %></p>
                        <% } %>
                    </div>
                    
                    <div style="padding: 1.5rem; background: linear-gradient(135deg, #fef3c7 0%, #fed7aa 100%); border-radius: 12px; border-left: 4px solid #f59e0b;">
                        <h4 style="color: #92400e; margin-bottom: 1rem; display: flex; align-items: center; gap: 0.5rem;">
                            <i class="fas fa-user-tie"></i> Defendant Details
                        </h4>
                        <p style="color: #92400e; margin-bottom: 0.5rem;"><strong>Name:</strong> <%= caseObj.getDefendant() %></p>
                        <% if (caseObj.getDefendantLawyer() != null && !caseObj.getDefendantLawyer().isEmpty()) { %>
                            <p style="color: #92400e; margin: 0;"><strong>Lawyer:</strong> <%= caseObj.getDefendantLawyer() %></p>
                        <% } %>
                    </div>
                </div>
                
                <div style="padding: 1.5rem; background: var(--light); border-radius: 12px; margin-bottom: 2rem;">
                    <h4 style="color: var(--dark); margin-bottom: 1rem; display: flex; align-items: center; gap: 0.5rem;">
                        <i class="fas fa-file-alt"></i> Case Description
                    </h4>
                    <p style="color: var(--text-light); line-height: 1.6;"><%= caseObj.getDescription() != null ? caseObj.getDescription() : "No description available." %></p>
                </div>
                
                <div style="padding: 1.5rem; background: linear-gradient(135deg, #f3e8ff 0%, #e9d5ff 100%); border-radius: 12px; border-left: 4px solid #7c3aed; margin-bottom: 2rem;">
                    <h4 style="color: #7c3aed; margin-bottom: 1rem; display: flex; align-items: center; gap: 0.5rem;">
                        <i class="fas fa-info-circle"></i> Case Information
                    </h4>
                    <div style="display: grid; grid-template-columns: repeat(auto-fit, minmax(200px, 1fr)); gap: 1rem;">
                        <p style="color: #7c3aed; margin: 0;"><strong>Filing Date:</strong> <%= caseObj.getFilingDate() != null ? caseObj.getFilingDate() : "Not specified" %></p>
                        <p style="color: #7c3aed; margin: 0;"><strong>Case Type:</strong> <%= caseObj.getCaseType() %></p>
                        <p style="color: #7c3aed; margin: 0;"><strong>Current Status:</strong> <%= caseObj.getStatus() %></p>
                        <p style="color: #7c3aed; margin: 0;"><strong>Priority Level:</strong> <%= caseObj.getPriority() %></p>
                    </div>
                </div>
                
                <% if (canEdit) { %>
                <div style="padding: 1.5rem; background: linear-gradient(135deg, #dcfce7 0%, #bbf7d0 100%); border-radius: 12px; border-left: 4px solid #16a34a; margin-bottom: 2rem;">
                    <h4 style="color: #166534; margin-bottom: 1.5rem; display: flex; align-items: center; gap: 0.5rem;">
                        <i class="fas fa-bolt"></i> Quick Actions (Judge/Clerk Only)
                    </h4>
                    <div style="display: flex; gap: 1rem; flex-wrap: wrap; align-items: center;">
                        <form action="<%=request.getContextPath()%>/case/update-status" method="post" style="display:inline;">
                            <input type="hidden" name="caseId" value="<%= caseObj.getCaseId() %>">
                            <select name="status" onchange="updateCaseStatus(this)" style="background: #f59e0b; color: white; border: none; padding: 10px 16px; border-radius: 6px; cursor: pointer;">
                                <option value="">Update Status</option>
                                <option value="FILED" <%= "FILED".equals(caseObj.getStatus()) ? "selected" : "" %>>Filed</option>
                                <option value="HEARING" <%= "HEARING".equals(caseObj.getStatus()) ? "selected" : "" %>>Hearing</option>
                                <option value="EVIDENCE" <%= "EVIDENCE".equals(caseObj.getStatus()) ? "selected" : "" %>>Evidence</option>
                                <option value="JUDGMENT" <%= "JUDGMENT".equals(caseObj.getStatus()) ? "selected" : "" %>>Judgment</option>
                                <option value="CLOSED" <%= "CLOSED".equals(caseObj.getStatus()) ? "selected" : "" %>>Closed</option>
                            </select>
                        </form>
                        
                        <% if ("JUDGE".equals(role) && !"CLOSED".equals(caseObj.getStatus())) { %>
                            <button onclick="showJudgmentModal(<%= caseObj.getCaseId() %>, '<%= caseObj.getCaseNumber() %>', '<%= caseObj.getTitle() %>')" class="btn btn-success">
                                <i class="fas fa-gavel"></i> Enter Judgment
                            </button>
                        <% } %>
                        
                        <a href="<%=request.getContextPath()%>/hearing/schedule/<%= caseObj.getCaseId() %>" class="btn btn-info">
                            <i class="fas fa-calendar-plus"></i> Schedule Hearing
                        </a>
                    </div>
                </div>
                <% } %>
                
                <div style="padding: 1.5rem; background: linear-gradient(135deg, #f0f9ff 0%, #e0f2fe 100%); border-radius: 12px; border-left: 4px solid #0ea5e9;">
                    <h4 style="color: #0369a1; margin-bottom: 1.5rem; display: flex; align-items: center; gap: 0.5rem;">
                        <i class="fas fa-eye"></i> Actions
                    </h4>
                    <div style="display: flex; gap: 1rem; flex-wrap: wrap;">
                        <% if ("JUDGE".equals(role) || "LAWYER".equals(role) || "CLERK".equals(role)) { %>
                            <a href="<%=request.getContextPath()%>/document/list/<%= caseObj.getCaseId() %>" class="btn btn-success">
                                <i class="fas fa-file-upload"></i> Manage Documents
                            </a>
                        <% } %>
                        
                        <a href="<%=request.getContextPath()%>/case/" class="btn btn-secondary">
                            <i class="fas fa-arrow-left"></i> Back to Cases
                        </a>
                    </div>
                </div>
            <% } else { %>
                <div style="text-align: center; padding: 3rem; background: var(--light); border-radius: 12px;">
                    <i class="fas fa-exclamation-triangle" style="font-size: 4rem; margin-bottom: 1.5rem; color: var(--warning); opacity: 0.7;"></i>
                    <h4 style="color: var(--dark); margin-bottom: 1rem;">Case Not Found</h4>
                    <p style="color: var(--text-light); margin-bottom: 1.5rem;">The requested case could not be found or you don't have permission to view it.</p>
                    <a href="case/" class="btn btn-primary">
                        <i class="fas fa-arrow-left"></i> Back to Cases
                    </a>
                </div>
            <% } %>
        </div>
    </div>

    <style>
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
    </style>
    
    <!-- Enter Judgment Modal -->
    <div id="judgmentModal" class="modal" style="display: none;">
        <div class="modal-content">
            <div class="modal-header">
                <h3><i class="fas fa-gavel"></i> Enter Judgment</h3>
                <span class="close" onclick="closeJudgmentModal()">&times;</span>
            </div>
            <form action="<%=request.getContextPath()%>/judgment" method="post" class="modal-body">
                <input type="hidden" id="modalCaseId" name="caseId" value="">
                
                <div class="form-group">
                    <label>Case Details</label>
                    <div id="caseInfo" style="padding: 1rem; background: var(--light); border-radius: 6px; margin-bottom: 1rem;"></div>
                </div>
                
                <div class="form-group">
                    <label for="verdict">Verdict *</label>
                    <select id="verdict" name="verdict" required>
                        <option value="">Select Verdict</option>
                        <option value="FAVOR_PLAINTIFF">In Favor of Plaintiff</option>
                        <option value="FAVOR_DEFENDANT">In Favor of Defendant</option>
                        <option value="GUILTY">Guilty</option>
                        <option value="NOT_GUILTY">Not Guilty</option>
                        <option value="DISMISSED">Case Dismissed</option>
                    </select>
                </div>
                
                <div class="form-group">
                    <label for="judgmentText">Judgment Text *</label>
                    <textarea id="judgmentText" name="judgmentText" rows="6" required
                              placeholder="Enter the complete judgment text including reasoning and findings..."></textarea>
                </div>
                
                <div class="form-group">
                    <label for="penalties">Penalties/Orders</label>
                    <textarea id="penalties" name="penalties" rows="3"
                              placeholder="Enter any penalties, fines, or orders (if applicable)..."></textarea>
                </div>
                
                <div class="modal-footer">
                    <button type="button" class="btn btn-secondary" onclick="closeJudgmentModal()">Cancel</button>
                    <button type="submit" class="btn btn-primary"><i class="fas fa-gavel"></i> Enter Judgment</button>
                </div>
            </form>
        </div>
    </div>
    
    <script>
        function updateCaseStatus(selectElement) {
            if (selectElement.value && selectElement.value !== '') {
                if (confirm('Are you sure you want to update the case status to ' + selectElement.options[selectElement.selectedIndex].text + '?')) {
                    selectElement.form.submit();
                } else {
                    selectElement.selectedIndex = 0; // Reset to default
                }
            }
        }
        
        function showJudgmentModal(caseId, caseNumber, caseTitle) {
            document.getElementById('modalCaseId').value = caseId;
            document.getElementById('caseInfo').innerHTML = 
                '<strong>Case Number:</strong> ' + caseNumber + '<br>' +
                '<strong>Title:</strong> ' + caseTitle;
            document.getElementById('judgmentModal').style.display = 'block';
        }
        
        function closeJudgmentModal() {
            document.getElementById('judgmentModal').style.display = 'none';
            document.getElementById('judgmentModal').querySelector('form').reset();
        }
        
        window.onclick = function(event) {
            const modal = document.getElementById('judgmentModal');
            if (event.target == modal) {
                closeJudgmentModal();
            }
        }
        
        // Modal Styles
        const modalStyles = `
            .modal {
                position: fixed;
                z-index: 1000;
                left: 0;
                top: 0;
                width: 100%;
                height: 100%;
                background-color: rgba(0,0,0,0.5);
            }
            
            .modal-content {
                background-color: var(--white);
                margin: 5% auto;
                border-radius: 12px;
                width: 90%;
                max-width: 600px;
                box-shadow: 0 10px 30px rgba(0,0,0,0.3);
            }
            
            .modal-header {
                padding: 1.5rem;
                border-bottom: 1px solid var(--border);
                display: flex;
                justify-content: space-between;
                align-items: center;
            }
            
            .modal-header h3 {
                margin: 0;
                color: var(--primary);
            }
            
            .close {
                font-size: 2rem;
                font-weight: bold;
                cursor: pointer;
                color: var(--text-light);
            }
            
            .close:hover {
                color: var(--danger);
            }
            
            .modal-body {
                padding: 1.5rem;
            }
            
            .form-group {
                margin-bottom: 1.5rem;
            }
            
            .form-group label {
                display: block;
                margin-bottom: 0.5rem;
                font-weight: 600;
                color: var(--dark);
            }
            
            .form-group input,
            .form-group select,
            .form-group textarea {
                width: 100%;
                padding: 0.75rem;
                border: 1px solid var(--border);
                border-radius: 6px;
                font-size: 1rem;
                box-sizing: border-box;
            }
            
            .form-group textarea {
                resize: vertical;
                font-family: inherit;
            }
            
            .modal-footer {
                padding: 1rem 1.5rem;
                border-top: 1px solid var(--border);
                display: flex;
                justify-content: flex-end;
                gap: 1rem;
            }
            
            body.dark-theme .modal-content {
                background-color: var(--dark);
                color: var(--light);
            }
            
            body.dark-theme .form-group label {
                color: var(--light);
            }
            
            body.dark-theme input, body.dark-theme select, body.dark-theme textarea {
                background: #0f172a;
                border-color: #334155;
                color: #e2e8f0;
            }
        `;
        
        // Add modal styles to head
        const styleSheet = document.createElement('style');
        styleSheet.textContent = modalStyles;
        document.head.appendChild(styleSheet);
    </script>
</body>
</html>