package com.controller;

import com.util.EmailUtil;
import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import java.io.IOException;

@WebServlet("/SendEmailServlet")
public class SendEmailServlet extends HttpServlet {
    
    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response) 
            throws ServletException, IOException {
        
        String recipientEmail = request.getParameter("recipientEmail");
        String recipientName = request.getParameter("recipientName");
        String subject = request.getParameter("subject");
        String message = request.getParameter("message");
        
        boolean emailSent = EmailUtil.sendEmail(recipientEmail, subject, message);
        
        if (emailSent) {
            request.setAttribute("message", "Email sent successfully to " + recipientName);
            request.setAttribute("messageType", "success");
        } else {
            request.setAttribute("message", "Failed to send email. Please try again.");
            request.setAttribute("messageType", "error");
        }
        
        request.getRequestDispatcher("send-email.jsp").forward(request, response);
    }
}