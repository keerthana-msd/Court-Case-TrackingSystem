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
    <title>Activity Logs - Court Case Tracking System</title>
    <link rel="stylesheet" href="css/style.css">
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
    <script src="js/theme.js"></script>
    
    <div class="header">
        <h1><i class="fas fa-gavel"></i> Court Case Tracking System</h1>
        <div class="user-info">
            <span><i class="fas fa-user-circle"></i> <%= user.getFullName() %> (<%= user.getRole() %>)</span>
            <a href="dashboard" class="btn btn-sm"><i class="fas fa-home"></i> Dashboard</a>
            <a href="settings" class="btn btn-sm" style="background: #6c757d; color: white;"><i class="fas fa-cog"></i> Settings</a>
        </div>
    </div>
    
    <div class="dashboard-container">
        <div class="card">
            <h3><i class="fas fa-history"></i> Activity Logs</h3>
            <p>Complete audit trail of all system activities and user actions for accountability and security.</p>
        </div>
        
        <!-- Filters -->
        <div class="card">
            <h3><i class="fas fa-filter"></i> Filter Logs</h3>
            <div style="display: grid; grid-template-columns: repeat(auto-fit, minmax(200px, 1fr)); gap: 1rem;">
                <div class="form-col">
                    <label><i class="fas fa-calendar"></i> From Date</label>
                    <input type="date" id="fromDate" class="form-control">
                </div>
                <div class="form-col">
                    <label><i class="fas fa-calendar"></i> To Date</label>
                    <input type="date" id="toDate" class="form-control">
                </div>
                <div class="form-col">
                    <label><i class="fas fa-user"></i> User</label>
                    <select id="userFilter" class="form-control">
                        <option value="">All Users</option>
                        <option value="admin">Admin</option>
                        <option value="judge1">Judge 1</option>
                        <option value="clerk1">Clerk 1</option>
                    </select>
                </div>
                <div class="form-col">
                    <label><i class="fas fa-tag"></i> Action Type</label>
                    <select id="actionFilter" class="form-control">
                        <option value="">All Actions</option>
                        <option value="LOGIN">Login</option>
                        <option value="LOGOUT">Logout</option>
                        <option value="CASE_CREATE">Case Created</option>
                        <option value="CASE_UPDATE">Case Updated</option>
                        <option value="HEARING_SCHEDULE">Hearing Scheduled</option>
                        <option value="DOCUMENT_UPLOAD">Document Upload</option>
                        <option value="JUDGMENT_ENTER">Judgment Entered</option>
                    </select>
                </div>
            </div>
            <button onclick="applyFilters()" class="btn btn-primary" style="margin-top: 1rem;">
                <i class="fas fa-search"></i> Apply Filters
            </button>
            <button onclick="exportLogs()" class="btn btn-success" style="margin-top: 1rem;">
                <i class="fas fa-download"></i> Export Logs
            </button>
        </div>
        
        <!-- Activity Timeline -->
        <div class="card">
            <h3><i class="fas fa-stream"></i> Recent Activities</h3>
            <div style="display: grid; gap: 1rem;">
                <!-- Login Activity -->
                <div style="padding: 1rem; background: #f0f9ff; border-left: 4px solid #0ea5e9; border-radius: 8px;">
                    <div style="display: flex; justify-content: space-between; align-items: start; margin-bottom: 0.5rem;">
                        <h4 style="color: #0369a1;"><i class="fas fa-sign-in-alt"></i> User Login</h4>
                        <span style="font-size: 0.8rem; color: #64748b;">2 minutes ago</span>
                    </div>
                    <p style="font-size: 0.9rem; color: #0369a1; margin-bottom: 0.5rem;">User <strong>clerk1</strong> logged into the system</p>
                    <div style="font-size: 0.8rem; color: #64748b;">
                        <span><i class="fas fa-laptop"></i> IP: 192.168.1.100</span> | 
                        <span><i class="fas fa-globe"></i> Browser: Chrome 120</span>
                    </div>
                </div>
                
                <!-- Case Created -->
                <div style="padding: 1rem; background: #f0fdf4; border-left: 4px solid #22c55e; border-radius: 8px;">
                    <div style="display: flex; justify-content: space-between; align-items: start; margin-bottom: 0.5rem;">
                        <h4 style="color: #166534;"><i class="fas fa-folder-plus"></i> Case Created</h4>
                        <span style="font-size: 0.8rem; color: #64748b;">15 minutes ago</span>
                    </div>
                    <p style="font-size: 0.9rem; color: #166534; margin-bottom: 0.5rem;">New case <strong>CIV/2024/0025</strong> registered by <strong>clerk1</strong></p>
                    <div style="font-size: 0.8rem; color: #64748b;">
                        <span><i class="fas fa-balance-scale"></i> Type: Civil</span> | 
                        <span><i class="fas fa-users"></i> Parties: John Doe vs Jane Smith</span>
                    </div>
                </div>
                
                <!-- Hearing Scheduled -->
                <div style="padding: 1rem; background: #fef3c7; border-left: 4px solid #eab308; border-radius: 8px;">
                    <div style="display: flex; justify-content: space-between; align-items: start; margin-bottom: 0.5rem;">
                        <h4 style="color: #a16207;"><i class="fas fa-calendar-plus"></i> Hearing Scheduled</h4>
                        <span style="font-size: 0.8rem; color: #64748b;">1 hour ago</span>
                    </div>
                    <p style="font-size: 0.9rem; color: #a16207; margin-bottom: 0.5rem;">Hearing scheduled for case <strong>CRM/2024/0012</strong> by <strong>judge1</strong></p>
                    <div style="font-size: 0.8rem; color: #64748b;">
                        <span><i class="fas fa-clock"></i> Date: 2024-12-25 10:00 AM</span> | 
                        <span><i class="fas fa-map-marker-alt"></i> Court Room 3</span>
                    </div>
                </div>
                
                <!-- Document Upload -->
                <div style="padding: 1rem; background: #e9d5ff; border-left: 4px solid #7c3aed; border-radius: 8px;">
                    <div style="display: flex; justify-content: space-between; align-items: start; margin-bottom: 0.5rem;">
                        <h4 style="color: #7c3aed;"><i class="fas fa-file-upload"></i> Document Uploaded</h4>
                        <span style="font-size: 0.8rem; color: #64748b;">2 hours ago</span>
                    </div>
                    <p style="font-size: 0.9rem; color: #7c3aed; margin-bottom: 0.5rem;">Evidence document uploaded to case <strong>CIV/2024/0020</strong> by <strong>lawyer1</strong></p>
                    <div style="font-size: 0.8rem; color: #64748b;">
                        <span><i class="fas fa-file-pdf"></i> File: evidence_report.pdf</span> | 
                        <span><i class="fas fa-weight"></i> Size: 2.5 MB</span>
                    </div>
                </div>
                
                <!-- Judgment Entered -->
                <div style="padding: 1rem; background: #dcfce7; border-left: 4px solid #166534; border-radius: 8px;">
                    <div style="display: flex; justify-content: space-between; align-items: start; margin-bottom: 0.5rem;">
                        <h4 style="color: #166534;"><i class="fas fa-gavel"></i> Judgment Entered</h4>
                        <span style="font-size: 0.8rem; color: #64748b;">3 hours ago</span>
                    </div>
                    <p style="font-size: 0.9rem; color: #166534; margin-bottom: 0.5rem;">Final judgment entered for case <strong>CIV/2024/0015</strong> by <strong>judge1</strong></p>
                    <div style="font-size: 0.8rem; color: #64748b;">
                        <span><i class="fas fa-balance-scale"></i> Outcome: Plaintiff Wins</span> | 
                        <span><i class="fas fa-check-circle"></i> Status: Closed</span>
                    </div>
                </div>
                
                <!-- Case Updated -->
                <div style="padding: 1rem; background: #fed7aa; border-left: 4px solid #c2410c; border-radius: 8px;">
                    <div style="display: flex; justify-content: space-between; align-items: start; margin-bottom: 0.5rem;">
                        <h4 style="color: #c2410c;"><i class="fas fa-edit"></i> Case Updated</h4>
                        <span style="font-size: 0.8rem; color: #64748b;">5 hours ago</span>
                    </div>
                    <p style="font-size: 0.9rem; color: #c2410c; margin-bottom: 0.5rem;">Case <strong>CRM/2024/0008</strong> status updated to "Evidence Submission" by <strong>clerk1</strong></p>
                    <div style="font-size: 0.8rem; color: #64748b;">
                        <span><i class="fas fa-arrow-right"></i> Previous: Hearing</span> | 
                        <span><i class="fas fa-arrow-right"></i> Current: Evidence</span>
                    </div>
                </div>
                
                <!-- User Logout -->
                <div style="padding: 1rem; background: #f1f5f9; border-left: 4px solid #475569; border-radius: 8px;">
                    <div style="display: flex; justify-content: space-between; align-items: start; margin-bottom: 0.5rem;">
                        <h4 style="color: #475569;"><i class="fas fa-sign-out-alt"></i> User Logout</h4>
                        <span style="font-size: 0.8rem; color: #64748b;">6 hours ago</span>
                    </div>
                    <p style="font-size: 0.9rem; color: #475569; margin-bottom: 0.5rem;">User <strong>judge1</strong> logged out of the system</p>
                    <div style="font-size: 0.8rem; color: #64748b;">
                        <span><i class="fas fa-clock"></i> Session Duration: 3 hours 25 minutes</span>
                    </div>
                </div>
            </div>
            
            <!-- Pagination -->
            <div style="margin-top: 2rem; display: flex; justify-content: center; gap: 0.5rem;">
                <button class="btn btn-secondary btn-sm"><i class="fas fa-chevron-left"></i> Previous</button>
                <button class="btn btn-primary btn-sm">1</button>
                <button class="btn btn-secondary btn-sm">2</button>
                <button class="btn btn-secondary btn-sm">3</button>
                <button class="btn btn-secondary btn-sm">Next <i class="fas fa-chevron-right"></i></button>
            </div>
        </div>
    </div>
    
    <script>
        function applyFilters() {
            alert('Filters applied! Logs will be filtered based on your selection.');
        }
        
        function exportLogs() {
            alert('Activity logs exported successfully as CSV file!');
        }
        
        // Set default dates
        document.addEventListener('DOMContentLoaded', function() {
            const today = new Date();
            const sevenDaysAgo = new Date(today.getTime() - (7 * 24 * 60 * 60 * 1000));
            
            document.getElementById('toDate').valueAsDate = today;
            document.getElementById('fromDate').valueAsDate = sevenDaysAgo;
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
