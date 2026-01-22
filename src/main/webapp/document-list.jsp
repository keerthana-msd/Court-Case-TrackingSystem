<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ page import="com.model.User" %>
<%@ page import="com.model.Document" %>
<%@ page import="java.util.List" %>
<%
    User user = (User) session.getAttribute("user");
    if (user == null) {
        response.sendRedirect("login.jsp");
        return;
    }
    
    Integer caseId = (Integer) request.getAttribute("caseId");
    List<Document> documents = (List<Document>) request.getAttribute("documents");
%>
<!DOCTYPE html>
<html>
<head>
    <meta charset="UTF-8">
    <title>Document Management - Court Case Tracking System</title>
    <link rel="stylesheet" href="<%=request.getContextPath()%>/css/style.css">
    <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.0.0/css/all.min.css">
</head>
<body class="dashboard">
    <div class="header">
        <h1><i class="fas fa-gavel"></i> Court Case Tracking System</h1>
        <div class="user-info">
            <span><i class="fas fa-user-circle"></i> <%= user.getFullName() %></span>
            <a href="<%=request.getContextPath()%>/dashboard" class="btn btn-sm"><i class="fas fa-home"></i> Dashboard</a>
        </div>
    </div>
    
    <div class="dashboard-container">
        <div class="card">
            <h3><i class="fas fa-file-upload"></i> Upload Document</h3>
            <form action="<%=request.getContextPath()%>/upload" method="post" enctype="multipart/form-data">
                <input type="hidden" name="caseId" value="<%= caseId %>">
                
                <div class="form-group">
                    <label for="documentType"><i class="fas fa-tag"></i> Document Type</label>
                    <select id="documentType" name="documentType" required>
                        <option value="">Select Type</option>
                        <option value="EVIDENCE">Evidence</option>
                        <option value="PETITION">Petition</option>
                        <option value="AFFIDAVIT">Affidavit</option>
                        <option value="ORDER">Court Order</option>
                        <option value="JUDGMENT">Judgment</option>
                        <option value="OTHER">Other</option>
                    </select>
                </div>
                
                <div class="form-group">
                    <label for="file"><i class="fas fa-file"></i> Select File (Max 10MB)</label>
                    <input type="file" id="file" name="file" required accept=".pdf,.doc,.docx,.jpg,.jpeg,.png">
                </div>
                
                <button type="submit" class="btn btn-primary">
                    <i class="fas fa-upload"></i> Upload Document
                </button>
                <a href="<%=request.getContextPath()%>/case/view/<%= caseId %>" class="btn btn-secondary">
                    <i class="fas fa-arrow-left"></i> Back to Case
                </a>
            </form>
        </div>
        
        <% if (documents != null && !documents.isEmpty()) { %>
        <div class="card">
            <h3><i class="fas fa-folder-open"></i> Uploaded Documents</h3>
            <table class="data-table">
                <thead>
                    <tr>
                        <th>Document Name</th>
                        <th>Type</th>
                        <th>Size</th>
                        <th>Uploaded By</th>
                        <th>Upload Date</th>
                        <th>Actions</th>
                    </tr>
                </thead>
                <tbody>
                    <% for (Document doc : documents) { %>
                    <tr>
                        <td><i class="fas fa-file-pdf"></i> <%= doc.getDocumentName() %></td>
                        <td><span class="badge"><%= doc.getDocumentType() %></span></td>
                        <td><%= String.format("%.2f KB", doc.getFileSize() / 1024.0) %></td>
                        <td><%= doc.getUploaderName() %></td>
                        <td><%= doc.getUploadDate() %></td>
                        <td>
                            <a href="<%=request.getContextPath()%>/upload/download/<%= doc.getDocumentId() %>" 
                               class="btn btn-sm btn-success">
                                <i class="fas fa-download"></i> Download
                            </a>
                        </td>
                    </tr>
                    <% } %>
                </tbody>
            </table>
        </div>
        <% } %>
    </div>
</body>
</html>
