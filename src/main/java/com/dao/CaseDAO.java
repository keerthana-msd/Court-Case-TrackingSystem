package com.dao;

import com.model.Case;
import com.util.DatabaseUtil;
import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.sql.Statement;
import java.util.ArrayList;
import java.util.List;
import java.util.logging.Level;
import java.util.logging.Logger;

public class CaseDAO {
    private static final Logger LOGGER = Logger.getLogger(CaseDAO.class.getName());
    
    public boolean createCase(Case caseObj) {
        String sql = "INSERT INTO cases (case_number, case_type, title, description, plaintiff, defendant, " +
                    "plaintiff_lawyer, defendant_lawyer, judge_id, status, priority, filing_date) " +
                    "VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?)";
        try (Connection conn = DatabaseUtil.getConnection();
             PreparedStatement stmt = conn.prepareStatement(sql, Statement.RETURN_GENERATED_KEYS)) {
            
            stmt.setString(1, generateCaseNumber(caseObj.getCaseType()));
            stmt.setString(2, caseObj.getCaseType());
            stmt.setString(3, caseObj.getTitle());
            stmt.setString(4, caseObj.getDescription());
            stmt.setString(5, caseObj.getPlaintiff());
            stmt.setString(6, caseObj.getDefendant());
            stmt.setString(7, caseObj.getPlaintiffLawyer());
            stmt.setString(8, caseObj.getDefendantLawyer());
            stmt.setInt(9, caseObj.getJudgeId());
            stmt.setString(10, caseObj.getStatus());
            stmt.setString(11, caseObj.getPriority());
            stmt.setDate(12, caseObj.getFilingDate());
            
            int result = stmt.executeUpdate();
            if (result > 0) {
                try (ResultSet rs = stmt.getGeneratedKeys()) {
                    if (rs.next()) {
                        caseObj.setCaseId(rs.getInt(1));
                    }
                }
                return true;
            }
        } catch (SQLException e) {
            LOGGER.log(Level.SEVERE, "Error creating case", e);
        }
        return false;
    }
    
    public Case getCaseById(int caseId) {
        String sql = "SELECT * FROM cases WHERE case_id = ?";
        try (Connection conn = DatabaseUtil.getConnection();
             PreparedStatement stmt = conn.prepareStatement(sql)) {
            
            stmt.setInt(1, caseId);
            
            try (ResultSet rs = stmt.executeQuery()) {
                if (rs.next()) {
                    return mapResultSetToCase(rs);
                }
            }
        } catch (SQLException e) {
            LOGGER.log(Level.SEVERE, "Error getting case by ID: " + caseId, e);
        }
        return null;
    }
    
    public Case getCaseByCaseNumber(String caseNumber) {
        String sql = "SELECT * FROM cases WHERE case_number = ?";
        try (Connection conn = DatabaseUtil.getConnection();
             PreparedStatement stmt = conn.prepareStatement(sql)) {
            
            stmt.setString(1, caseNumber);
            
            try (ResultSet rs = stmt.executeQuery()) {
                if (rs.next()) {
                    return mapResultSetToCase(rs);
                }
            }
        } catch (SQLException e) {
            LOGGER.log(Level.SEVERE, "Error getting case by number: " + caseNumber, e);
        }
        return null;
    }
    
    public List<Case> getCasesByJudge(int judgeId) {
        List<Case> cases = new ArrayList<>();
        String sql = "SELECT * FROM cases WHERE judge_id = ? ORDER BY filing_date DESC";
        try (Connection conn = DatabaseUtil.getConnection();
             PreparedStatement stmt = conn.prepareStatement(sql)) {
            
            stmt.setInt(1, judgeId);
            
            try (ResultSet rs = stmt.executeQuery()) {
                while (rs.next()) {
                    cases.add(mapResultSetToCase(rs));
                }
            }
        } catch (SQLException e) {
            LOGGER.log(Level.SEVERE, "Error getting cases by judge: " + judgeId, e);
        }
        return cases;
    }
    
    public boolean updateCaseStatus(int caseId, String status) {
        String sql = "UPDATE cases SET status = ?, updated_at = CURRENT_TIMESTAMP WHERE case_id = ?";
        try (Connection conn = DatabaseUtil.getConnection();
             PreparedStatement stmt = conn.prepareStatement(sql)) {
            
            stmt.setString(1, status);
            stmt.setInt(2, caseId);
            
            return stmt.executeUpdate() > 0;
        } catch (SQLException e) {
            LOGGER.log(Level.SEVERE, "Error updating case status: " + caseId, e);
        }
        return false;
    }
    
    public List<Case> getAllCases() {
        List<Case> cases = new ArrayList<>();
        String sql = "SELECT * FROM cases ORDER BY filing_date DESC";
        try (Connection conn = DatabaseUtil.getConnection();
             PreparedStatement stmt = conn.prepareStatement(sql)) {
            
            try (ResultSet rs = stmt.executeQuery()) {
                while (rs.next()) {
                    cases.add(mapResultSetToCase(rs));
                }
            }
        } catch (SQLException e) {
            LOGGER.log(Level.SEVERE, "Error getting all cases", e);
        }
        return cases;
    }
    
    public List<Case> getCasesByLawyer(String lawyerName) {
        List<Case> cases = new ArrayList<>();
        String sql = "SELECT * FROM cases WHERE plaintiff_lawyer = ? OR defendant_lawyer = ? ORDER BY filing_date DESC";
        try (Connection conn = DatabaseUtil.getConnection();
             PreparedStatement stmt = conn.prepareStatement(sql)) {
            
            stmt.setString(1, lawyerName);
            stmt.setString(2, lawyerName);
            
            try (ResultSet rs = stmt.executeQuery()) {
                while (rs.next()) {
                    cases.add(mapResultSetToCase(rs));
                }
            }
        } catch (SQLException e) {
            LOGGER.log(Level.SEVERE, "Error getting cases by lawyer: " + lawyerName, e);
        }
        return cases;
    }
    
    public List<Case> getCasesByParty(String partyName) {
        List<Case> cases = new ArrayList<>();
        String sql = "SELECT * FROM cases WHERE plaintiff = ? OR defendant = ? ORDER BY filing_date DESC";
        try (Connection conn = DatabaseUtil.getConnection();
             PreparedStatement stmt = conn.prepareStatement(sql)) {
            
            stmt.setString(1, partyName);
            stmt.setString(2, partyName);
            
            try (ResultSet rs = stmt.executeQuery()) {
                while (rs.next()) {
                    cases.add(mapResultSetToCase(rs));
                }
            }
        } catch (SQLException e) {
            LOGGER.log(Level.SEVERE, "Error getting cases by party: " + partyName, e);
        }
        return cases;
    }
    
    private Case mapResultSetToCase(ResultSet rs) throws SQLException {
        Case caseObj = new Case();
        caseObj.setCaseId(rs.getInt("case_id"));
        caseObj.setCaseNumber(rs.getString("case_number"));
        caseObj.setCaseType(rs.getString("case_type"));
        caseObj.setTitle(rs.getString("title"));
        caseObj.setDescription(rs.getString("description"));
        caseObj.setPlaintiff(rs.getString("plaintiff"));
        caseObj.setDefendant(rs.getString("defendant"));
        caseObj.setPlaintiffLawyer(rs.getString("plaintiff_lawyer"));
        caseObj.setDefendantLawyer(rs.getString("defendant_lawyer"));
        caseObj.setJudgeId(rs.getInt("judge_id"));
        caseObj.setStatus(rs.getString("status"));
        caseObj.setPriority(rs.getString("priority"));
        caseObj.setFilingDate(rs.getDate("filing_date"));
        caseObj.setNextHearingDate(rs.getDate("next_hearing_date"));
        caseObj.setCreatedAt(rs.getTimestamp("created_at"));
        caseObj.setUpdatedAt(rs.getTimestamp("updated_at"));
        return caseObj;
    }
    
    private String generateCaseNumber(String caseType) {
        String prefix = "CIVIL".equals(caseType) ? "CIV" : "CRM";
        long timestamp = System.currentTimeMillis();
        return prefix + "/" + java.time.Year.now().getValue() + "/" + (timestamp % 10000);
    }
    
    public List<Case> searchCases(String searchTerm) {
        List<Case> cases = new ArrayList<>();
        String sql = "SELECT * FROM cases WHERE case_number LIKE ? OR title LIKE ? OR plaintiff LIKE ? OR defendant LIKE ?";
        try (Connection conn = DatabaseUtil.getConnection();
             PreparedStatement stmt = conn.prepareStatement(sql)) {
            
            String searchPattern = "%" + searchTerm + "%";
            stmt.setString(1, searchPattern);
            stmt.setString(2, searchPattern);
            stmt.setString(3, searchPattern);
            stmt.setString(4, searchPattern);
            
            try (ResultSet rs = stmt.executeQuery()) {
                while (rs.next()) {
                    cases.add(mapResultSetToCase(rs));
                }
            }
        } catch (SQLException e) {
            LOGGER.log(Level.SEVERE, "Error searching cases: " + searchTerm, e);
        }
        return cases;
    }
}