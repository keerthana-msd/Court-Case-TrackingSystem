package com.controller;

import com.model.User;
import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import javax.servlet.http.HttpSession;
import java.io.IOException;

@WebServlet("/judgment-view/*")
public class JudgmentViewServlet extends HttpServlet {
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
        
        if (pathInfo != null && pathInfo.startsWith("/enter/")) {
            if (!"JUDGE".equals(user.getRole())) {
                response.sendRedirect("../case/?error=access_denied");
                return;
            }
            String caseId = pathInfo.substring("/enter/".length());
            request.setAttribute("caseId", caseId);
            request.getRequestDispatcher("/enter-judgment.jsp").forward(request, response);
        } else if (pathInfo != null && pathInfo.startsWith("/view/")) {
            String caseId = pathInfo.substring("/view/".length());
            request.setAttribute("caseId", caseId);
            request.getRequestDispatcher("/view-judgment.jsp").forward(request, response);
        } else {
            response.sendRedirect("../case/");
        }
    }
}