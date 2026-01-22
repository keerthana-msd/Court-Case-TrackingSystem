package com.controller;

import com.model.User;
import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import javax.servlet.http.HttpSession;
import java.io.IOException;
import java.io.PrintWriter;

@WebServlet("/case-view")
public class CaseViewServlet extends HttpServlet {
    
    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response) 
            throws ServletException, IOException {
        
        HttpSession session = request.getSession();
        User user = (User) session.getAttribute("user");
        
        if (user == null) {
            response.sendRedirect("login.jsp");
            return;
        }
        
        response.setContentType("text/html");
        PrintWriter out = response.getWriter();
        
        out.println("<!DOCTYPE html>");
        out.println("<html>");
        out.println("<head>");
        out.println("<title>Case Details</title>");
        out.println("<link rel='stylesheet' href='css/style.css'>");
        out.println("</head>");
        out.println("<body class='dashboard'>");
        
        out.println("<div class='header'>");
        out.println("<h1>Case Details</h1>");
        out.println("<div class='user-info'>");
        out.println("<span>" + user.getFullName() + " (" + user.getRole() + ")</span>");
        out.println("<a href='dashboard' class='btn btn-secondary'>Dashboard</a>");
        out.println("</div>");
        out.println("</div>");
        
        out.println("<div class='dashboard-container'>");
        out.println("<div class='card'>");
        out.println("<h2>CIV/2024/0001</h2>");
        out.println("<p><strong>Title:</strong> Property Dispute</p>");
        out.println("<p><strong>Type:</strong> Civil</p>");
        out.println("<p><strong>Status:</strong> Filed</p>");
        out.println("<p><strong>Priority:</strong> Medium</p>");
        out.println("<p><strong>Plaintiff:</strong> John Doe</p>");
        out.println("<p><strong>Defendant:</strong> Jane Smith</p>");
        out.println("<p><strong>Description:</strong> Property boundary dispute between neighbors</p>");
        out.println("<p><strong>Filing Date:</strong> 2024-01-15</p>");
        out.println("<div style='margin-top: 2rem;'>");
        out.println("<a href='case/search' class='btn btn-primary'>Back to Search</a>");
        out.println("</div>");
        out.println("</div>");
        out.println("</div>");
        
        out.println("</body>");
        out.println("</html>");
    }
}