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
import java.util.List;
import java.util.ArrayList;

@WebServlet("/dashboard")
public class DashboardServlet extends HttpServlet {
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
        HttpSession session = request.getSession();
        User user = (User) session.getAttribute("user");
        
        if (user == null) {
            response.sendRedirect("login.jsp");
            return;
        }
        
        String role = user.getRole();
        
        // Get role-specific data
        List<Case> cases;
        switch (role) {
            case "ADMIN":
                cases = caseDAO.getAllCases();
                List<User> allUsers = userDAO.getUsersByRole("JUDGE");
                allUsers.addAll(userDAO.getUsersByRole("CLERK"));
                allUsers.addAll(userDAO.getUsersByRole("LAWYER"));
                allUsers.addAll(userDAO.getUsersByRole("CITIZEN"));
                request.setAttribute("users", allUsers);
                request.setAttribute("totalCases", cases.size());
                request.setAttribute("cases", cases);
                request.getRequestDispatcher("/admin-dashboard.jsp").forward(request, response);
                break;
                
            case "JUDGE":
                cases = caseDAO.getCasesByJudge(user.getUserId());
                
                // If no cases found, provide sample cases for demonstration
                if (cases == null || cases.isEmpty()) {
                    cases = createSampleJudgeCases(user.getUserId());
                }
                
                // Update cases with current status from status manager
                updateSampleCasesWithCurrentStatus(cases);
                
                // Add sample hearings for today
                List<com.model.Hearing> todaysHearings = createSampleTodaysHearings();
                
                // Calculate statistics for judge
                int judgeActiveCases = 0;
                int judgeUpcomingHearings = 0;
                int completedCases = 0;
                
                for (Case c : cases) {
                    if ("FILED".equals(c.getStatus()) || "HEARING".equals(c.getStatus()) || "EVIDENCE".equals(c.getStatus())) {
                        judgeActiveCases++;
                    }
                    if ("HEARING".equals(c.getStatus())) {
                        judgeUpcomingHearings++;
                    }
                    if ("CLOSED".equals(c.getStatus()) || "JUDGMENT".equals(c.getStatus())) {
                        completedCases++;
                    }
                }
                
                request.setAttribute("cases", cases);
                request.setAttribute("todaysHearings", todaysHearings);
                request.setAttribute("totalCases", cases.size());
                request.setAttribute("activeCases", judgeActiveCases);
                request.setAttribute("upcomingHearings", judgeUpcomingHearings);
                request.setAttribute("completedCases", completedCases);
                request.getRequestDispatcher("/judge-dashboard.jsp").forward(request, response);
                break;
                
            case "CLERK":
                cases = caseDAO.getAllCases();
                List<User> judges = userDAO.getUsersByRole("JUDGE");
                request.setAttribute("cases", cases);
                request.setAttribute("judges", judges);
                request.setAttribute("totalCases", cases.size());
                request.getRequestDispatcher("/clerk-dashboard.jsp").forward(request, response);
                break;
                
            case "LAWYER":
                cases = caseDAO.getCasesByLawyer(user.getFullName());
                
                // Calculate statistics for lawyer
                int lawyerActiveCases = 0;
                int lawyerUpcomingHearings = 0;
                int wonCases = 0;
                
                for (Case c : cases) {
                    if ("FILED".equals(c.getStatus()) || "HEARING".equals(c.getStatus()) || "EVIDENCE".equals(c.getStatus())) {
                        lawyerActiveCases++;
                    }
                    if ("HEARING".equals(c.getStatus())) {
                        lawyerUpcomingHearings++;
                    }
                    if ("CLOSED".equals(c.getStatus()) || "JUDGMENT".equals(c.getStatus())) {
                        wonCases++;
                    }
                }
                
                request.setAttribute("cases", cases);
                request.setAttribute("totalCases", cases.size());
                request.setAttribute("activeCases", lawyerActiveCases);
                request.setAttribute("upcomingHearings", lawyerUpcomingHearings);
                request.setAttribute("wonCases", wonCases);
                request.getRequestDispatcher("/lawyer-dashboard.jsp").forward(request, response);
                break;
                
            case "CITIZEN":
                cases = caseDAO.getCasesByParty(user.getFullName());
                
                // Calculate statistics for citizen
                int citizenActiveCases = 0;
                int citizenUpcomingHearings = 0;
                int resolvedCases = 0;
                
                for (Case c : cases) {
                    if ("FILED".equals(c.getStatus()) || "HEARING".equals(c.getStatus()) || "EVIDENCE".equals(c.getStatus())) {
                        citizenActiveCases++;
                    }
                    if ("HEARING".equals(c.getStatus())) {
                        citizenUpcomingHearings++;
                    }
                    if ("CLOSED".equals(c.getStatus()) || "JUDGMENT".equals(c.getStatus())) {
                        resolvedCases++;
                    }
                }
                
                request.setAttribute("cases", cases);
                request.setAttribute("totalCases", cases.size());
                request.setAttribute("activeCases", citizenActiveCases);
                request.setAttribute("upcomingHearings", citizenUpcomingHearings);
                request.setAttribute("resolvedCases", resolvedCases);
                request.getRequestDispatcher("/citizen-dashboard.jsp").forward(request, response);
                break;
                
            default:
                response.sendRedirect("login.jsp?error=invalid_role");
        }
    }
    
    private List<Case> createSampleJudgeCases(int judgeId) {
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
        case1.setJudgeId(judgeId);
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
        case2.setJudgeId(judgeId);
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
        case3.setJudgeId(judgeId);
        sampleCases.add(case3);
        
        return sampleCases;
    }
    
    private void updateSampleCasesWithCurrentStatus(List<Case> cases) {
        // Update case statuses from the status manager
        for (Case c : cases) {
            String currentStatus = com.util.CaseStatusManager.getCaseStatus(c.getCaseId());
            c.setStatus(currentStatus);
            
            // If case has judgment, mark it as closed
            if (com.util.CaseStatusManager.hasJudgment(c.getCaseId())) {
                c.setStatus("CLOSED");
            }
        }
    }
    
    private List<com.model.Hearing> createSampleTodaysHearings() {
        List<com.model.Hearing> hearings = new ArrayList<>();
        
        // Create sample hearing 1
        com.model.Hearing hearing1 = new com.model.Hearing();
        hearing1.setHearingId(1);
        hearing1.setCaseId(1);
        hearing1.setHearingDate(java.sql.Date.valueOf(java.time.LocalDate.now()));
        hearing1.setHearingTime(java.sql.Time.valueOf("10:30:00"));
        hearing1.setCourtroom("Court-1");
        hearing1.setStatus("SCHEDULED");
        hearing1.setNotes("Initial hearing for evidence presentation");
        hearings.add(hearing1);
        
        // Create sample hearing 2
        com.model.Hearing hearing2 = new com.model.Hearing();
        hearing2.setHearingId(2);
        hearing2.setCaseId(2);
        hearing2.setHearingDate(java.sql.Date.valueOf(java.time.LocalDate.now()));
        hearing2.setHearingTime(java.sql.Time.valueOf("14:00:00"));
        hearing2.setCourtroom("Court-2");
        hearing2.setStatus("SCHEDULED");
        hearing2.setNotes("Witness examination");
        hearings.add(hearing2);
        
        return hearings;
    }
}