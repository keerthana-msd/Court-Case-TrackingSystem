<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ page import="com.model.User" %>
<%@ page import="com.model.Case" %>
<%@ page import="com.model.Hearing" %>
<%@ page import="java.util.List" %>
<%@ page import="com.util.LanguageUtil" %>
<%
    User user = (User) session.getAttribute("user");
    if (user == null || !"JUDGE".equals(user.getRole())) {
        response.sendRedirect("login.jsp");
        return;
    }
    
    List<Case> cases = (List<Case>) request.getAttribute("cases");
    List<Hearing> todaysHearings = (List<Hearing>) request.getAttribute("todaysHearings");
    Integer totalCases = (Integer) request.getAttribute("totalCases");
    
    String lang = (String) session.getAttribute("userLanguage");
    if (lang == null) lang = "en";
%>
<!DOCTYPE html>
<html>
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Judge Dashboard - Court Case Tracking System</title>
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
<body class="dashboard <%= session.getAttribute("userTheme") != null && "dark".equals(session.getAttribute("userTheme")) ? "dark-theme" : "" %>" data-theme="<%= session.getAttribute("userTheme") != null ? session.getAttribute("userTheme") : "light" %>">
    <script src="<%=request.getContextPath()%>/js/theme.js"></script>
    <div class="header">
        <h1><i class="fas fa-gavel"></i> Court Case Tracking System</h1>
        <div class="user-info">
            <span><i class="fas fa-user-tie"></i> <%= LanguageUtil.translate("welcome", lang) %>, <%= user.getFullName() %> (Judge)</span>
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
                <% if ("judgment_entered".equals(success)) { %>
                    Judgment entered successfully! Case has been closed.
                <% } else { %>
                    Operation completed successfully!
                <% } %>
            </div>
        <% } %>
        
        <% if (error != null) { %>
            <div class="alert alert-error">
                <i class="fas fa-exclamation-triangle"></i> 
                <% if ("entry_failed".equals(error)) { %>
                    Failed to enter judgment. Please try again.
                <% } else { %>
                    An error occurred. Please try again.
                <% } %>
            </div>
        <% } %>
        <div class="card">
            <h3><i class="fas fa-tachometer-alt"></i> <%= LanguageUtil.translate("dashboard", lang) %></h3>
            <p><%= LanguageUtil.translate("judge_dashboard_desc", lang) %></p>
        </div>
        
        <div class="card">
            <h3><i class="fas fa-bolt"></i> <%= LanguageUtil.translate("quick_actions", lang) %></h3>
            <div class="quick-actions">
                <a href="case/" class="btn btn-primary">
                    <i class="fas fa-briefcase"></i> <%= LanguageUtil.translate("my_assigned_cases", lang) %>
                </a>
                <button onclick="showJudgmentModal()" class="btn btn-success">
                    <i class="fas fa-gavel"></i> Enter Judgment
                </button>
                <a href="upcoming-hearings" class="btn btn-warning">
                    <i class="fas fa-calendar-alt"></i> <%= LanguageUtil.translate("todays_hearings", lang) %>
                </a>
                <a href="case/search" class="btn btn-info">
                    <i class="fas fa-search"></i> <%= LanguageUtil.translate("search_cases", lang) %>
                </a>
                <a href="reports" class="btn btn-secondary">
                    <i class="fas fa-chart-bar"></i> Reports
                </a>
            </div>
        </div>
        
        <div class="card">
            <h3><i class="fas fa-calendar-check"></i> Today's Hearings</h3>
            <% if (todaysHearings != null && !todaysHearings.isEmpty()) { %>
                <div class="table-container">
                    <table class="case-table">
                        <thead>
                            <tr>
                                <th>Case ID</th>
                                <th>Time</th>
                                <th>Courtroom</th>
                                <th>Status</th>
                                <th>Actions</th>
                            </tr>
                        </thead>
                        <tbody>
                            <% for (Hearing hearing : todaysHearings) { %>
                                <tr>
                                    <td><strong style="color: var(--primary);">Case #<%= hearing.getCaseId() %></strong></td>
                                    <td><i class="fas fa-clock"></i> <%= hearing.getHearingTime() %></td>
                                    <td><i class="fas fa-door-open"></i> <%= hearing.getCourtroom() %></td>
                                    <td>
                                        <span class="status <%= hearing.getStatus().toLowerCase() %>">
                                            <i class="fas fa-calendar-alt"></i> <%= hearing.getStatus() %>
                                        </span>
                                    </td>
                                    <td>
                                        <a href="case/view/<%= hearing.getCaseId() %>" class="btn btn-sm btn-primary">
                                            <i class="fas fa-eye"></i> View Case
                                        </a>
                                    </td>
                                </tr>
                            <% } %>
                        </tbody>
                    </table>
                </div>
            <% } else { %>
                <div style="padding: 1rem; background: var(--light); border-radius: 12px; border-left: 4px solid var(--primary);">
                    <p><i class="fas fa-info-circle"></i> No hearings scheduled for today.</p>
                </div>
            <% } %>
        </div>
        
        <div class="card">
            <h3><i class="fas fa-chart-bar"></i> Case Load Summary</h3>
            <div class="stats-grid">
                <div class="stat-card blue">
                    <h4><i class="fas fa-folder"></i> <%= LanguageUtil.translate("assigned_cases", lang) %></h4>
                    <div class="number"><%= totalCases != null ? totalCases : 0 %></div>
                    <p><%= LanguageUtil.translate("total_cases", lang) %></p>
                </div>
                <div class="stat-card orange">
                    <h4><i class="fas fa-hourglass-half"></i> <%= LanguageUtil.translate("pending_hearings", lang) %></h4>
                    <div class="number"><%= cases != null ? cases.stream().mapToInt(c -> "FILED".equals(c.getStatus()) || "HEARING".equals(c.getStatus()) ? 1 : 0).sum() : 0 %></div>
                    <p><%= LanguageUtil.translate("awaiting_action", lang) %></p>
                </div>
                <div class="stat-card green">
                    <h4><i class="fas fa-check-circle"></i> <%= LanguageUtil.translate("completed_cases", lang) %></h4>
                    <div class="number"><%= cases != null ? cases.stream().mapToInt(c -> "CLOSED".equals(c.getStatus()) ? 1 : 0).sum() : 0 %></div>
                    <p><%= LanguageUtil.translate("successfully_completed", lang) %></p>
                </div>
            </div>
        </div>
        
        <div class="card">
            <h3><i class="fas fa-briefcase"></i> Recent Cases</h3>
            <% if (cases != null && !cases.isEmpty()) { %>
                <div class="table-container">
                    <table class="case-table">
                        <thead>
                            <tr>
                                <th>Case Number</th>
                                <th>Title</th>
                                <th>Type</th>
                                <th>Status</th>
                                <th>Priority</th>
                                <th>Actions</th>
                            </tr>
                        </thead>
                        <tbody>
                            <% 
                            int displayCount = 0;
                            for (Case caseObj : cases) { 
                                if (displayCount >= 5) break; // Show only first 5 cases
                                displayCount++;
                            %>
                                <tr>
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
                                    <td>
                                        <a href="case/view/<%= caseObj.getCaseId() %>" class="btn btn-sm btn-primary">
                                            <i class="fas fa-eye"></i> View
                                        </a>
                                    </td>
                                </tr>
                            <% } %>
                        </tbody>
                    </table>
                </div>
                <div style="text-align: center; margin-top: 1rem;">
                    <a href="case/" class="btn btn-primary">
                        <i class="fas fa-list"></i> View All Cases
                    </a>
                </div>
            <% } else { %>
                <div style="text-align: center; padding: 3rem; background: var(--light); border-radius: 12px;">
                    <i class="fas fa-briefcase" style="font-size: 4rem; margin-bottom: 1.5rem; color: var(--text-light); opacity: 0.5;"></i>
                    <h4 style="color: var(--dark); margin-bottom: 1rem;">No Cases Assigned</h4>
                    <p style="color: var(--text-light); margin-bottom: 1.5rem;">You don't have any cases assigned to you at the moment.</p>
                </div>
            <% } %>
        </div>
        
        <div class="card">
            <h3><i class="fas fa-lightbulb"></i> <%= LanguageUtil.translate("judicial_guidelines", lang) %></h3>
            <div style="display: grid; grid-template-columns: repeat(auto-fit, minmax(300px, 1fr)); gap: 1rem;">
                <div style="padding: 1rem; background: #f0f9ff; border-radius: 8px; border-left: 3px solid #0ea5e9;">
                    <h4 style="color: #0369a1; margin-bottom: 0.5rem;"><i class="fas fa-balance-scale"></i> <%= LanguageUtil.translate("fair_judgment", lang) %></h4>
                    <p style="font-size: 0.9rem; color: #0369a1;"><%= LanguageUtil.translate("fair_judgment_desc", lang) %></p>
                </div>
                <div style="padding: 1rem; background: #f0fdf4; border-radius: 8px; border-left: 3px solid #22c55e;">
                    <h4 style="color: #166534; margin-bottom: 0.5rem;"><i class="fas fa-clock"></i> <%= LanguageUtil.translate("timely_hearings", lang) %></h4>
                    <p style="font-size: 0.9rem; color: #166534;"><%= LanguageUtil.translate("timely_hearings_desc", lang) %></p>
                </div>
            </div>
        </div>
    </div>
    
    <!-- Enter Judgment Modal -->
    <div id="judgmentModal" class="modal" style="display: none;">
        <div class="modal-content">
            <div class="modal-header">
                <h3><i class="fas fa-gavel"></i> Enter Judgment</h3>
                <span class="close" onclick="closeJudgmentModal()">&times;</span>
            </div>
            <form action="judgment" method="post" class="modal-body">
                <div class="form-group">
                    <label for="caseSelect">Select Case *</label>
                    <select id="caseSelect" name="caseId" required>
                        <option value="">Choose a case...</option>
                        <% if (cases != null) { %>
                            <% for (Case c : cases) { %>
                                <% if (!"CLOSED".equals(c.getStatus())) { %>
                                    <option value="<%= c.getCaseId() %>"><%= c.getCaseNumber() %> - <%= c.getTitle() %></option>
                                <% } %>
                            <% } %>
                        <% } %>
                    </select>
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
        function showJudgmentModal() {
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
    </script>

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
        .status.scheduled { 
            background: linear-gradient(135deg, #dbeafe 0%, #bfdbfe 100%); 
            color: #1d4ed8; 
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
            
            .badge, .status, .priority {
                font-size: 0.7rem;
                padding: 4px 8px;
            }
            
            .btn-sm {
                padding: 4px 8px;
                font-size: 0.7rem;
            }
        }
        
        /* Modal Styles */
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
        
        /* Alert Styles */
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