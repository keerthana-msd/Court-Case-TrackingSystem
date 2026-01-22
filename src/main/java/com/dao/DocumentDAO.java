package com.dao;

import com.model.Document;
import com.util.DatabaseUtil;
import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.util.ArrayList;
import java.util.List;
import java.util.logging.Level;
import java.util.logging.Logger;

public class DocumentDAO {
    private static final Logger LOGGER = Logger.getLogger(DocumentDAO.class.getName());
    
    public boolean uploadDocument(Document document) {
        String sql = "INSERT INTO documents (case_id, document_name, document_type, file_path, file_size, uploaded_by) VALUES (?, ?, ?, ?, ?, ?)";
        try (Connection conn = DatabaseUtil.getConnection();
             PreparedStatement stmt = conn.prepareStatement(sql)) {
            
            stmt.setInt(1, document.getCaseId());
            stmt.setString(2, document.getDocumentName());
            stmt.setString(3, document.getDocumentType());
            stmt.setString(4, document.getFilePath());
            stmt.setLong(5, document.getFileSize());
            stmt.setInt(6, document.getUploadedBy());
            
            return stmt.executeUpdate() > 0;
        } catch (SQLException e) {
            LOGGER.log(Level.SEVERE, "Error uploading document", e);
        }
        return false;
    }
    
    public List<Document> getDocumentsByCase(int caseId) {
        List<Document> documents = new ArrayList<>();
        String sql = "SELECT d.*, u.full_name as uploader_name FROM documents d " +
                    "LEFT JOIN users u ON d.uploaded_by = u.user_id " +
                    "WHERE d.case_id = ? ORDER BY d.upload_date DESC";
        try (Connection conn = DatabaseUtil.getConnection();
             PreparedStatement stmt = conn.prepareStatement(sql)) {
            
            stmt.setInt(1, caseId);
            
            try (ResultSet rs = stmt.executeQuery()) {
                while (rs.next()) {
                    documents.add(mapResultSetToDocument(rs));
                }
            }
        } catch (SQLException e) {
            LOGGER.log(Level.SEVERE, "Error getting documents by case: " + caseId, e);
        }
        return documents;
    }
    
    public Document getDocumentById(int documentId) {
        String sql = "SELECT d.*, u.full_name as uploader_name FROM documents d " +
                    "LEFT JOIN users u ON d.uploaded_by = u.user_id WHERE d.document_id = ?";
        try (Connection conn = DatabaseUtil.getConnection();
             PreparedStatement stmt = conn.prepareStatement(sql)) {
            
            stmt.setInt(1, documentId);
            
            try (ResultSet rs = stmt.executeQuery()) {
                if (rs.next()) {
                    return mapResultSetToDocument(rs);
                }
            }
        } catch (SQLException e) {
            LOGGER.log(Level.SEVERE, "Error getting document by ID: " + documentId, e);
        }
        return null;
    }
    
    public boolean deleteDocument(int documentId) {
        String sql = "DELETE FROM documents WHERE document_id = ?";
        try (Connection conn = DatabaseUtil.getConnection();
             PreparedStatement stmt = conn.prepareStatement(sql)) {
            
            stmt.setInt(1, documentId);
            return stmt.executeUpdate() > 0;
        } catch (SQLException e) {
            LOGGER.log(Level.SEVERE, "Error deleting document: " + documentId, e);
        }
        return false;
    }
    
    private Document mapResultSetToDocument(ResultSet rs) throws SQLException {
        Document doc = new Document();
        doc.setDocumentId(rs.getInt("document_id"));
        doc.setCaseId(rs.getInt("case_id"));
        doc.setDocumentName(rs.getString("document_name"));
        doc.setDocumentType(rs.getString("document_type"));
        doc.setFilePath(rs.getString("file_path"));
        doc.setFileSize(rs.getLong("file_size"));
        doc.setUploadedBy(rs.getInt("uploaded_by"));
        doc.setUploaderName(rs.getString("uploader_name"));
        doc.setUploadDate(rs.getTimestamp("upload_date"));
        return doc;
    }
}