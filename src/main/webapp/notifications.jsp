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
    <title>Email Notifications - Court Case Tracking System</title>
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
            <h3><i class="fas fa-envelope"></i> Email Notifications</h3>
            <p>Manage email notifications and alerts for case updates, hearings, and important events.</p>
        </div>
        
        <!-- Notification Preferences -->
        <div class="card">
            <h3><i class="fas fa-bell"></i> Notification Preferences</h3>
            <form id="notificationForm">
                <div style="display: grid; gap: 1rem;">
                    <div style="padding: 1rem; background: var(--light); border-radius: 8px; display: flex; justify-content: space-between; align-items: center;">
                        <div>
                            <h4 style="margin-bottom: 0.5rem;"><i class="fas fa-calendar-check"></i> Hearing Reminders</h4>
                            <p style="font-size: 0.9rem; color: var(--text-light);">Receive email reminders 24 hours before scheduled hearings</p>
                        </div>
                        <label class="switch">
                            <input type="checkbox" id="hearingReminders" checked>
                            <span class="slider"></span>
                        </label>
                    </div>
                    
                    <div style="padding: 1rem; background: var(--light); border-radius: 8px; display: flex; justify-content: space-between; align-items: center;">
                        <div>
                            <h4 style="margin-bottom: 0.5rem;"><i class="fas fa-file-alt"></i> Case Status Updates</h4>
                            <p style="font-size: 0.9rem; color: var(--text-light);">Get notified when case status changes</p>
                        </div>
                        <label class="switch">
                            <input type="checkbox" id="statusUpdates" checked>
                            <span class="slider"></span>
                        </label>
                    </div>
                    
                    <div style="padding: 1rem; background: var(--light); border-radius: 8px; display: flex; justify-content: space-between; align-items: center;">
                        <div>
                            <h4 style="margin-bottom: 0.5rem;"><i class="fas fa-gavel"></i> Judgment Notifications</h4>
                            <p style="font-size: 0.9rem; color: var(--text-light);">Receive alerts when judgments are delivered</p>
                        </div>
                        <label class="switch">
                            <input type="checkbox" id="judgmentNotifications" checked>
                            <span class="slider"></span>
                        </label>
                    </div>
                    
                    <div style="padding: 1rem; background: var(--light); border-radius: 8px; display: flex; justify-content: space-between; align-items: center;">
                        <div>
                            <h4 style="margin-bottom: 0.5rem;"><i class="fas fa-upload"></i> Document Upload Alerts</h4>
                            <p style="font-size: 0.9rem; color: var(--text-light);">Get notified when new documents are uploaded to your cases</p>
                        </div>
                        <label class="switch">
                            <input type="checkbox" id="documentAlerts" checked>
                            <span class="slider"></span>
                        </label>
                    </div>
                    
                    <div style="padding: 1rem; background: var(--light); border-radius: 8px; display: flex; justify-content: space-between; align-items: center;">
                        <div>
                            <h4 style="margin-bottom: 0.5rem;"><i class="fas fa-clock"></i> Daily Summary</h4>
                            <p style="font-size: 0.9rem; color: var(--text-light);">Receive daily summary of all case activities</p>
                        </div>
                        <label class="switch">
                            <input type="checkbox" id="dailySummary">
                            <span class="slider"></span>
                        </label>
                    </div>
                </div>
                
                <button type="button" onclick="saveNotificationPreferences()" class="btn btn-primary" style="margin-top: 1.5rem;">
                    <i class="fas fa-save"></i> Save Preferences
                </button>
            </form>
        </div>
        
        <!-- Send Custom Email -->
        <% if ("ADMIN".equals(user.getRole()) || "CLERK".equals(user.getRole())) { %>
        <div class="card">
            <h3><i class="fas fa-paper-plane"></i> Send Email Notification</h3>
            <form id="emailForm">
                <div class="form-row">
                    <div class="form-col">
                        <label><i class="fas fa-users"></i> Recipients</label>
                        <select id="recipients" class="form-control" multiple style="height: 100px;">
                            <option value="all_judges">All Judges</option>
                            <option value="all_lawyers">All Lawyers</option>
                            <option value="all_clerks">All Clerks</option>
                            <option value="case_parties">Case Parties (Specific Case)</option>
                        </select>
                    </div>
                    <div class="form-col">
                        <label><i class="fas fa-tag"></i> Email Type</label>
                        <select id="emailType" class="form-control">
                            <option value="hearing_reminder">Hearing Reminder</option>
                            <option value="case_update">Case Update</option>
                            <option value="judgment_notice">Judgment Notice</option>
                            <option value="general">General Announcement</option>
                        </select>
                    </div>
                </div>
                
                <div class="form-group">
                    <label><i class="fas fa-heading"></i> Subject</label>
                    <input type="text" id="emailSubject" class="form-control" placeholder="Email subject">
                </div>
                
                <div class="form-group">
                    <label><i class="fas fa-align-left"></i> Message</label>
                    <textarea id="emailMessage" class="form-control" rows="6" placeholder="Email message content"></textarea>
                </div>
                
                <button type="button" onclick="sendEmail()" class="btn btn-success">
                    <i class="fas fa-paper-plane"></i> Send Email
                </button>
            </form>
        </div>
        <% } %>
        
        <!-- Recent Notifications -->
        <div class="card">
            <h3><i class="fas fa-history"></i> Recent Notifications</h3>
            <div style="display: grid; gap: 1rem;">
                <div style="padding: 1rem; background: #f0f9ff; border-left: 4px solid #0ea5e9; border-radius: 8px;">
                    <div style="display: flex; justify-content: space-between; align-items: start;">
                        <div>
                            <h4 style="color: #0369a1; margin-bottom: 0.5rem;">Hearing Reminder</h4>
                            <p style="font-size: 0.9rem; color: #0369a1;">Case CIV/2024/0001 hearing scheduled for tomorrow at 10:00 AM</p>
                        </div>
                        <span style="font-size: 0.8rem; color: #64748b;">2 hours ago</span>
                    </div>
                </div>
                
                <div style="padding: 1rem; background: #f0fdf4; border-left: 4px solid #22c55e; border-radius: 8px;">
                    <div style="display: flex; justify-content: space-between; align-items: start;">
                        <div>
                            <h4 style="color: #166534; margin-bottom: 0.5rem;">Case Status Updated</h4>
                            <p style="font-size: 0.9rem; color: #166534;">Case CRM/2024/0005 status changed to "Evidence Submission"</p>
                        </div>
                        <span style="font-size: 0.8rem; color: #64748b;">5 hours ago</span>
                    </div>
                </div>
                
                <div style="padding: 1rem; background: #fef3c7; border-left: 4px solid #eab308; border-radius: 8px;">
                    <div style="display: flex; justify-content: space-between; align-items: start;">
                        <div>
                            <h4 style="color: #a16207; margin-bottom: 0.5rem;">Document Uploaded</h4>
                            <p style="font-size: 0.9rem; color: #a16207;">New evidence document uploaded to Case CIV/2024/0003</p>
                        </div>
                        <span style="font-size: 0.8rem; color: #64748b;">1 day ago</span>
                    </div>
                </div>
            </div>
        </div>
    </div>
    
    <script>
        function saveNotificationPreferences() {
            const preferences = {
                hearingReminders: document.getElementById('hearingReminders').checked,
                statusUpdates: document.getElementById('statusUpdates').checked,
                judgmentNotifications: document.getElementById('judgmentNotifications').checked,
                documentAlerts: document.getElementById('documentAlerts').checked,
                dailySummary: document.getElementById('dailySummary').checked
            };
            
            // Create form data
            const formData = new FormData();
            formData.append('action', 'savePreferences');
            formData.append('hearingReminders', preferences.hearingReminders);
            formData.append('statusUpdates', preferences.statusUpdates);
            formData.append('judgmentNotifications', preferences.judgmentNotifications);
            formData.append('documentAlerts', preferences.documentAlerts);
            formData.append('dailySummary', preferences.dailySummary);
            
            fetch('notifications', {
                method: 'POST',
                body: formData
            })
            .then(response => {
                if (response.ok) {
                    alert('Notification preferences saved successfully!');
                } else {
                    alert('Error saving preferences. Please try again.');
                }
            })
            .catch(error => {
                alert('Error saving preferences. Please try again.');
            });
        }
        
        function sendEmail() {
            const recipients = Array.from(document.getElementById('recipients').selectedOptions).map(opt => opt.value);
            const emailType = document.getElementById('emailType').value;
            const subject = document.getElementById('emailSubject').value;
            const message = document.getElementById('emailMessage').value;
            
            if (!subject || !message) {
                alert('Please fill in subject and message');
                return;
            }
            
            if (recipients.length === 0) {
                alert('Please select at least one recipient group');
                return;
            }
            
            // Create form data
            const formData = new FormData();
            formData.append('action', 'sendEmail');
            formData.append('recipients', recipients.join(','));
            formData.append('emailType', emailType);
            formData.append('subject', subject);
            formData.append('message', message);
            
            fetch('notifications', {
                method: 'POST',
                body: formData
            })
            .then(response => {
                if (response.ok) {
                    alert('Email sent successfully to ' + recipients.length + ' recipient group(s)!');
                    document.getElementById('emailForm').reset();
                } else {
                    alert('Error sending email. Please try again.');
                }
            })
            .catch(error => {
                alert('Error sending email. Please try again.');
            });
        }
    </script>
    
    <style>
        .switch {
            position: relative;
            display: inline-block;
            width: 60px;
            height: 34px;
        }
        
        .switch input {
            opacity: 0;
            width: 0;
            height: 0;
        }
        
        .slider {
            position: absolute;
            cursor: pointer;
            top: 0;
            left: 0;
            right: 0;
            bottom: 0;
            background-color: #ccc;
            transition: .4s;
            border-radius: 34px;
        }
        
        .slider:before {
            position: absolute;
            content: "";
            height: 26px;
            width: 26px;
            left: 4px;
            bottom: 4px;
            background-color: white;
            transition: .4s;
            border-radius: 50%;
        }
        
        input:checked + .slider {
            background-color: #10b981;
        }
        
        input:checked + .slider:before {
            transform: translateX(26px);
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
        
        body.dark-theme .slider {
            background-color: #475569;
        }
    </style>
</body>
</html>
