package com.controller;

import com.dao.ActivityLogDAO;
import com.dao.CaseDAO;
import com.dao.HearingDAO;
import com.model.ActivityLog;
import com.model.Case;
import com.model.Hearing;
import com.model.User;

import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import javax.servlet.http.HttpSession;
import java.io.IOException;
import java.sql.Date;
import java.sql.Time;
import java.util.List;

@WebServlet("/hearing/*")
public class HearingServlet extends HttpServlet {
    private static final long serialVersionUID = 1L;
    private HearingDAO hearingDAO;
    private CaseDAO caseDAO;
    private ActivityLogDAO activityLogDAO;
    
    @Override
    public void init() {
        hearingDAO = new HearingDAO();
        caseDAO = new CaseDAO();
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
        
        String pathInfo = request.getPathInfo();
        
        if (pathInfo == null || pathInfo.equals("/")) {
            listUpcomingHearings(request, response);
        } else if (pathInfo.startsWith("/schedule/")) {
            showScheduleForm(request, response);
        } else if (pathInfo.startsWith("/case/")) {
            listHearingsByCase(request, response);
        }
    }
    
    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response) 
            throws ServletException, IOException {
        HttpSession session = request.getSession();
        User user = (User) session.getAttribute("user");
        
        if (user == null || (!"JUDGE".equals(user.getRole()) && !"CLERK".equals(user.getRole()))) {
            response.sendRedirect(request.getContextPath() + "/login.jsp");
            return;
        }
        
        String action = request.getParameter("action");
        
        if ("schedule".equals(action)) {
            scheduleHearing(request, response, user);
        } else if ("update".equals(action)) {
            updateHearing(request, response, user);
        }
    }
    
    private void scheduleHearing(HttpServletRequest request, HttpServletResponse response, User user) 
            throws IOException {
        try {
            int caseId = Integer.parseInt(request.getParameter("caseId"));
            Date hearingDate = Date.valueOf(request.getParameter("hearingDate"));
            Time hearingTime = Time.valueOf(request.getParameter("hearingTime") + ":00");
            String courtroom = request.getParameter("courtroom");
            String notes = request.getParameter("notes");
            
            Hearing hearing = new Hearing();
            hearing.setCaseId(caseId);
            hearing.setHearingDate(hearingDate);
            hearing.setHearingTime(hearingTime);
            hearing.setCourtroom(courtroom);
            hearing.setStatus("SCHEDULED");
            hearing.setNotes(notes);
            
            if (hearingDAO.scheduleHearing(hearing)) {
                activityLogDAO.logActivity(new ActivityLog(user.getUserId(), user.getUsername(), 
                    "HEARING_SCHEDULED", "Scheduled hearing for case ID: " + caseId + " on " + hearingDate));
                response.sendRedirect("case/view/" + caseId + "?success=hearing_scheduled");
            } else {
                response.sendRedirect("hearing/schedule/" + caseId + "?error=schedule_failed");
            }
        } catch (Exception e) {
            e.printStackTrace();
            response.sendRedirect("case/?error=invalid_data");
        }
    }
    
    private void updateHearing(HttpServletRequest request, HttpServletResponse response, User user) 
            throws IOException {
        try {
            int hearingId = Integer.parseInt(request.getParameter("hearingId"));
            int caseId = Integer.parseInt(request.getParameter("caseId"));
            String status = request.getParameter("status");
            String notes = request.getParameter("notes");
            
            if (hearingDAO.updateHearingStatus(hearingId, status, notes)) {
                activityLogDAO.logActivity(new ActivityLog(user.getUserId(), user.getUsername(), 
                    "HEARING_UPDATED", "Updated hearing ID: " + hearingId + " to status: " + status));
                response.sendRedirect("case/view/" + caseId + "?success=hearing_updated");
            } else {
                response.sendRedirect("case/view/" + caseId + "?error=update_failed");
            }
        } catch (Exception e) {
            response.sendRedirect("case/?error=invalid_data");
        }
    }
    
    private void showScheduleForm(HttpServletRequest request, HttpServletResponse response) 
            throws ServletException, IOException {
        String pathInfo = request.getPathInfo();
        int caseId = Integer.parseInt(pathInfo.substring("/schedule/".length()));
        
        Case caseObj = caseDAO.getCaseById(caseId);
        request.setAttribute("case", caseObj);
        request.getRequestDispatcher("/schedule-hearing.jsp").forward(request, response);
    }
    
    private void listHearingsByCase(HttpServletRequest request, HttpServletResponse response) 
            throws ServletException, IOException {
        String pathInfo = request.getPathInfo();
        int caseId = Integer.parseInt(pathInfo.substring("/case/".length()));
        
        List<Hearing> hearings = hearingDAO.getHearingsByCase(caseId);
        request.setAttribute("hearings", hearings);
        request.setAttribute("caseId", caseId);
        request.getRequestDispatcher("/hearing-list.jsp").forward(request, response);
    }
    
    private void listUpcomingHearings(HttpServletRequest request, HttpServletResponse response) 
            throws ServletException, IOException {
        List<Hearing> hearings = hearingDAO.getUpcomingHearings();
        request.setAttribute("hearings", hearings);
        request.getRequestDispatcher("/upcoming-hearings.jsp").forward(request, response);
    }
}
