<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ page import="com.model.User" %>
<%@ page import="com.model.User" %>
<%@ page import="java.util.List" %>
<%
    User user = (User) session.getAttribute("user");
    if (user == null || (!"CLERK".equals(user.getRole()) && !"ADMIN".equals(user.getRole()))) {
        response.sendRedirect("login.jsp");
        return;
    }
    
    List<User> judges = (List<User>) request.getAttribute("judges");
%>
<!DOCTYPE html>
<html>
<head>
    <meta charset="UTF-8">
    <title>Register New Case - Court Case Tracking System</title>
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
        <h1><i class="fas fa-plus-circle"></i> Register New Case</h1>
        <div class="user-info">
            <span><i class="fas fa-user-circle"></i> <%= user.getFullName() %> (<%= user.getRole() %>)</span>
            <a href="<%=request.getContextPath()%>/dashboard" class="btn btn-secondary"><i class="fas fa-home"></i> Dashboard</a>
            <a href="<%=request.getContextPath()%>/case/" class="btn btn-primary"><i class="fas fa-list"></i> All Cases</a>
            <form action="<%=request.getContextPath()%>/login" method="post" style="display: inline;">
                <input type="hidden" name="action" value="logout">
                <button type="submit" class="logout-btn"><i class="fas fa-sign-out-alt"></i> Logout</button>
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
                <% if ("case_created".equals(success)) { %>
                    Case registered successfully!
                <% } else { %>
                    Operation completed successfully!
                <% } %>
            </div>
        <% } %>
        
        <% if (error != null) { %>
            <div class="alert alert-error">
                <i class="fas fa-exclamation-triangle"></i> 
                <% if ("missing_parameters".equals(error)) { %>
                    Please fill in all required fields.
                <% } else if ("creation_failed".equals(error)) { %>
                    Failed to create case. Please try again.
                <% } else if ("invalid_judge_id".equals(error)) { %>
                    Invalid judge selection. Please choose a valid judge.
                <% } else { %>
                    An error occurred. Please try again.
                <% } %>
            </div>
        <% } %>
        <form action="<%=request.getContextPath()%>/case" method="post">
            <input type="hidden" name="action" value="create">
            <!-- Case Information Section -->
            <div class="card">
                <h3><i class="fas fa-info-circle"></i> Case Information</h3>
                <div class="form-row">
                    <div class="form-col">
                        <label for="caseType"><i class="fas fa-tag"></i> Case Type *</label>
                        <select id="caseType" name="caseType" required>
                            <option value="">Select Case Type</option>
                            <option value="CIVIL">Civil Case</option>
                            <option value="CRIMINAL">Criminal Case</option>
                        </select>
                    </div>
                    <div class="form-col">
                        <label for="priority"><i class="fas fa-exclamation-triangle"></i> Priority Level *</label>
                        <select id="priority" name="priority" required>
                            <option value="LOW">Low Priority</option>
                            <option value="MEDIUM" selected>Medium Priority</option>
                            <option value="HIGH">High Priority</option>
                        </select>
                    </div>
                </div>
            </div>

            <!-- Case Details Section -->
            <div class="card">
                <h3><i class="fas fa-file-alt"></i> Case Details</h3>
                <div class="form-row">
                    <div class="form-col" style="grid-column: 1 / -1;">
                        <label for="title"><i class="fas fa-heading"></i> Case Title *</label>
                        <input type="text" id="title" name="title" placeholder="Enter descriptive case title" required>
                    </div>
                </div>
                <div class="form-row">
                    <div class="form-col" style="grid-column: 1 / -1;">
                        <label for="description"><i class="fas fa-align-left"></i> Case Description</label>
                        <textarea id="description" name="description" rows="4" placeholder="Provide detailed description of the case..."></textarea>
                    </div>
                </div>
            </div>

            <!-- Parties Involved Section -->
            <div class="card">
                <h3><i class="fas fa-users"></i> Parties Involved</h3>
                <div class="form-row">
                    <div class="form-col">
                        <label for="plaintiff"><i class="fas fa-user"></i> Plaintiff *</label>
                        <input type="text" id="plaintiff" name="plaintiff" placeholder="Enter plaintiff name" required>
                    </div>
                    <div class="form-col">
                        <label for="defendant"><i class="fas fa-user-tie"></i> Defendant *</label>
                        <input type="text" id="defendant" name="defendant" placeholder="Enter defendant name" required>
                    </div>
                </div>
                <div class="form-row">
                    <div class="form-col">
                        <label for="plaintiffLawyer"><i class="fas fa-briefcase"></i> Plaintiff Lawyer</label>
                        <input type="text" id="plaintiffLawyer" name="plaintiffLawyer" placeholder="Enter plaintiff's lawyer (optional)">
                    </div>
                    <div class="form-col">
                        <label for="defendantLawyer"><i class="fas fa-briefcase"></i> Defendant Lawyer</label>
                        <input type="text" id="defendantLawyer" name="defendantLawyer" placeholder="Enter defendant's lawyer (optional)">
                    </div>
                </div>
            </div>

            <!-- Judge Assignment Section -->
            <div class="card">
                <h3><i class="fas fa-gavel"></i> Judge Assignment</h3>
                <div class="form-row">
                    <div class="form-col">
                        <label for="judgeId"><i class="fas fa-user-tie"></i> Assign Judge *</label>
                        <select id="judgeId" name="judgeId" required>
                            <option value="">Select Judge</option>
                            <% if (judges != null) {
                                for (User judge : judges) { %>
                                <option value="<%= judge.getUserId() %>"><%= judge.getFullName() %></option>
                            <% }
                            } else { %>
                                <option value="1">Judge Smith</option>
                                <option value="2">Judge Johnson</option>
                                <option value="3">Judge Williams</option>
                            <% } %>
                        </select>
                    </div>
                    <div class="form-col">
                        <label><i class="fas fa-info-circle"></i> Case Status</label>
                        <input type="text" value="FILED" readonly style="background: #f8fafc; color: #64748b;">
                        <small style="color: var(--text-light); font-size: 0.8rem;">New cases are automatically set to FILED status</small>
                    </div>
                </div>
            </div>

            <!-- Form Actions -->
            <div class="card">
                <div style="display: flex; gap: 1rem; justify-content: flex-end; flex-wrap: wrap;">
                    <a href="<%=request.getContextPath()%>/case/" class="btn btn-secondary">
                        <i class="fas fa-times"></i> Cancel
                    </a>
                    <button type="reset" class="btn btn-warning">
                        <i class="fas fa-undo"></i> Reset Form
                    </button>
                    <button type="submit" class="btn btn-success">
                        <i class="fas fa-save"></i> Register Case
                    </button>
                </div>
            </div>
        </form>
    </div>

    <script>
        // Form validation and enhancement
        document.addEventListener('DOMContentLoaded', function() {
            const form = document.querySelector('form');
            const caseTypeSelect = document.getElementById('caseType');
            const titleInput = document.getElementById('title');
            
            // Auto-generate case title suggestions based on case type
            caseTypeSelect.addEventListener('change', function() {
                if (this.value === 'CIVIL' && !titleInput.value) {
                    titleInput.placeholder = 'e.g., Property Dispute, Contract Violation, Personal Injury';
                } else if (this.value === 'CRIMINAL' && !titleInput.value) {
                    titleInput.placeholder = 'e.g., Theft Case, Assault Case, Fraud Investigation';
                }
            });
            
            // Form submission validation
            form.addEventListener('submit', function(e) {
                const requiredFields = form.querySelectorAll('[required]');
                let isValid = true;
                
                requiredFields.forEach(field => {
                    if (!field.value.trim()) {
                        field.style.borderColor = '#dc2626';
                        isValid = false;
                    } else {
                        field.style.borderColor = '#e2e8f0';
                    }
                });
                
                if (!isValid) {
                    e.preventDefault();
                    alert('Please fill in all required fields marked with *');
                }
            });
            
            // Real-time validation feedback
            const inputs = form.querySelectorAll('input[required], select[required], textarea[required]');
            inputs.forEach(input => {
                input.addEventListener('blur', function() {
                    if (this.value.trim()) {
                        this.style.borderColor = '#10b981';
                    } else {
                        this.style.borderColor = '#dc2626';
                    }
                });
                
                input.addEventListener('input', function() {
                    if (this.value.trim()) {
                        this.style.borderColor = '#e2e8f0';
                    }
                });
            });
        });
    </script>

    <style>
        .form-row {
            display: grid;
            grid-template-columns: repeat(auto-fit, minmax(300px, 1fr));
            gap: 1.5rem;
            margin-bottom: 1.5rem;
        }
        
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
        
        .form-col input,
        .form-col select,
        .form-col textarea {
            padding: 12px 16px;
            border: 2px solid var(--border);
            border-radius: 8px;
            font-size: 1rem;
            transition: all 0.3s ease;
            background: var(--white);
            color: var(--dark);
        }
        
        .form-col input:focus,
        .form-col select:focus,
        .form-col textarea:focus {
            outline: none;
            border-color: var(--primary);
            box-shadow: 0 0 0 3px rgba(99, 102, 241, 0.1);
            transform: translateY(-1px);
        }
        
        .form-col textarea {
            resize: vertical;
            font-family: inherit;
        }
        
        .form-col small {
            margin-top: 0.25rem;
        }
        
        /* Enhanced button styles */
        .btn {
            transition: all 0.3s ease;
        }
        
        .btn:hover {
            transform: translateY(-2px);
            box-shadow: 0 8px 25px rgba(0,0,0,0.15);
        }
        
        /* Dark theme support */
        body.dark-theme .form-col input,
        body.dark-theme .form-col select,
        body.dark-theme .form-col textarea {
            background: #1e293b;
            border-color: #475569;
            color: #e2e8f0;
        }
        
        body.dark-theme .form-col input:focus,
        body.dark-theme .form-col select:focus,
        body.dark-theme .form-col textarea:focus {
            border-color: var(--primary);
            background: #334155;
        }
        
        body.dark-theme .form-col label {
            color: #cbd5e1;
        }
        
        @media (max-width: 768px) {
            .form-row {
                grid-template-columns: 1fr;
                gap: 1rem;
            }
            
            .dashboard-container {
                padding: 0 1rem 1rem;
            }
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