package com.controller;

import com.model.User;
import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import javax.servlet.http.HttpSession;
import java.io.IOException;

@WebServlet("/notifications")
public class NotificationServlet extends HttpServlet {
    private static final long serialVersionUID = 1L;
    
    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response) 
            throws ServletException, IOException {
        HttpSession session = request.getSession();
        User user = (User) session.getAttribute("user");
        
        if (user == null) {
            response.sendRedirect(request.getContextPath() + "/login.jsp");
            return;
        }
        
        request.getRequestDispatcher("/notifications.jsp").forward(request, response);
    }
    
    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response) 
            throws ServletException, IOException {
        HttpSession session = request.getSession();
        User user = (User) session.getAttribute("user");
        
        if (user == null) {
            response.sendRedirect(request.getContextPath() + "/login.jsp");
            return;
        }
        
        String action = request.getParameter("action");
        
        if ("savePreferences".equals(action)) {
            saveNotificationPreferences(request, response, session);
        } else if ("sendEmail".equals(action)) {
            sendEmail(request, response, user);
        }
    }
    
    private void saveNotificationPreferences(HttpServletRequest request, 
                                            HttpServletResponse response, 
                                            HttpSession session) throws IOException {
        String hearingReminders = request.getParameter("hearingReminders");
        String statusUpdates = request.getParameter("statusUpdates");
        String judgmentNotifications = request.getParameter("judgmentNotifications");
        String documentAlerts = request.getParameter("documentAlerts");
        String dailySummary = request.getParameter("dailySummary");
        
        // Store in session (in production, save to database)
        session.setAttribute("notif_hearingReminders", hearingReminders);
        session.setAttribute("notif_statusUpdates", statusUpdates);
        session.setAttribute("notif_judgmentNotifications", judgmentNotifications);
        session.setAttribute("notif_documentAlerts", documentAlerts);
        session.setAttribute("notif_dailySummary", dailySummary);
        
        response.sendRedirect("notifications.jsp?success=preferences_saved");
    }
    
    private void sendEmail(HttpServletRequest request, HttpServletResponse response, User user) 
            throws IOException {
        String recipients = request.getParameter("recipients");
        String emailType = request.getParameter("emailType");
        String subject = request.getParameter("subject");
        String message = request.getParameter("message");
        
        // In production, implement actual email sending using EmailUtil
        // For now, just redirect with success message
        
        response.sendRedirect("notifications.jsp?success=email_sent");
    }
}
