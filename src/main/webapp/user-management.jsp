<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ page import="com.model.User" %>
<%@ page import="java.util.List" %>
<%@ page import="com.util.LanguageUtil" %>
<%
    User user = (User) session.getAttribute("user");
    if (user == null || !"ADMIN".equals(user.getRole())) {
        response.sendRedirect("login.jsp");
        return;
    }
    
    List<User> users = (List<User>) request.getAttribute("users");
    String successMessage = (String) request.getAttribute("successMessage");
    String errorMessage = (String) request.getAttribute("errorMessage");
    
    String lang = (String) session.getAttribute("userLanguage");
    if (lang == null) lang = "en";
%>
<!DOCTYPE html>
<html>
<head>
    <meta charset="UTF-8">
    <title>User Management - Court Case Tracking System</title>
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
            <span><i class="fas fa-user-shield"></i> <%= user.getFullName() %> (Admin)</span>
            <a href="dashboard" class="btn btn-sm"><i class="fas fa-home"></i> Dashboard</a>
            <a href="settings" class="btn btn-sm" style="background: #6c757d; color: white;"><i class="fas fa-cog"></i> Settings</a>
        </div>
    </div>
    
    <div class="dashboard-container">
        <% if (successMessage != null) { %>
            <div class="alert alert-success">
                <i class="fas fa-check-circle"></i> 
                <% if ("user_created".equals(successMessage)) { %>
                    User created successfully!
                <% } else if ("user_updated".equals(successMessage)) { %>
                    User updated successfully!
                <% } else if ("user_deactivated".equals(successMessage)) { %>
                    User deactivated successfully!
                <% } else if ("user_activated".equals(successMessage)) { %>
                    User activated successfully!
                <% } else { %>
                    Operation completed successfully!
                <% } %>
            </div>
        <% } %>
        
        <% if (errorMessage != null) { %>
            <div class="alert alert-error">
                <i class="fas fa-exclamation-triangle"></i> 
                <% if ("creation_failed".equals(errorMessage)) { %>
                    Failed to create user. Username might already exist.
                <% } else if ("update_failed".equals(errorMessage)) { %>
                    Failed to update user.
                <% } else if ("deactivation_failed".equals(errorMessage)) { %>
                    Failed to deactivate user.
                <% } else if ("activation_failed".equals(errorMessage)) { %>
                    Failed to activate user.
                <% } else { %>
                    An error occurred. Please try again.
                <% } %>
            </div>
        <% } %>
        <div class="card">
            <h3><i class="fas fa-users-cog"></i> User Management</h3>
            <p>Manage system users, roles, and permissions.</p>
            <button onclick="showAddUserModal()" class="btn btn-primary" style="margin-top: 1rem;">
                <i class="fas fa-user-plus"></i> Add New User
            </button>
        </div>
        
        <!-- User Statistics -->
        <div class="card">
            <h3><i class="fas fa-chart-pie"></i> User Statistics</h3>
            <div class="stats-grid">
                <div class="stat-card blue">
                    <h4><i class="fas fa-users"></i> Total Users</h4>
                    <div class="number"><%= users != null ? users.size() : 0 %></div>
                    <p>Active system users</p>
                </div>
                <div class="stat-card orange">
                    <h4><i class="fas fa-gavel"></i> Judges</h4>
                    <div class="number"><%= users != null ? users.stream().mapToInt(u -> "JUDGE".equals(u.getRole()) ? 1 : 0).sum() : 0 %></div>
                    <p>Active judges</p>
                </div>
                <div class="stat-card green">
                    <h4><i class="fas fa-briefcase"></i> Lawyers</h4>
                    <div class="number"><%= users != null ? users.stream().mapToInt(u -> "LAWYER".equals(u.getRole()) ? 1 : 0).sum() : 0 %></div>
                    <p>Registered lawyers</p>
                </div>
            </div>
        </div>
        
        <!-- User List -->
        <div class="card">
            <h3><i class="fas fa-list"></i> All Users</h3>
            <div style="margin-bottom: 1rem; display: flex; gap: 1rem; flex-wrap: wrap;">
                <input type="text" id="searchUser" placeholder="Search users..." style="flex: 1; min-width: 200px; padding: 0.75rem; border: 1px solid #ddd; border-radius: 5px;">
                <select id="filterRole" style="padding: 0.75rem; border: 1px solid #ddd; border-radius: 5px;">
                    <option value="">All Roles</option>
                    <option value="ADMIN">Admin</option>
                    <option value="JUDGE">Judge</option>
                    <option value="CLERK">Clerk</option>
                    <option value="LAWYER">Lawyer</option>
                    <option value="CITIZEN">Citizen</option>
                </select>
            </div>
            
            <table class="table">
                <thead>
                    <tr>
                        <th>Username</th>
                        <th>Full Name</th>
                        <th>Email</th>
                        <th>Role</th>
                        <th>Status</th>
                        <th>Actions</th>
                    </tr>
                </thead>
                <tbody>
                    <% if (users != null && !users.isEmpty()) { %>
                        <% for (User u : users) { %>
                            <tr>
                                <td><%= u.getUsername() %></td>
                                <td><%= u.getFullName() != null ? u.getFullName() : "N/A" %></td>
                                <td><%= u.getEmail() != null ? u.getEmail() : "N/A" %></td>
                                <td>
                                    <% String role = u.getRole();
                                       if ("ADMIN".equals(role)) { %>
                                        <span class="status-badge" style="background: #dc2626; color: white;">ADMIN</span>
                                    <% } else if ("JUDGE".equals(role)) { %>
                                        <span class="status-badge" style="background: #7c3aed; color: white;">JUDGE</span>
                                    <% } else if ("CLERK".equals(role)) { %>
                                        <span class="status-badge" style="background: #0ea5e9; color: white;">CLERK</span>
                                    <% } else if ("LAWYER".equals(role)) { %>
                                        <span class="status-badge" style="background: #f59e0b; color: white;">LAWYER</span>
                                    <% } else if ("CITIZEN".equals(role)) { %>
                                        <span class="status-badge" style="background: #10b981; color: white;">CITIZEN</span>
                                    <% } else { %>
                                        <span class="status-badge"><%= role %></span>
                                    <% } %>
                                </td>
                                <td>
                                    <% if (u.isActive()) { %>
                                        <span class="status-badge status-judgment">Active</span>
                                    <% } else { %>
                                        <span class="status-badge" style="background: #6b7280; color: white;">Inactive</span>
                                    <% } %>
                                </td>
                                <td>
                                    <button onclick="editUser('<%= u.getUsername() %>')" class="btn btn-sm btn-warning"><i class="fas fa-edit"></i></button>
                                    <button onclick="viewUser('<%= u.getUsername() %>')" class="btn btn-sm btn-primary"><i class="fas fa-eye"></i></button>
                                    <% if (!"ADMIN".equals(u.getRole())) { %>
                                        <% if (u.isActive()) { %>
                                            <button onclick="deactivateUser('<%= u.getUserId() %>')" class="btn btn-sm btn-danger"><i class="fas fa-ban"></i></button>
                                        <% } else { %>
                                            <button onclick="activateUser('<%= u.getUserId() %>')" class="btn btn-sm btn-success"><i class="fas fa-check"></i></button>
                                        <% } %>
                                    <% } %>
                                </td>
                            </tr>
                        <% } %>
                    <% } else { %>
                        <tr>
                            <td colspan="6" style="text-align: center; padding: 2rem; color: var(--text-light);">
                                <i class="fas fa-users" style="font-size: 2rem; margin-bottom: 1rem; opacity: 0.5;"></i><br>
                                No users found in the system.
                            </td>
                        </tr>
                    <% } %>
                </tbody>
            </table>
        </div>
        
        <!-- Role Permissions -->
        <div class="card">
            <h3><i class="fas fa-shield-alt"></i> Role Permissions</h3>
            <div style="display: grid; grid-template-columns: repeat(auto-fit, minmax(250px, 1fr)); gap: 1rem;">
                <div style="padding: 1rem; background: #fef2f2; border-radius: 8px; border-left: 4px solid #dc2626;">
                    <h4 style="color: #dc2626; margin-bottom: 0.5rem;"><i class="fas fa-user-shield"></i> Admin</h4>
                    <ul style="font-size: 0.9rem; color: #991b1b; margin-left: 1.5rem;">
                        <li>Full system access</li>
                        <li>User management</li>
                        <li>System configuration</li>
                        <li>All reports access</li>
                    </ul>
                </div>
                
                <div style="padding: 1rem; background: #f3e8ff; border-radius: 8px; border-left: 4px solid #7c3aed;">
                    <h4 style="color: #7c3aed; margin-bottom: 0.5rem;"><i class="fas fa-gavel"></i> Judge</h4>
                    <ul style="font-size: 0.9rem; color: #6b21a8; margin-left: 1.5rem;">
                        <li>View assigned cases</li>
                        <li>Schedule hearings</li>
                        <li>Enter judgments</li>
                        <li>Case reports</li>
                    </ul>
                </div>
                
                <div style="padding: 1rem; background: #dbeafe; border-radius: 8px; border-left: 4px solid #0ea5e9;">
                    <h4 style="color: #0369a1; margin-bottom: 0.5rem;"><i class="fas fa-clipboard-list"></i> Clerk</h4>
                    <ul style="font-size: 0.9rem; color: #075985; margin-left: 1.5rem;">
                        <li>Register new cases</li>
                        <li>Update case info</li>
                        <li>Assign judges</li>
                        <li>Manage documents</li>
                    </ul>
                </div>
                
                <div style="padding: 1rem; background: #fef3c7; border-radius: 8px; border-left: 4px solid #f59e0b;">
                    <h4 style="color: #d97706; margin-bottom: 0.5rem;"><i class="fas fa-briefcase"></i> Lawyer</h4>
                    <ul style="font-size: 0.9rem; color: #b45309; margin-left: 1.5rem;">
                        <li>View case details</li>
                        <li>Upload documents</li>
                        <li>Track case progress</li>
                        <li>View hearings</li>
                    </ul>
                </div>
            </div>
        </div>
    </div>
    
    <!-- Add User Modal -->
    <div id="addUserModal" class="modal" style="display: none;">
        <div class="modal-content">
            <div class="modal-header">
                <h3><i class="fas fa-user-plus"></i> Add New User</h3>
                <span class="close" onclick="closeAddUserModal()">&times;</span>
            </div>
            <form action="user-management" method="post" class="modal-body">
                <input type="hidden" name="action" value="create">
                
                <div class="form-group">
                    <label for="username">Username *</label>
                    <input type="text" id="username" name="username" required>
                </div>
                
                <div class="form-group">
                    <label for="password">Password *</label>
                    <input type="password" id="password" name="password" required>
                </div>
                
                <div class="form-group">
                    <label for="fullName">Full Name *</label>
                    <input type="text" id="fullName" name="fullName" required>
                </div>
                
                <div class="form-group">
                    <label for="email">Email *</label>
                    <input type="email" id="email" name="email" required>
                </div>
                
                <div class="form-group">
                    <label for="phone">Phone</label>
                    <input type="tel" id="phone" name="phone">
                </div>
                
                <div class="form-group">
                    <label for="role">Role *</label>
                    <select id="role" name="role" required>
                        <option value="">Select Role</option>
                        <option value="JUDGE">Judge</option>
                        <option value="CLERK">Clerk</option>
                        <option value="LAWYER">Lawyer</option>
                        <option value="CITIZEN">Citizen</option>
                    </select>
                </div>
                
                <div class="modal-footer">
                    <button type="button" class="btn btn-secondary" onclick="closeAddUserModal()">Cancel</button>
                    <button type="submit" class="btn btn-primary">Create User</button>
                </div>
            </form>
        </div>
    </div>
    
    <script>
        function showAddUserModal() {
            document.getElementById('addUserModal').style.display = 'block';
        }
        
        function closeAddUserModal() {
            document.getElementById('addUserModal').style.display = 'none';
            document.getElementById('addUserModal').querySelector('form').reset();
        }
        
        function editUser(username) {
            alert('Edit user: ' + username);
        }
        
        function viewUser(username) {
            alert('View user details: ' + username);
        }
        
        function deactivateUser(userId) {
            if (confirm('Are you sure you want to deactivate this user?')) {
                const form = document.createElement('form');
                form.method = 'POST';
                form.action = 'user-management';
                form.innerHTML = '<input type="hidden" name="action" value="deactivate"><input type="hidden" name="userId" value="' + userId + '">';
                document.body.appendChild(form);
                form.submit();
            }
        }
        
        function activateUser(userId) {
            if (confirm('Are you sure you want to activate this user?')) {
                const form = document.createElement('form');
                form.method = 'POST';
                form.action = 'user-management';
                form.innerHTML = '<input type="hidden" name="action" value="activate"><input type="hidden" name="userId" value="' + userId + '">';
                document.body.appendChild(form);
                form.submit();
            }
        }
        
        // Search functionality
        document.getElementById('searchUser').addEventListener('input', function() {
            const searchTerm = this.value.toLowerCase();
            const rows = document.querySelectorAll('.table tbody tr');
            
            rows.forEach(row => {
                const text = row.textContent.toLowerCase();
                row.style.display = text.includes(searchTerm) ? '' : 'none';
            });
        });
        
        // Filter by role
        document.getElementById('filterRole').addEventListener('change', function() {
            const role = this.value;
            const rows = document.querySelectorAll('.table tbody tr');
            
            rows.forEach(row => {
                if (!role) {
                    row.style.display = '';
                } else {
                    const roleCell = row.querySelector('td:nth-child(4)');
                    row.style.display = roleCell.textContent.includes(role) ? '' : 'none';
                }
            });
        });
    </script>
    
    <style>
        .btn-sm {
            padding: 0.375rem 0.75rem;
            font-size: 0.875rem;
            margin: 0 0.25rem;
        }
        body.dark-theme input, body.dark-theme select {
            background: #0f172a;
            border-color: #334155;
            color: #e2e8f0;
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
        
        .form-group input:focus,
        .form-group select:focus {
            outline: none;
            border-color: var(--primary);
            box-shadow: 0 0 0 3px rgba(59, 130, 246, 0.1);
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
