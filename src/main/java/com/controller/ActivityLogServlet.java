package com.controller;

import com.dao.ActivityLogDAO;
import com.model.ActivityLog;
import com.model.User;
import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import javax.servlet.http.HttpSession;
import java.io.IOException;
import java.util.List;

@WebServlet("/activity-logs")
public class ActivityLogServlet extends HttpServlet {
    private static final long serialVersionUID = 1L;
    private ActivityLogDAO activityLogDAO;
    
    @Override
    public void init() {
        activityLogDAO = new ActivityLogDAO();
    }
    
    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response) 
            throws ServletException, IOException {
        HttpSession session = request.getSession();
        User user = (User) session.getAttribute("user");
        
        if (user == null) {
            response.sendRedirect(request.getContextPath() + "/login.jsp");
            return;
        }
        
        String fromDate = request.getParameter("fromDate");
        String toDate = request.getParameter("toDate");
        String userFilter = request.getParameter("userFilter");
        String actionFilter = request.getParameter("actionFilter");
        
        List<ActivityLog> logs;
        
        if (fromDate != null && toDate != null) {
            logs = activityLogDAO.getLogsByDateRange(fromDate, toDate);
        } else {
            logs = activityLogDAO.getRecentLogs(50); // Get last 50 logs
        }
        
        request.setAttribute("logs", logs);
        request.getRequestDispatcher("/activity-logs.jsp").forward(request, response);
    }
    
    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response) 
            throws ServletException, IOException {
        String action = request.getParameter("action");
        
        if ("export".equals(action)) {
            exportLogs(request, response);
        }
    }
    
    private void exportLogs(HttpServletRequest request, HttpServletResponse response) 
            throws IOException {
        response.setContentType("text/csv");
        response.setHeader("Content-Disposition", "attachment; filename=activity_logs.csv");
        
        java.io.PrintWriter out = response.getWriter();
        out.println("Timestamp,User,Action,Description,IP Address");
        
        List<ActivityLog> logs = activityLogDAO.getRecentLogs(100);
        for (ActivityLog log : logs) {
            out.printf("%s,%s,%s,%s,%s%n",
                log.getTimestamp(),
                log.getUsername(),
                log.getAction(),
                log.getDescription(),
                log.getIpAddress()
            );
        }
    }
}
