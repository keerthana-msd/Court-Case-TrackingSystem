<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ page import="com.model.User" %>
<%@ page import="com.util.LanguageUtil" %>
<%
    User user = (User) session.getAttribute("user");
    if (user == null) {
        response.sendRedirect("login.jsp");
        return;
    }
    
    String lang = (String) session.getAttribute("userLanguage");
    if (lang == null) lang = "en";
%>
<!DOCTYPE html>
<html>
<head>
    <meta charset="UTF-8">
    <title>Reports - Court Case Tracking System</title>
    <link rel="stylesheet" href="<%=request.getContextPath()%>/css/style.css">
    <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.0.0/css/all.min.css">
    <script>
        (function() {
            var theme = '<%= session.getAttribute("userTheme") != null ? session.getAttribute("userTheme") : "light" %>';
            if (theme === 'dark') {
                document.documentElement.classList.add('dark-theme');
            }
        })();
    </script>
</head>
<body class="dashboard <%= session.getAttribute("userTheme") != null && "dark".equals(session.getAttribute("userTheme")) ? "dark-theme" : "" %>">
    <script src="<%=request.getContextPath()%>/js/theme.js"></script>
    
    <div class="header">
        <h1><i class="fas fa-gavel"></i> Court Case Tracking System</h1>
        <div class="user-info">
            <span><i class="fas fa-user-circle"></i> <%= user.getFullName() %> (<%= user.getRole() %>)</span>
            <% if ("JUDGE".equals(user.getRole())) { %>
                <a href="<%=request.getContextPath()%>/judge-dashboard" class="btn btn-sm"><i class="fas fa-home"></i> <%= LanguageUtil.translate("dashboard", lang) %></a>
            <% } else { %>
                <a href="<%=request.getContextPath()%>/dashboard" class="btn btn-sm"><i class="fas fa-home"></i> <%= LanguageUtil.translate("dashboard", lang) %></a>
            <% } %>
            <a href="settings" class="btn btn-sm" style="background: #6c757d; color: white;"><i class="fas fa-cog"></i> <%= LanguageUtil.translate("settings", lang) %></a>
        </div>
    </div>
    
    <div class="dashboard-container">
        <div class="card">
            <h3><i class="fas fa-chart-bar"></i> Reports & Analytics</h3>
            <p>Generate and export comprehensive reports for case management and analysis.</p>
        </div>
        
        <!-- Report Types -->
        <div class="card">
            <h3><i class="fas fa-file-alt"></i> Available Reports</h3>
            <div style="display: grid; grid-template-columns: repeat(auto-fit, minmax(300px, 1fr)); gap: 1.5rem;">
                
                <!-- Case Summary Report -->
                <div style="padding: 1.5rem; background: linear-gradient(135deg, #dbeafe 0%, #bfdbfe 100%); border-radius: 12px; border-left: 4px solid #1d4ed8;">
                    <h4 style="color: #1d4ed8; margin-bottom: 1rem;"><i class="fas fa-folder-open"></i> Case Summary Report</h4>
                    <p style="color: #1e40af; font-size: 0.9rem; margin-bottom: 1rem;">Complete overview of all cases with status, dates, and parties involved.</p>
                    <div style="display: flex; gap: 0.5rem; flex-wrap: wrap;">
                        <button onclick="exportReport('case-summary', 'pdf')" class="btn btn-primary btn-sm">
                            <i class="fas fa-file-pdf"></i> PDF
                        </button>
                        <button onclick="exportReport('case-summary', 'excel')" class="btn btn-success btn-sm">
                            <i class="fas fa-file-excel"></i> Excel
                        </button>
                        <button onclick="exportReport('case-summary', 'csv')" class="btn btn-secondary btn-sm">
                            <i class="fas fa-file-csv"></i> CSV
                        </button>
                    </div>
                </div>
                
                <!-- Hearing Schedule Report -->
                <div style="padding: 1.5rem; background: linear-gradient(135deg, #fed7aa 0%, #fdba74 100%); border-radius: 12px; border-left: 4px solid #c2410c;">
                    <h4 style="color: #c2410c; margin-bottom: 1rem;"><i class="fas fa-calendar-alt"></i> Hearing Schedule Report</h4>
                    <p style="color: #c2410c; font-size: 0.9rem; margin-bottom: 1rem;">Detailed schedule of all hearings with dates, times, and case details.</p>
                    <div style="display: flex; gap: 0.5rem; flex-wrap: wrap;">
                        <button onclick="exportReport('hearing-schedule', 'pdf')" class="btn btn-primary btn-sm">
                            <i class="fas fa-file-pdf"></i> PDF
                        </button>
                        <button onclick="exportReport('hearing-schedule', 'excel')" class="btn btn-success btn-sm">
                            <i class="fas fa-file-excel"></i> Excel
                        </button>
                    </div>
                </div>
                
                <!-- Judgment Report -->
                <div style="padding: 1.5rem; background: linear-gradient(135deg, #dcfce7 0%, #bbf7d0 100%); border-radius: 12px; border-left: 4px solid #166534;">
                    <h4 style="color: #166534; margin-bottom: 1rem;"><i class="fas fa-gavel"></i> Judgment Report</h4>
                    <p style="color: #166534; font-size: 0.9rem; margin-bottom: 1rem;">Summary of all judgments delivered with outcomes and dates.</p>
                    <div style="display: flex; gap: 0.5rem; flex-wrap: wrap;">
                        <button onclick="exportReport('judgment', 'pdf')" class="btn btn-primary btn-sm">
                            <i class="fas fa-file-pdf"></i> PDF
                        </button>
                        <button onclick="exportReport('judgment', 'excel')" class="btn btn-success btn-sm">
                            <i class="fas fa-file-excel"></i> Excel
                        </button>
                    </div>
                </div>
                
                <!-- Performance Report -->
                <div style="padding: 1.5rem; background: linear-gradient(135deg, #e9d5ff 0%, #d8b4fe 100%); border-radius: 12px; border-left: 4px solid #7c3aed;">
                    <h4 style="color: #7c3aed; margin-bottom: 1rem;"><i class="fas fa-chart-line"></i> Performance Report</h4>
                    <p style="color: #7c3aed; font-size: 0.9rem; margin-bottom: 1rem;">Statistical analysis of case processing times and outcomes.</p>
                    <div style="display: flex; gap: 0.5rem; flex-wrap: wrap;">
                        <button onclick="exportReport('performance', 'pdf')" class="btn btn-primary btn-sm">
                            <i class="fas fa-file-pdf"></i> PDF
                        </button>
                        <button onclick="exportReport('performance', 'excel')" class="btn btn-success btn-sm">
                            <i class="fas fa-file-excel"></i> Excel
                        </button>
                    </div>
                </div>
                
                <!-- Activity Log Report -->
                <div style="padding: 1.5rem; background: linear-gradient(135deg, #fef3c7 0%, #fde68a 100%); border-radius: 12px; border-left: 4px solid #d97706;">
                    <h4 style="color: #d97706; margin-bottom: 1rem;"><i class="fas fa-history"></i> Activity Log Report</h4>
                    <p style="color: #d97706; font-size: 0.9rem; margin-bottom: 1rem;">Complete audit trail of all system activities and user actions.</p>
                    <div style="display: flex; gap: 0.5rem; flex-wrap: wrap;">
                        <button onclick="exportReport('activity-log', 'pdf')" class="btn btn-primary btn-sm">
                            <i class="fas fa-file-pdf"></i> PDF
                        </button>
                        <button onclick="exportReport('activity-log', 'excel')" class="btn btn-success btn-sm">
                            <i class="fas fa-file-excel"></i> Excel
                        </button>
                    </div>
                </div>
                
                <!-- Custom Report -->
                <div style="padding: 1.5rem; background: linear-gradient(135deg, #f1f5f9 0%, #e2e8f0 100%); border-radius: 12px; border-left: 4px solid #475569;">
                    <h4 style="color: #475569; margin-bottom: 1rem;"><i class="fas fa-cog"></i> Custom Report</h4>
                    <p style="color: #475569; font-size: 0.9rem; margin-bottom: 1rem;">Create custom reports with specific filters and date ranges.</p>
                    <button onclick="showCustomReportModal()" class="btn btn-warning btn-sm">
                        <i class="fas fa-plus"></i> Create Custom
                    </button>
                </div>
            </div>
        </div>
        
        <!-- Quick Filters -->
        <div class="card">
            <h3><i class="fas fa-filter"></i> Report Filters</h3>
            <form id="reportFilters" style="display: grid; grid-template-columns: repeat(auto-fit, minmax(200px, 1fr)); gap: 1rem;">
                <div class="form-col">
                    <label><i class="fas fa-calendar"></i> From Date</label>
                    <input type="date" id="fromDate" class="form-control">
                </div>
                <div class="form-col">
                    <label><i class="fas fa-calendar"></i> To Date</label>
                    <input type="date" id="toDate" class="form-control">
                </div>
                <div class="form-col">
                    <label><i class="fas fa-tag"></i> Case Status</label>
                    <select id="caseStatus" class="form-control">
                        <option value="">All Status</option>
                        <option value="FILED">Filed</option>
                        <option value="HEARING">Hearing</option>
                        <option value="EVIDENCE">Evidence</option>
                        <option value="JUDGMENT">Judgment</option>
                        <option value="CLOSED">Closed</option>
                    </select>
                </div>
                <div class="form-col">
                    <label><i class="fas fa-gavel"></i> Case Type</label>
                    <select id="caseType" class="form-control">
                        <option value="">All Types</option>
                        <option value="CIVIL">Civil</option>
                        <option value="CRIMINAL">Criminal</option>
                    </select>
                </div>
            </form>
        </div>
    </div>
    
    <script>
        function exportReport(reportType, format) {
            const fromDate = document.getElementById('fromDate').value;
            const toDate = document.getElementById('toDate').value;
            const caseStatus = document.getElementById('caseStatus').value;
            const caseType = document.getElementById('caseType').value;
            
            const params = new URLSearchParams({
                action: 'export',
                type: reportType,
                format: format,
                fromDate: fromDate,
                toDate: toDate,
                status: caseStatus,
                caseType: caseType
            });
            
            window.open('<%=request.getContextPath()%>/reports?' + params.toString(), '_blank');
        }
        
        function showCustomReportModal() {
            alert('Custom report builder coming soon! You can select specific fields and create tailored reports.');
        }
        
        // Set default dates (last 30 days)
        document.addEventListener('DOMContentLoaded', function() {
            const today = new Date();
            const thirtyDaysAgo = new Date(today.getTime() - (30 * 24 * 60 * 60 * 1000));
            
            document.getElementById('toDate').valueAsDate = today;
            document.getElementById('fromDate').valueAsDate = thirtyDaysAgo;
        });
    </script>
    
    <style>
        .btn-sm {
            padding: 0.5rem 1rem;
            font-size: 0.875rem;
        }
        .form-control {
            width: 100%;
            padding: 0.75rem;
            border: 1px solid #ddd;
            border-radius: 5px;
        }
        body.dark-theme .form-control {
            background: #0f172a;
            border-color: #334155;
            color: #e2e8f0;
        }
    </style>
</body>
</html>
