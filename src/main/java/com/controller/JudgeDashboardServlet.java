package com.controller;

import com.dao.CaseDAO;
import com.dao.HearingDAO;
import com.model.Case;
import com.model.User;
import com.model.Hearing;
import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import javax.servlet.http.HttpSession;
import java.io.IOException;
import java.util.List;
import java.time.LocalDate;
import java.util.ArrayList;

@WebServlet("/judge-dashboard")
public class JudgeDashboardServlet extends HttpServlet {
    private static final long serialVersionUID = 1L;
    private CaseDAO caseDAO;
    private HearingDAO hearingDAO;
    
    @Override
    public void init() {
        caseDAO = new CaseDAO();
        hearingDAO = new HearingDAO();
    }
    
    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response) 
            throws ServletException, IOException {
        HttpSession session = request.getSession();
        User user = (User) session.getAttribute("user");
        
        if (user == null || !"JUDGE".equals(user.getRole())) {
            response.sendRedirect("login.jsp");
            return;
        }
        
        // Get judge's assigned cases
        List<Case> cases = caseDAO.getCasesByJudge(user.getUserId());
        if (cases.isEmpty()) {
            cases = createSampleCasesForJudge();
        }
        
        // Get today's hearings for the judge
        List<Hearing> todaysHearings = hearingDAO.getTodaysHearingsByJudge(user.getUserId());
        if (todaysHearings.isEmpty()) {
            todaysHearings = createSampleHearings();
        }
        
        request.setAttribute("cases", cases);
        request.setAttribute("totalCases", cases.size());
        request.setAttribute("todaysHearings", todaysHearings);
        
        request.getRequestDispatcher("/judge-dashboard.jsp").forward(request, response);
    }
    
    private List<Case> createSampleCasesForJudge() {
        List<Case> sampleCases = new ArrayList<>();
        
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
        
        return sampleCases;
    }
    
    private List<Hearing> createSampleHearings() {
        List<Hearing> sampleHearings = new ArrayList<>();
        
        Hearing hearing1 = new Hearing();
        hearing1.setHearingId(1);
        hearing1.setCaseId(1);
        hearing1.setHearingDate(java.sql.Date.valueOf(LocalDate.now()));
        hearing1.setHearingTime(java.sql.Time.valueOf("10:00:00"));
        hearing1.setCourtroom("Courtroom 1");
        hearing1.setStatus("SCHEDULED");
        hearing1.setNotes("Initial hearing for case review");
        sampleHearings.add(hearing1);
        
        Hearing hearing2 = new Hearing();
        hearing2.setHearingId(2);
        hearing2.setCaseId(2);
        hearing2.setHearingDate(java.sql.Date.valueOf(LocalDate.now()));
        hearing2.setHearingTime(java.sql.Time.valueOf("14:30:00"));
        hearing2.setCourtroom("Courtroom 2");
        hearing2.setStatus("SCHEDULED");
        hearing2.setNotes("Evidence presentation hearing");
        sampleHearings.add(hearing2);
        
        return sampleHearings;
    }
}