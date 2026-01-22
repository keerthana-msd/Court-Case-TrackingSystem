<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ page import="com.model.User" %>
<%@ page import="com.model.Case" %>
<%@ page import="java.util.List" %>
<%@ page import="com.util.LanguageUtil" %>
<%
    User user = (User) session.getAttribute("user");
    if (user == null || !"LAWYER".equals(user.getRole())) {
        response.sendRedirect("login.jsp");
        return;
    }
    
    List<Case> cases = (List<Case>) request.getAttribute("cases");
    Integer totalCases = (Integer) request.getAttribute("totalCases");
    
    String lang = (String) session.getAttribute("userLanguage");
    if (lang == null) lang = "en";
%>
<!DOCTYPE html>
<html>
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Lawyer Dashboard - Court Case Tracking System</title>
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
            <span><i class="fas fa-briefcase"></i> <%= user.getFullName() %> (Lawyer)</span>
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
                <% if ("document_uploaded".equals(success)) { %>
                    Document uploaded successfully!
                <% } else { %>
                    Operation completed successfully!
                <% } %>
            </div>
        <% } %>
        
        <% if (error != null) { %>
            <div class="alert alert-error">
                <i class="fas fa-exclamation-triangle"></i> 
                <% if ("upload_failed".equals(error)) { %>
                    Failed to upload document. Please try again.
                <% } else if ("upload_exception".equals(error)) { %>
                    An error occurred during upload. Please check file size and format.
                <% } else { %>
                    An error occurred. Please try again.
                <% } %>
            </div>
        <% } %>
        <div class="card">
            <h3><i class="fas fa-tachometer-alt"></i> <%= LanguageUtil.translate("dashboard", lang) %></h3>
            <p><%= LanguageUtil.translate("lawyer_dashboard_desc", lang) %></p>
        </div>
        
        <div class="card">
            <h3><i class="fas fa-bolt"></i> <%= LanguageUtil.translate("quick_actions", lang) %></h3>
            <div class="quick-actions">
                <a href="case/" class="btn btn-primary"><i class="fas fa-briefcase"></i> <%= LanguageUtil.translate("my_cases", lang) %></a>
                <a href="case/search" class="btn btn-success"><i class="fas fa-search"></i> <%= LanguageUtil.translate("search_cases", lang) %></a>
                <button onclick="showUploadModal()" class="btn btn-warning"><i class="fas fa-upload"></i> <%= LanguageUtil.translate("upload_document", lang) %></button>
                <a href="case/" class="btn btn-info"><i class="fas fa-calendar"></i> <%= LanguageUtil.translate("hearings", lang) %></a>
            </div>
        </div>
        
        <div class="card">
            <h3><i class="fas fa-chart-bar"></i> <%= LanguageUtil.translate("case_summary", lang) %></h3>
            <div class="stats-grid">
                <div class="stat-card blue">
                    <h4><i class="fas fa-folder"></i> <%= LanguageUtil.translate("active_cases", lang) %></h4>
                    <div class="number"><%= request.getAttribute("activeCases") != null ? request.getAttribute("activeCases") : 0 %></div>
                </div>
                <div class="stat-card orange">
                    <h4><i class="fas fa-calendar"></i> <%= LanguageUtil.translate("upcoming_hearings", lang) %></h4>
                    <div class="number"><%= request.getAttribute("upcomingHearings") != null ? request.getAttribute("upcomingHearings") : 0 %></div>
                </div>
                <div class="stat-card green">
                    <h4><i class="fas fa-check"></i> <%= LanguageUtil.translate("won_cases", lang) %></h4>
                    <div class="number"><%= request.getAttribute("wonCases") != null ? request.getAttribute("wonCases") : 0 %></div>
                </div>
            </div>
        </div>
    </div>
    
    <!-- Upload Document Modal -->
    <div id="uploadModal" class="modal" style="display: none;">
        <div class="modal-content">
            <div class="modal-header">
                <h3><i class="fas fa-upload"></i> Upload Document</h3>
                <span class="close" onclick="closeUploadModal()">&times;</span>
            </div>
            <form action="upload" method="post" enctype="multipart/form-data" class="modal-body">
                <div class="form-group">
                    <label for="caseSelect">Select Case *</label>
                    <select id="caseSelect" name="caseId" required>
                        <option value="">Choose a case...</option>
                        <% if (cases != null) { %>
                            <% for (Case c : cases) { %>
                                <option value="<%= c.getCaseId() %>"><%= c.getCaseNumber() %> - <%= c.getTitle() %></option>
                            <% } %>
                        <% } %>
                    </select>
                </div>
                
                <div class="form-group">
                    <label for="documentType">Document Type *</label>
                    <select id="documentType" name="documentType" required>
                        <option value="">Select Type</option>
                        <option value="EVIDENCE">Evidence</option>
                        <option value="PETITION">Petition</option>
                        <option value="AFFIDAVIT">Affidavit</option>
                        <option value="BRIEF">Legal Brief</option>
                        <option value="CONTRACT">Contract</option>
                        <option value="OTHER">Other</option>
                    </select>
                </div>
                
                <div class="form-group">
                    <label for="file">Select File (Max 10MB) *</label>
                    <input type="file" id="file" name="file" required accept=".pdf,.doc,.docx,.jpg,.jpeg,.png">
                    <small>Supported formats: PDF, DOC, DOCX, JPG, PNG</small>
                </div>
                
                <div class="modal-footer">
                    <button type="button" class="btn btn-secondary" onclick="closeUploadModal()">Cancel</button>
                    <button type="submit" class="btn btn-primary"><i class="fas fa-upload"></i> Upload</button>
                </div>
            </form>
        </div>
    </div>
    
    <script>
        function showUploadModal() {
            document.getElementById('uploadModal').style.display = 'block';
        }
        
        function closeUploadModal() {
            document.getElementById('uploadModal').style.display = 'none';
            document.getElementById('uploadModal').querySelector('form').reset();
        }
        
        window.onclick = function(event) {
            const modal = document.getElementById('uploadModal');
            if (event.target == modal) {
                closeUploadModal();
            }
        }
    </script>
    
    <style>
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
            max-width: 500px;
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
        .form-group select {
            width: 100%;
            padding: 0.75rem;
            border: 1px solid var(--border);
            border-radius: 6px;
            font-size: 1rem;
            box-sizing: border-box;
        }
        
        .form-group small {
            color: var(--text-light);
            font-size: 0.875rem;
            margin-top: 0.25rem;
            display: block;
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
        
        body.dark-theme input, body.dark-theme select {
            background: #0f172a;
            border-color: #334155;
            color: #e2e8f0;
        }
        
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
</body>
</html>