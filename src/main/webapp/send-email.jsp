<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ include file="WEB-INF/theme-header.jsp" %>
<!DOCTYPE html>
<html>
<head>
    <title>Send Email - Court Case Tracking System</title>
    <link href="css/style.css" rel="stylesheet">
</head>
<body>
    <div class="container mt-4">
        <h2>Send Email Notification</h2>
        
        <form action="SendEmailServlet" method="post">
            <div class="form-group">
                <label for="recipientEmail">Recipient Email:</label>
                <input type="email" class="form-control" id="recipientEmail" name="recipientEmail" required>
            </div>
            
            <div class="form-group">
                <label for="recipientName">Recipient Name:</label>
                <input type="text" class="form-control" id="recipientName" name="recipientName" required>
            </div>
            
            <div class="form-group">
                <label for="subject">Subject:</label>
                <input type="text" class="form-control" id="subject" name="subject" required>
            </div>
            
            <div class="form-group">
                <label for="message">Message:</label>
                <textarea class="form-control" id="message" name="message" rows="5" required></textarea>
            </div>
            
            <button type="submit" class="btn btn-primary">Send Email</button>
            <a href="admin-dashboard.jsp" class="btn btn-secondary">Back</a>
        </form>
    </div>
</body>
</html>