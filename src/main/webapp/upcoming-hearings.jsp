<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ page import="com.model.User" %>
<%@ page import="com.model.Hearing" %>
<%@ page import="java.util.List" %>
<%
    User user = (User) session.getAttribute("user");
    if (user == null) {
        response.sendRedirect("login.jsp");
        return;
    }
    
    List<Hearing> hearings = (List<Hearing>) request.getAttribute("hearings");
%>
<!DOCTYPE html>
<html>
<head>
    <meta charset="UTF-8">
    <title>Upcoming Hearings - Court Case Tracking System</title>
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
        <h1><i class="fas fa-calendar-alt"></i> Today's Hearings</h1>
        <div class="user-info">
            <span><i class="fas fa-user-circle"></i> <%= user.getFullName() %> (<%= user.getRole() %>)</span>
            <% if ("JUDGE".equals(user.getRole())) { %>
                <a href="<%=request.getContextPath()%>/judge-dashboard" class="btn btn-secondary"><i class="fas fa-home"></i> Dashboard</a>
            <% } else { %>
                <a href="<%=request.getContextPath()%>/dashboard" class="btn btn-secondary"><i class="fas fa-home"></i> Dashboard</a>
            <% } %>
            <a href="<%=request.getContextPath()%>/case/" class="btn btn-primary"><i class="fas fa-briefcase"></i> Cases</a>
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
                    <h3><i class="fas fa-calendar-alt"></i> Today's Hearings Schedule</h3>
                    <p style="color: var(--text-light); margin: 0;">All hearings scheduled for today</p>
                </div>
                <div style="display: flex; gap: 0.5rem;">
                    <a href="<%=request.getContextPath()%>/case/search" class="btn btn-warning">
                        <i class="fas fa-search"></i> Search Cases
                    </a>
                </div>
            </div>
            
            <% if (hearings != null && !hearings.isEmpty()) { %>
                <div class="table-container">
                    <table class="case-table">
                        <thead>
                            <tr>
                                <th><i class="fas fa-hashtag"></i> Case ID</th>
                                <th><i class="fas fa-calendar"></i> Date</th>
                                <th><i class="fas fa-clock"></i> Time</th>
                                <th><i class="fas fa-door-open"></i> Courtroom</th>
                                <th><i class="fas fa-info-circle"></i> Status</th>
                                <th><i class="fas fa-sticky-note"></i> Notes</th>
                                <th><i class="fas fa-cog"></i> Actions</th>
                            </tr>
                        </thead>
                        <tbody>
                            <% for (Hearing hearing : hearings) { %>
                            <tr style="transition: all 0.3s ease;">
                                <td>
                                    <a href="<%=request.getContextPath()%>/case/view/<%= hearing.getCaseId() %>" style="color: var(--primary); text-decoration: none; font-weight: 600;">
                                        <i class="fas fa-folder"></i> Case #<%= hearing.getCaseId() %>
                                    </a>
                                </td>
                                <td><i class="fas fa-calendar" style="color: var(--primary);"></i> <%= hearing.getHearingDate() %></td>
                                <td><i class="fas fa-clock" style="color: var(--success);"></i> <%= hearing.getHearingTime() %></td>
                                <td><i class="fas fa-door-open" style="color: var(--warning);"></i> <%= hearing.getCourtroom() %></td>
                                <td>
                                    <% String status = hearing.getStatus();
                                       if ("SCHEDULED".equals(status)) { %>
                                        <span class="status scheduled"><i class="fas fa-calendar-check"></i> Scheduled</span>
                                    <% } else if ("COMPLETED".equals(status)) { %>
                                        <span class="status closed"><i class="fas fa-check-circle"></i> Completed</span>
                                    <% } else if ("POSTPONED".equals(status)) { %>
                                        <span class="status evidence"><i class="fas fa-clock"></i> Postponed</span>
                                    <% } else if ("CANCELLED".equals(status)) { %>
                                        <span class="status filed"><i class="fas fa-times-circle"></i> Cancelled</span>
                                    <% } else { %>
                                        <span class="status"><%= status %></span>
                                    <% } %>
                                </td>
                                <td style="max-width: 200px; overflow: hidden; text-overflow: ellipsis; white-space: nowrap;" title="<%= hearing.getNotes() != null ? hearing.getNotes() : "-" %>"><%= hearing.getNotes() != null ? hearing.getNotes() : "-" %></td>
                                <td>
                                    <div style="display: flex; gap: 0.5rem; flex-wrap: wrap;">
                                        <a href="<%=request.getContextPath()%>/case/view/<%= hearing.getCaseId() %>" class="btn btn-sm btn-primary">
                                            <i class="fas fa-eye"></i> View Case
                                        </a>
                                        <% if ("JUDGE".equals(user.getRole()) || "CLERK".equals(user.getRole())) { %>
                                        <form action="<%=request.getContextPath()%>/hearing" method="post" style="display:inline;">
                                            <input type="hidden" name="action" value="update">
                                            <input type="hidden" name="hearingId" value="<%= hearing.getHearingId() %>">
                                            <input type="hidden" name="caseId" value="<%= hearing.getCaseId() %>">
                                            <select name="status" onchange="this.form.submit()" class="btn btn-sm btn-warning" style="background: #f59e0b; color: white; border: none; padding: 6px 12px; border-radius: 6px; font-size: 0.8rem;">
                                                <option value="">Update Status</option>
                                                <option value="COMPLETED">Completed</option>
                                                <option value="POSTPONED">Postponed</option>
                                                <option value="CANCELLED">Cancelled</option>
                                            </select>
                                        </form>
                                        <% } else { %>
                                        <span class="btn btn-sm btn-secondary" style="opacity: 0.6; cursor: not-allowed;">
                                            <i class="fas fa-lock"></i> View Only
                                        </span>
                                        <% } %>
                                    </div>
                                </td>
                            </tr>
                            <% } %>
                        </tbody>
                    </table>
                </div>
            <% } else { %>
                <div style="text-align: center; padding: 3rem; background: var(--light); border-radius: 12px;">
                    <i class="fas fa-calendar-times" style="font-size: 4rem; margin-bottom: 1.5rem; color: var(--text-light); opacity: 0.5;"></i>
                    <h4 style="color: var(--dark); margin-bottom: 1rem;">No Hearings Today</h4>
                    <p style="color: var(--text-light); margin-bottom: 1.5rem;">There are no hearings scheduled for today.</p>
                    <div style="display: flex; gap: 1rem; justify-content: center; flex-wrap: wrap;">
                        <a href="<%=request.getContextPath()%>/case/" class="btn btn-primary">
                            <i class="fas fa-briefcase"></i> View All Cases
                        </a>
                        <a href="<%=request.getContextPath()%>/case/search" class="btn btn-secondary">
                            <i class="fas fa-search"></i> Search Cases
                        </a>
                    </div>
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
        
        .status {
            padding: 6px 12px;
            border-radius: 20px;
            font-size: 0.8rem;
            font-weight: 600;
            text-transform: uppercase;
            letter-spacing: 0.5px;
        }
        
        .status.scheduled { 
            background: linear-gradient(135deg, #dbeafe 0%, #bfdbfe 100%); 
            color: #1d4ed8; 
        }
        .status.closed { 
            background: linear-gradient(135deg, #dcfce7 0%, #bbf7d0 100%); 
            color: #166534; 
        }
        .status.evidence { 
            background: linear-gradient(135deg, #fef3c7 0%, #fde68a 100%); 
            color: #d97706; 
        }
        .status.filed { 
            background: linear-gradient(135deg, #fee2e2 0%, #fecaca 100%); 
            color: #dc2626; 
        }
        
        .btn-sm {
            padding: 6px 12px;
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
            .case-table th:nth-child(6),
            .case-table td:nth-child(6) {
                display: none;
            }
            
            .status {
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
