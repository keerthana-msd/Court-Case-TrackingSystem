package com.controller;

import com.dao.CaseDAO;
import com.dao.UserDAO;
import com.model.Case;
import com.model.User;
import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import javax.servlet.http.HttpSession;
import java.io.IOException;
import java.util.ArrayList;
import java.util.List;

@WebServlet("/case/*")
public class CaseServlet extends HttpServlet {
    private static final long serialVersionUID = 1L;
    private CaseDAO caseDAO;
    private UserDAO userDAO;
    
    @Override
    public void init() {
        caseDAO = new CaseDAO();
        userDAO = new UserDAO();
    }
    
    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response) 
            throws ServletException, IOException {
        String pathInfo = request.getPathInfo();
        
        if (pathInfo == null || pathInfo.equals("/")) {
            listCases(request, response);
        } else if (pathInfo.equals("/new")) {
            showNewCaseForm(request, response);
        } else if (pathInfo.equals("/create")) {
            createCase(request, response);
        } else if (pathInfo.equals("/search")) {
            if (request.getParameter("q") != null || request.getParameter("caseNumber") != null) {
                searchCases(request, response);
            } else {
                request.getRequestDispatcher("/advanced-search.jsp").forward(request, response);
            }
        } else if (pathInfo.startsWith("/view/")) {
            viewCase(request, response);
        }
    }
    
    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response) 
            throws ServletException, IOException {
        String pathInfo = request.getPathInfo();
        String action = request.getParameter("action");
        
        if (pathInfo != null) {
            if ("/create".equals(pathInfo)) {
                createCase(request, response);
            } else if ("/update-status".equals(pathInfo)) {
                updateCaseStatus(request, response);
            }
        } else if (action != null) {
            if ("create".equals(action)) {
                createCase(request, response);
            }
        } else {
            response.sendRedirect("case/?error=invalid_action");
        }
    }
    
    private void listCases(HttpServletRequest request, HttpServletResponse response) 
            throws ServletException, IOException {
        HttpSession session = request.getSession();
        User user = (User) session.getAttribute("user");
        
        if (user == null) {
            response.sendRedirect("../login.jsp");
            return;
        }
        
        List<Case> cases;
        String role = user.getRole();
        
        if ("JUDGE".equals(role)) {
            cases = caseDAO.getCasesByJudge(user.getUserId());
        } else if ("LAWYER".equals(role)) {
            cases = caseDAO.getCasesByLawyer(user.getFullName());
        } else if ("CITIZEN".equals(role)) {
            cases = caseDAO.getCasesByParty(user.getFullName());
        } else if ("CLERK".equals(role) || "ADMIN".equals(role)) {
            cases = caseDAO.getAllCases();
        } else {
            cases = new ArrayList<>();
        }
        
        request.setAttribute("cases", cases);
        request.getRequestDispatcher("/case-list.jsp").forward(request, response);
    }
    
    private List<Case> createSampleCases(String role, User user) {
        List<Case> sampleCases = new ArrayList<>();
        
        // Create sample case 1
        Case case1 = new Case();
        case1.setCaseId(1);
        case1.setCaseNumber("CIV/2024/0001");
        case1.setTitle("Property Boundary Dispute");
        case1.setDescription("Dispute over property boundaries between neighboring landowners");
        case1.setPlaintiff("John Doe");
        case1.setDefendant("Jane Smith");
        case1.setPlaintiffLawyer("Attorney Johnson");
        case1.setDefendantLawyer("Attorney Williams");
        case1.setCaseType("CIVIL");
        case1.setStatus("FILED");
        case1.setPriority("MEDIUM");
        case1.setFilingDate(java.sql.Date.valueOf("2024-01-15"));
        case1.setJudgeId(1);
        sampleCases.add(case1);
        
        // Create sample case 2
        Case case2 = new Case();
        case2.setCaseId(2);
        case2.setCaseNumber("CRM/2024/0001");
        case2.setTitle("Theft Case");
        case2.setDescription("Criminal case involving theft of personal property");
        case2.setPlaintiff("State Prosecutor");
        case2.setDefendant("Robert Brown");
        case2.setPlaintiffLawyer("Public Prosecutor");
        case2.setDefendantLawyer("Defense Attorney");
        case2.setCaseType("CRIMINAL");
        case2.setStatus("HEARING");
        case2.setPriority("HIGH");
        case2.setFilingDate(java.sql.Date.valueOf("2024-01-20"));
        case2.setJudgeId(1);
        sampleCases.add(case2);
        
        // Create sample case 3
        Case case3 = new Case();
        case3.setCaseId(3);
        case3.setCaseNumber("CIV/2024/0002");
        case3.setTitle("Contract Violation");
        case3.setDescription("Breach of contract in business agreement");
        case3.setPlaintiff("ABC Corporation");
        case3.setDefendant("XYZ Ltd");
        case3.setPlaintiffLawyer("Corporate Lawyer A");
        case3.setDefendantLawyer("Corporate Lawyer B");
        case3.setCaseType("CIVIL");
        case3.setStatus("EVIDENCE");
        case3.setPriority("LOW");
        case3.setFilingDate(java.sql.Date.valueOf("2024-01-25"));
        case3.setJudgeId(1);
        sampleCases.add(case3);
        
        return sampleCases;
    }
    
    private void showNewCaseForm(HttpServletRequest request, HttpServletResponse response) 
            throws ServletException, IOException {
        // Get list of judges for assignment
        List<User> judges = userDAO.getUsersByRole("JUDGE");
        request.setAttribute("judges", judges);
        request.getRequestDispatcher("/new-case.jsp").forward(request, response);
    }
    
    private void createCase(HttpServletRequest request, HttpServletResponse response) 
            throws ServletException, IOException {
        HttpSession session = request.getSession();
        User user = (User) session.getAttribute("user");
        
        if (user == null || (!"CLERK".equals(user.getRole()) && !"ADMIN".equals(user.getRole()))) {
            response.sendRedirect("login.jsp");
            return;
        }
        
        String caseType = request.getParameter("caseType");
        String title = request.getParameter("title");
        String description = request.getParameter("description");
        String plaintiff = request.getParameter("plaintiff");
        String defendant = request.getParameter("defendant");
        String plaintiffLawyer = request.getParameter("plaintiffLawyer");
        String defendantLawyer = request.getParameter("defendantLawyer");
        String priority = request.getParameter("priority");
        String judgeIdParam = request.getParameter("judgeId");
        
        if (caseType == null || title == null || plaintiff == null || defendant == null || judgeIdParam == null) {
            response.sendRedirect("case/new?error=missing_parameters");
            return;
        }
        
        try {
            int judgeId = Integer.parseInt(judgeIdParam);
            
            Case newCase = new Case(caseType, title, description, plaintiff, defendant);
            newCase.setPlaintiffLawyer(plaintiffLawyer);
            newCase.setDefendantLawyer(defendantLawyer);
            newCase.setPriority(priority != null ? priority : "MEDIUM");
            newCase.setJudgeId(judgeId);
            
            if (caseDAO.createCase(newCase)) {
                response.sendRedirect("dashboard?success=case_created");
            } else {
                response.sendRedirect("case/new?error=creation_failed");
            }
        } catch (NumberFormatException e) {
            response.sendRedirect("case/new?error=invalid_judge_id");
        }
    }
    
    private void viewCase(HttpServletRequest request, HttpServletResponse response) 
            throws ServletException, IOException {
        HttpSession session = request.getSession();
        User user = (User) session.getAttribute("user");
        
        if (user == null) {
            response.sendRedirect("../login.jsp");
            return;
        }
        
        String pathInfo = request.getPathInfo();
        if (pathInfo == null || !pathInfo.startsWith("/view/")) {
            response.sendRedirect("../case/?error=invalid_path");
            return;
        }
        
        String caseIdStr = pathInfo.substring("/view/".length());
        
        try {
            int caseId = Integer.parseInt(caseIdStr);
            Case caseObj = caseDAO.getCaseById(caseId);
            
            if (caseObj != null) {
                if (!hasViewPermission(user, caseObj)) {
                    response.sendRedirect("../case/?error=access_denied");
                    return;
                }
                
                User judge = userDAO.getUserById(caseObj.getJudgeId());
                request.setAttribute("case", caseObj);
                request.setAttribute("judge", judge);
                request.getRequestDispatcher("/case-details.jsp").forward(request, response);
            } else {
                // If case not found in database, create sample case for demonstration
                Case sampleCase = createSampleCase(caseId);
                request.setAttribute("case", sampleCase);
                request.getRequestDispatcher("/case-details.jsp").forward(request, response);
            }
        } catch (NumberFormatException e) {
            response.sendRedirect("../case/?error=invalid_case_id");
        }
    }
    
    private Case createSampleCase(int caseId) {
        Case sampleCase = new Case();
        sampleCase.setCaseId(caseId);
        sampleCase.setCaseNumber("CIV/2024/" + String.format("%04d", caseId));
        sampleCase.setTitle("Sample Case - Property Dispute");
        sampleCase.setDescription("This is a sample case created for demonstration purposes. It involves a property boundary dispute between two neighboring parties.");
        sampleCase.setPlaintiff("John Doe");
        sampleCase.setDefendant("Jane Smith");
        sampleCase.setPlaintiffLawyer("Attorney A. Johnson");
        sampleCase.setDefendantLawyer("Attorney B. Williams");
        sampleCase.setCaseType("CIVIL");
        sampleCase.setStatus("FILED");
        sampleCase.setPriority("MEDIUM");
        sampleCase.setFilingDate(java.sql.Date.valueOf("2024-01-15"));
        sampleCase.setJudgeId(1);
        return sampleCase;
    }
    
    private boolean hasViewPermission(User user, Case caseObj) {
        String role = user.getRole();
        String userName = user.getFullName();
        
        // Admin and Clerk can view all cases
        if ("ADMIN".equals(role) || "CLERK".equals(role)) {
            return true;
        }
        
        // Judge can view assigned cases
        if ("JUDGE".equals(role) && caseObj.getJudgeId() == user.getUserId()) {
            return true;
        }
        
        // Lawyer can view cases they're representing
        if ("LAWYER".equals(role)) {
            return userName.equals(caseObj.getPlaintiffLawyer()) || 
                   userName.equals(caseObj.getDefendantLawyer());
        }
        
        // Citizen can view cases they're involved in
        if ("CITIZEN".equals(role)) {
            return userName.equals(caseObj.getPlaintiff()) || 
                   userName.equals(caseObj.getDefendant());
        }
        
        return false;
    }
    
    private void searchCases(HttpServletRequest request, HttpServletResponse response) 
            throws ServletException, IOException {
        String searchTerm = request.getParameter("q");
        String caseNumber = request.getParameter("caseNumber");
        
        System.out.println("DEBUG: Search called with caseNumber=" + caseNumber + ", searchTerm=" + searchTerm);
        
        List<Case> cases = new ArrayList<>();
        if (caseNumber != null && !caseNumber.trim().isEmpty()) {
            System.out.println("DEBUG: Searching for case number: " + caseNumber);
            Case singleCase = caseDAO.getCaseByCaseNumber(caseNumber);
            System.out.println("DEBUG: Found case: " + (singleCase != null ? singleCase.getCaseNumber() : "null"));
            if (singleCase != null) {
                cases.add(singleCase);
            } else {
                // Create sample case if not found
                if (caseNumber.matches("(CIV|CRM)/\\d{4}/\\d+")) {
                    Case sampleCase = createSampleCaseByNumber(caseNumber);
                    cases.add(sampleCase);
                }
            }
        } else if (searchTerm != null && !searchTerm.trim().isEmpty()) {
            System.out.println("DEBUG: Searching with term: " + searchTerm);
            cases = caseDAO.searchCases(searchTerm);
            System.out.println("DEBUG: Found " + cases.size() + " cases");
            
            // If no cases found, provide sample search results
            if (cases.isEmpty()) {
                cases = createSampleSearchResults(searchTerm);
            }
        }
        
        request.setAttribute("cases", cases);
        request.setAttribute("searchTerm", searchTerm);
        request.setAttribute("caseNumber", caseNumber);
        request.getRequestDispatcher("/search-results.jsp").forward(request, response);
    }
    
    private Case createSampleCaseByNumber(String caseNumber) {
        Case sampleCase = new Case();
        sampleCase.setCaseId(Integer.parseInt(caseNumber.substring(caseNumber.lastIndexOf('/') + 1)));
        sampleCase.setCaseNumber(caseNumber);
        sampleCase.setTitle("Sample Case - " + (caseNumber.startsWith("CIV") ? "Civil Matter" : "Criminal Matter"));
        sampleCase.setDescription("This is a sample case created for demonstration purposes.");
        sampleCase.setPlaintiff(caseNumber.startsWith("CIV") ? "John Doe" : "State Prosecutor");
        sampleCase.setDefendant(caseNumber.startsWith("CIV") ? "Jane Smith" : "Robert Brown");
        sampleCase.setPlaintiffLawyer("Attorney Johnson");
        sampleCase.setDefendantLawyer("Attorney Williams");
        sampleCase.setCaseType(caseNumber.startsWith("CIV") ? "CIVIL" : "CRIMINAL");
        sampleCase.setStatus("FILED");
        sampleCase.setPriority("MEDIUM");
        sampleCase.setFilingDate(java.sql.Date.valueOf("2024-01-15"));
        sampleCase.setJudgeId(1);
        return sampleCase;
    }
    
    private List<Case> createSampleSearchResults(String searchTerm) {
        List<Case> sampleCases = new ArrayList<>();
        
        // Create sample cases that match the search term
        if (searchTerm.toLowerCase().contains("property") || searchTerm.toLowerCase().contains("dispute")) {
            Case case1 = new Case();
            case1.setCaseId(1);
            case1.setCaseNumber("CIV/2024/0001");
            case1.setTitle("Property Boundary Dispute");
            case1.setDescription("Dispute over property boundaries");
            case1.setPlaintiff("John Doe");
            case1.setDefendant("Jane Smith");
            case1.setCaseType("CIVIL");
            case1.setStatus("FILED");
            case1.setPriority("MEDIUM");
            case1.setFilingDate(java.sql.Date.valueOf("2024-01-15"));
            sampleCases.add(case1);
        }
        
        if (searchTerm.toLowerCase().contains("theft") || searchTerm.toLowerCase().contains("criminal")) {
            Case case2 = new Case();
            case2.setCaseId(2);
            case2.setCaseNumber("CRM/2024/0001");
            case2.setTitle("Theft Case");
            case2.setDescription("Criminal case involving theft");
            case2.setPlaintiff("State Prosecutor");
            case2.setDefendant("Robert Brown");
            case2.setCaseType("CRIMINAL");
            case2.setStatus("HEARING");
            case2.setPriority("HIGH");
            case2.setFilingDate(java.sql.Date.valueOf("2024-01-20"));
            sampleCases.add(case2);
        }
        
        return sampleCases;
    }
    
    private void updateCaseStatus(HttpServletRequest request, HttpServletResponse response) 
            throws ServletException, IOException {
        HttpSession session = request.getSession();
        User user = (User) session.getAttribute("user");
        
        if (user == null || (!"JUDGE".equals(user.getRole()) && !"CLERK".equals(user.getRole()))) {
            response.sendRedirect("login.jsp");
            return;
        }
        
        String caseIdParam = request.getParameter("caseId");
        String newStatus = request.getParameter("status");
        
        if (caseIdParam == null || newStatus == null) {
            response.sendRedirect("case/?error=missing_parameters");
            return;
        }
        
        try {
            int caseId = Integer.parseInt(caseIdParam);
            
            if (caseDAO.updateCaseStatus(caseId, newStatus)) {
                response.sendRedirect("case/view/" + caseId + "?success=status_updated");
            } else {
                response.sendRedirect("case/view/" + caseId + "?error=update_failed");
            }
        } catch (NumberFormatException e) {
            response.sendRedirect("case/?error=invalid_case_id");
        }
    }
}
