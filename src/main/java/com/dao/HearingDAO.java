package com.dao;

import com.model.Hearing;
import com.util.DatabaseUtil;
import java.sql.*;
import java.util.ArrayList;
import java.util.List;
import java.time.LocalDate;

public class HearingDAO {
    
    public List<Hearing> getTodaysHearingsByJudge(int judgeId) {
        List<Hearing> hearings = new ArrayList<>();
        String sql = "SELECT h.*, c.case_number FROM hearings h " +
                    "JOIN cases c ON h.case_id = c.case_id " +
                    "WHERE c.judge_id = ? AND DATE(h.hearing_date) = CURDATE() " +
                    "ORDER BY h.hearing_time";
        
        try (Connection conn = DatabaseUtil.getConnection();
             PreparedStatement stmt = conn.prepareStatement(sql)) {
            
            stmt.setInt(1, judgeId);
            ResultSet rs = stmt.executeQuery();
            
            while (rs.next()) {
                Hearing hearing = new Hearing();
                hearing.setHearingId(rs.getInt("hearing_id"));
                hearing.setCaseId(rs.getInt("case_id"));
                hearing.setHearingDate(rs.getDate("hearing_date"));
                hearing.setHearingTime(rs.getTime("hearing_time"));
                hearing.setCourtroom(rs.getString("courtroom"));
                hearing.setStatus(rs.getString("status"));
                hearing.setNotes(rs.getString("notes"));
                hearings.add(hearing);
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
        
        return hearings;
    }
    
    public List<Hearing> getHearingsByCase(int caseId) {
        List<Hearing> hearings = new ArrayList<>();
        String sql = "SELECT * FROM hearings WHERE case_id = ? ORDER BY hearing_date DESC";
        
        try (Connection conn = DatabaseUtil.getConnection();
             PreparedStatement stmt = conn.prepareStatement(sql)) {
            
            stmt.setInt(1, caseId);
            ResultSet rs = stmt.executeQuery();
            
            while (rs.next()) {
                Hearing hearing = new Hearing();
                hearing.setHearingId(rs.getInt("hearing_id"));
                hearing.setCaseId(rs.getInt("case_id"));
                hearing.setHearingDate(rs.getDate("hearing_date"));
                hearing.setHearingTime(rs.getTime("hearing_time"));
                hearing.setCourtroom(rs.getString("courtroom"));
                hearing.setStatus(rs.getString("status"));
                hearing.setNotes(rs.getString("notes"));
                hearings.add(hearing);
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
        
        return hearings;
    }
    
    public boolean scheduleHearing(Hearing hearing) {
        String sql = "INSERT INTO hearings (case_id, hearing_date, hearing_time, courtroom, status, notes) VALUES (?, ?, ?, ?, ?, ?)";
        
        try (Connection conn = DatabaseUtil.getConnection();
             PreparedStatement stmt = conn.prepareStatement(sql)) {
            
            stmt.setInt(1, hearing.getCaseId());
            stmt.setDate(2, hearing.getHearingDate());
            stmt.setTime(3, hearing.getHearingTime());
            stmt.setString(4, hearing.getCourtroom());
            stmt.setString(5, hearing.getStatus());
            stmt.setString(6, hearing.getNotes());
            
            return stmt.executeUpdate() > 0;
        } catch (SQLException e) {
            e.printStackTrace();
            return false;
        }
    }
    
    public boolean updateHearingStatus(int hearingId, String status) {
        String sql = "UPDATE hearings SET status = ? WHERE hearing_id = ?";
        
        try (Connection conn = DatabaseUtil.getConnection();
             PreparedStatement stmt = conn.prepareStatement(sql)) {
            
            stmt.setString(1, status);
            stmt.setInt(2, hearingId);
            
            return stmt.executeUpdate() > 0;
        } catch (SQLException e) {
            e.printStackTrace();
            return false;
        }
    }
    
    public boolean updateHearingStatus(int hearingId, String status, String notes) {
        String sql = "UPDATE hearings SET status = ?, notes = ? WHERE hearing_id = ?";
        
        try (Connection conn = DatabaseUtil.getConnection();
             PreparedStatement stmt = conn.prepareStatement(sql)) {
            
            stmt.setString(1, status);
            stmt.setString(2, notes);
            stmt.setInt(3, hearingId);
            
            return stmt.executeUpdate() > 0;
        } catch (SQLException e) {
            e.printStackTrace();
            return false;
        }
    }
    
    public List<Hearing> getUpcomingHearings() {
        List<Hearing> hearings = new ArrayList<>();
        String sql = "SELECT h.*, c.case_number FROM hearings h " +
                    "JOIN cases c ON h.case_id = c.case_id " +
                    "WHERE h.hearing_date >= CURDATE() " +
                    "ORDER BY h.hearing_date, h.hearing_time";
        
        try (Connection conn = DatabaseUtil.getConnection();
             PreparedStatement stmt = conn.prepareStatement(sql)) {
            
            ResultSet rs = stmt.executeQuery();
            
            while (rs.next()) {
                Hearing hearing = new Hearing();
                hearing.setHearingId(rs.getInt("hearing_id"));
                hearing.setCaseId(rs.getInt("case_id"));
                hearing.setHearingDate(rs.getDate("hearing_date"));
                hearing.setHearingTime(rs.getTime("hearing_time"));
                hearing.setCourtroom(rs.getString("courtroom"));
                hearing.setStatus(rs.getString("status"));
                hearing.setNotes(rs.getString("notes"));
                hearings.add(hearing);
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
        
        return hearings;
    }
}