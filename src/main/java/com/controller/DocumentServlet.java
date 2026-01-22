package com.controller;

import com.model.User;
import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import javax.servlet.http.HttpSession;
import java.io.IOException;

@WebServlet("/document/*")
public class DocumentServlet extends HttpServlet {
    private static final long serialVersionUID = 1L;
    
    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response) 
            throws ServletException, IOException {
        HttpSession session = request.getSession();
        User user = (User) session.getAttribute("user");
        
        if (user == null) {
            response.sendRedirect("../login.jsp");
            return;
        }
        
        String pathInfo = request.getPathInfo();
        
        if (pathInfo != null && pathInfo.startsWith("/list/")) {
            String caseId = pathInfo.substring("/list/".length());
            request.setAttribute("caseId", caseId);
            request.setAttribute("canEdit", "JUDGE".equals(user.getRole()) || "CLERK".equals(user.getRole()));
            request.getRequestDispatcher("/document-list.jsp").forward(request, response);
        } else if (pathInfo != null && pathInfo.startsWith("/view/")) {
            String caseId = pathInfo.substring("/view/".length());
            request.setAttribute("caseId", caseId);
            request.setAttribute("canEdit", false); // View only
            request.getRequestDispatcher("/document-list.jsp").forward(request, response);
        } else {
            response.sendRedirect("../case/");
        }
    }
}