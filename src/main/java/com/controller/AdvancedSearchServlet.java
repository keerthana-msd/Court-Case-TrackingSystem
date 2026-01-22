package com.controller;

import com.dao.CaseDAO;
import com.model.Case;
import com.model.User;

import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import javax.servlet.http.HttpSession;
import java.io.IOException;
import java.sql.Date;
import java.util.List;
import java.util.stream.Collectors;

@WebServlet("/search/advanced")
public class AdvancedSearchServlet extends HttpServlet {
    private static final long serialVersionUID = 1L;
    private CaseDAO caseDAO;
    
    @Override
    public void init() {
        caseDAO = new CaseDAO();
    }
    
    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response) 
            throws ServletException, IOException {
        request.getRequestDispatcher("/advanced-search.jsp").forward(request, response);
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
        
        String caseType = request.getParameter("caseType");
        String status = request.getParameter("status");
        String priority = request.getParameter("priority");
        String fromDate = request.getParameter("fromDate");
        String toDate = request.getParameter("toDate");
        String sortBy = request.getParameter("sortBy");
        
        List<Case> cases = caseDAO.getAllCases();
        
        // Apply filters
        if (caseType != null && !caseType.isEmpty() && !"ALL".equals(caseType)) {
            cases = cases.stream()
                .filter(c -> caseType.equals(c.getCaseType()))
                .collect(Collectors.toList());
        }
        
        if (status != null && !status.isEmpty() && !"ALL".equals(status)) {
            cases = cases.stream()
                .filter(c -> status.equals(c.getStatus()))
                .collect(Collectors.toList());
        }
        
        if (priority != null && !priority.isEmpty() && !"ALL".equals(priority)) {
            cases = cases.stream()
                .filter(c -> priority.equals(c.getPriority()))
                .collect(Collectors.toList());
        }
        
        if (fromDate != null && !fromDate.isEmpty()) {
            Date from = Date.valueOf(fromDate);
            cases = cases.stream()
                .filter(c -> c.getFilingDate() != null && !c.getFilingDate().before(from))
                .collect(Collectors.toList());
        }
        
        if (toDate != null && !toDate.isEmpty()) {
            Date to = Date.valueOf(toDate);
            cases = cases.stream()
                .filter(c -> c.getFilingDate() != null && !c.getFilingDate().after(to))
                .collect(Collectors.toList());
        }
        
        // Apply sorting
        if ("newest".equals(sortBy)) {
            cases.sort((c1, c2) -> c2.getFilingDate().compareTo(c1.getFilingDate()));
        } else if ("oldest".equals(sortBy)) {
            cases.sort((c1, c2) -> c1.getFilingDate().compareTo(c2.getFilingDate()));
        } else if ("priority".equals(sortBy)) {
            cases.sort((c1, c2) -> getPriorityValue(c2.getPriority()) - getPriorityValue(c1.getPriority()));
        }
        
        request.setAttribute("cases", cases);
        request.setAttribute("searchParams", request.getParameterMap());
        request.getRequestDispatcher("/search-results.jsp").forward(request, response);
    }
    
    private int getPriorityValue(String priority) {
        if ("HIGH".equals(priority)) return 3;
        if ("MEDIUM".equals(priority)) return 2;
        if ("LOW".equals(priority)) return 1;
        return 0;
    }
}
