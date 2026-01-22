package com.dao;

import com.model.Judgment;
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

public class JudgmentDAO {
    private static final Logger LOGGER = Logger.getLogger(JudgmentDAO.class.getName());
    
    public boolean createJudgment(Judgment judgment) {
        String sql = "INSERT INTO judgments (case_id, judge_id, judgment_text, verdict, penalties, judgment_date) VALUES (?, ?, ?, ?, ?, CURDATE())";
        try (Connection conn = DatabaseUtil.getConnection();
             PreparedStatement stmt = conn.prepareStatement(sql, Statement.RETURN_GENERATED_KEYS)) {
            
            stmt.setInt(1, judgment.getCaseId());
            stmt.setInt(2, judgment.getJudgeId());
            stmt.setString(3, judgment.getJudgmentText());
            stmt.setString(4, judgment.getVerdict());
            stmt.setString(5, judgment.getPenalties());
            
            int result = stmt.executeUpdate();
            if (result > 0) {
                try (ResultSet rs = stmt.getGeneratedKeys()) {
                    if (rs.next()) {
                        judgment.setJudgmentId(rs.getInt(1));
                    }
                }
                return true;
            }
        } catch (SQLException e) {
            LOGGER.log(Level.SEVERE, "Error creating judgment", e);
        }
        return false;
    }
    
    public Judgment getJudgmentByCaseId(int caseId) {
        String sql = "SELECT * FROM judgments WHERE case_id = ? ORDER BY judgment_date DESC LIMIT 1";
        try (Connection conn = DatabaseUtil.getConnection();
             PreparedStatement stmt = conn.prepareStatement(sql)) {
            
            stmt.setInt(1, caseId);
            
            try (ResultSet rs = stmt.executeQuery()) {
                if (rs.next()) {
                    return mapResultSetToJudgment(rs);
                }
            }
        } catch (SQLException e) {
            LOGGER.log(Level.SEVERE, "Error getting judgment by case: " + caseId, e);
        }
        return null;
    }
    
    public List<Judgment> getJudgmentsByCase(int caseId) {
        List<Judgment> judgments = new ArrayList<>();
        String sql = "SELECT * FROM judgments WHERE case_id = ? ORDER BY judgment_date DESC";
        try (Connection conn = DatabaseUtil.getConnection();
             PreparedStatement stmt = conn.prepareStatement(sql)) {
            
            stmt.setInt(1, caseId);
            
            try (ResultSet rs = stmt.executeQuery()) {
                while (rs.next()) {
                    judgments.add(mapResultSetToJudgment(rs));
                }
            }
        } catch (SQLException e) {
            LOGGER.log(Level.SEVERE, "Error getting judgments by case: " + caseId, e);
        }
        return judgments;
    }
    
    private Judgment mapResultSetToJudgment(ResultSet rs) throws SQLException {
        Judgment judgment = new Judgment();
        judgment.setJudgmentId(rs.getInt("judgment_id"));
        judgment.setCaseId(rs.getInt("case_id"));
        judgment.setJudgeId(rs.getInt("judge_id"));
        judgment.setJudgmentText(rs.getString("judgment_text"));
        judgment.setVerdict(rs.getString("verdict"));
        judgment.setPenalties(rs.getString("penalties"));
        judgment.setJudgmentDate(rs.getDate("judgment_date"));
        judgment.setCreatedAt(rs.getTimestamp("created_at"));
        return judgment;
    }
}