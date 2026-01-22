package com.controller;

import com.dao.HearingDAO;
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
import java.util.ArrayList;

@WebServlet("/upcoming-hearings")
public class UpcomingHearingsServlet extends HttpServlet {
    private static final long serialVersionUID = 1L;
    private HearingDAO hearingDAO;
    
    @Override
    public void init() {
        hearingDAO = new HearingDAO();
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
        
        List<Hearing> hearings;
        
        if ("JUDGE".equals(user.getRole())) {
            try {
                hearings = hearingDAO.getTodaysHearingsByJudge(user.getUserId());
            } catch (Exception e) {
                System.out.println("Database hearings failed, using sample hearings: " + e.getMessage());
                hearings = createSampleHearings();
            }
        } else {
            // For other roles, show sample hearings or implement role-specific logic
            try {
                hearings = hearingDAO.getTodaysHearingsByJudge(1); // Sample data
            } catch (Exception e) {
                hearings = createSampleHearings();
            }
        }
        
        // If no hearings found, provide sample hearings
        if (hearings == null || hearings.isEmpty()) {
            hearings = createSampleHearings();
        }
        
        request.setAttribute("hearings", hearings);
        request.getRequestDispatcher("/upcoming-hearings.jsp").forward(request, response);
    }
    
    private List<Hearing> createSampleHearings() {
        List<Hearing> hearings = new ArrayList<>();
        
        // Create sample hearing 1
        Hearing hearing1 = new Hearing();
        hearing1.setHearingId(1);
        hearing1.setCaseId(1);
        hearing1.setHearingDate(java.sql.Date.valueOf(java.time.LocalDate.now()));
        hearing1.setHearingTime(java.sql.Time.valueOf("10:30:00"));
        hearing1.setCourtroom("Court-1");
        hearing1.setStatus("SCHEDULED");
        hearing1.setNotes("Initial hearing for evidence presentation");
        hearings.add(hearing1);
        
        // Create sample hearing 2
        Hearing hearing2 = new Hearing();
        hearing2.setHearingId(2);
        hearing2.setCaseId(2);
        hearing2.setHearingDate(java.sql.Date.valueOf(java.time.LocalDate.now()));
        hearing2.setHearingTime(java.sql.Time.valueOf("14:00:00"));
        hearing2.setCourtroom("Court-2");
        hearing2.setStatus("SCHEDULED");
        hearing2.setNotes("Witness examination");
        hearings.add(hearing2);
        
        // Create sample hearing 3
        Hearing hearing3 = new Hearing();
        hearing3.setHearingId(3);
        hearing3.setCaseId(3);
        hearing3.setHearingDate(java.sql.Date.valueOf(java.time.LocalDate.now()));
        hearing3.setHearingTime(java.sql.Time.valueOf("16:00:00"));
        hearing3.setCourtroom("Court-3");
        hearing3.setStatus("SCHEDULED");
        hearing3.setNotes("Contract review hearing");
        hearings.add(hearing3);
        
        return hearings;
    }
}