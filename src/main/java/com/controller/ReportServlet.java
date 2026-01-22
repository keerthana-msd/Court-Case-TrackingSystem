package com.controller;

import com.model.User;
import com.dao.CaseDAO;
import com.model.Case;
import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import javax.servlet.http.HttpSession;
import java.io.IOException;
import java.io.PrintWriter;
import java.util.List;
import java.time.LocalDate;
import java.time.format.DateTimeFormatter;

@WebServlet({"/reports", "/reports/*", "/report/*"})
public class ReportServlet extends HttpServlet {
    private static final long serialVersionUID = 1L;
    private CaseDAO caseDAO;
    
    @Override
    public void init() {
        caseDAO = new CaseDAO();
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
        
        String pathInfo = request.getPathInfo();
        String servletPath = request.getServletPath();
        
        System.out.println("DEBUG: pathInfo=" + pathInfo + ", servletPath=" + servletPath);
        
        if ((pathInfo != null && pathInfo.equals("/export")) || 
            (servletPath != null && servletPath.contains("/export")) ||
            "export".equals(request.getParameter("action"))) {
            handleExport(request, response);
        } else {
            request.getRequestDispatcher("/reports.jsp").forward(request, response);
        }
    }
    
    private void handleExport(HttpServletRequest request, HttpServletResponse response) 
            throws IOException {
        String type = request.getParameter("type");
        String format = request.getParameter("format");
        String fromDate = request.getParameter("fromDate");
        String toDate = request.getParameter("toDate");
        String status = request.getParameter("status");
        String caseType = request.getParameter("caseType");
        
        if ("pdf".equals(format)) {
            exportPDF(response, type, fromDate, toDate, status, caseType);
        } else if ("excel".equals(format)) {
            exportExcel(response, type, fromDate, toDate, status, caseType);
        } else if ("csv".equals(format)) {
            exportCSV(response, type, fromDate, toDate, status, caseType);
        }
    }
    
    private void exportPDF(HttpServletResponse response, String type, String fromDate, 
                          String toDate, String status, String caseType) throws IOException {
        response.setContentType("application/pdf");
        response.setHeader("Content-Disposition", "attachment; filename=" + type + "_report_" + LocalDate.now().format(DateTimeFormatter.ofPattern("yyyy-MM-dd")) + ".pdf");
        
        // Get actual case data
        List<Case> cases = caseDAO.getAllCases();
        
        // Generate proper PDF content with actual data
        StringBuilder content = new StringBuilder();
        content.append("%PDF-1.4\n");
        
        // PDF Header
        content.append("1 0 obj\n<< /Type /Catalog /Pages 2 0 R >>\nendobj\n");
        content.append("2 0 obj\n<< /Type /Pages /Kids [3 0 R] /Count 1 >>\nendobj\n");
        
        // Page content
        StringBuilder pageContent = new StringBuilder();
        pageContent.append("BT\n");
        pageContent.append("/F1 16 Tf\n");
        pageContent.append("100 750 Td\n");
        pageContent.append("(").append(type.toUpperCase()).append(" REPORT) Tj\n");
        pageContent.append("/F1 12 Tf\n");
        pageContent.append("0 -30 Td\n");
        pageContent.append("(Generated on: ").append(LocalDate.now()).append(") Tj\n");
        
        if (fromDate != null && toDate != null) {
            pageContent.append("0 -20 Td\n");
            pageContent.append("(Date Range: ").append(fromDate).append(" to ").append(toDate).append(") Tj\n");
        }
        
        pageContent.append("0 -40 Td\n");
        pageContent.append("(CASE SUMMARY) Tj\n");
        pageContent.append("/F1 10 Tf\n");
        
        int yPos = 650;
        for (Case c : cases) {
            if (yPos < 100) break; // Prevent overflow
            pageContent.append("0 -25 Td\n");
            pageContent.append("(Case: ").append(c.getCaseNumber() != null ? c.getCaseNumber() : "N/A")
                      .append(" - ").append(c.getTitle() != null ? c.getTitle().substring(0, Math.min(c.getTitle().length(), 40)) : "No Title")
                      .append(") Tj\n");
            pageContent.append("0 -15 Td\n");
            pageContent.append("(Status: ").append(c.getStatus()).append(", Type: ").append(c.getCaseType()).append(") Tj\n");
            yPos -= 40;
        }
        
        pageContent.append("ET\n");
        
        String contentStr = pageContent.toString();
        int contentLength = contentStr.getBytes().length;
        
        content.append("3 0 obj\n<< /Type /Page /Parent 2 0 R /MediaBox [0 0 612 792] /Contents 4 0 R /Resources << /Font << /F1 << /Type /Font /Subtype /Type1 /BaseFont /Helvetica >> >> >> >>\nendobj\n");
        content.append("4 0 obj\n<< /Length ").append(contentLength).append(" >>\nstream\n");
        content.append(contentStr);
        content.append("endstream\nendobj\n");
        
        // Cross-reference table
        content.append("xref\n0 5\n");
        content.append("0000000000 65535 f \n");
        content.append("0000000009 00000 n \n");
        content.append("0000000058 00000 n \n");
        content.append("0000000115 00000 n \n");
        content.append("0000000300 00000 n \n");
        
        content.append("trailer\n<< /Size 5 /Root 1 0 R >>\n");
        content.append("startxref\n").append(400 + contentLength).append("\n%%EOF");
        
        response.getOutputStream().write(content.toString().getBytes());
    }
    
    private void exportExcel(HttpServletResponse response, String type, String fromDate, 
                            String toDate, String status, String caseType) throws IOException {
        response.setContentType("application/vnd.ms-excel");
        response.setHeader("Content-Disposition", "attachment; filename=" + type + "_report_" + LocalDate.now().format(DateTimeFormatter.ofPattern("yyyy-MM-dd")) + ".xls");
        
        List<Case> cases = caseDAO.getAllCases();
        
        PrintWriter out = response.getWriter();
        out.println("Case Number\tTitle\tCase Type\tStatus\tPriority\tPlaintiff\tDefendant\tFiled Date");
        
        for (Case c : cases) {
            out.println(String.format("%s\t%s\t%s\t%s\t%s\t%s\t%s\t%s",
                c.getCaseNumber() != null ? c.getCaseNumber() : "N/A",
                c.getTitle() != null ? c.getTitle() : "N/A",
                c.getCaseType() != null ? c.getCaseType() : "N/A",
                c.getStatus() != null ? c.getStatus() : "N/A",
                c.getPriority() != null ? c.getPriority() : "N/A",
                c.getPlaintiff() != null ? c.getPlaintiff() : "N/A",
                c.getDefendant() != null ? c.getDefendant() : "N/A",
                c.getFilingDate() != null ? c.getFilingDate().toString() : "N/A"
            ));
        }
    }
    
    private void exportCSV(HttpServletResponse response, String type, String fromDate, 
                          String toDate, String status, String caseType) throws IOException {
        response.setContentType("text/csv");
        response.setHeader("Content-Disposition", "attachment; filename=" + type + "_report_" + LocalDate.now().format(DateTimeFormatter.ofPattern("yyyy-MM-dd")) + ".csv");
        
        List<Case> cases = caseDAO.getAllCases();
        
        PrintWriter out = response.getWriter();
        out.println("Case Number,Title,Case Type,Status,Priority,Plaintiff,Defendant,Filed Date");
        
        for (Case c : cases) {
            out.println(String.format("\"%s\",\"%s\",\"%s\",\"%s\",\"%s\",\"%s\",\"%s\",\"%s\"",
                c.getCaseNumber() != null ? c.getCaseNumber() : "N/A",
                c.getTitle() != null ? c.getTitle().replace("\"", "\\\"") : "N/A",
                c.getCaseType() != null ? c.getCaseType() : "N/A",
                c.getStatus() != null ? c.getStatus() : "N/A",
                c.getPriority() != null ? c.getPriority() : "N/A",
                c.getPlaintiff() != null ? c.getPlaintiff() : "N/A",
                c.getDefendant() != null ? c.getDefendant() : "N/A",
                c.getFilingDate() != null ? c.getFilingDate().toString() : "N/A"
            ));
        }
    }
}
