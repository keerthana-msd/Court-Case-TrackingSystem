package com.model;

import java.sql.Timestamp;

public class ActivityLog {
    private int logId;
    private int userId;
    private String username;
    private String action;
    private String details;
    private String ipAddress;
    private Timestamp createdAt;
    
    public ActivityLog() {}
    
    public ActivityLog(int userId, String username, String action, String details) {
        this.userId = userId;
        this.username = username;
        this.action = action;
        this.details = details;
    }
    
    // Getters and Setters
    public int getLogId() { return logId; }
    public void setLogId(int logId) { this.logId = logId; }
    
    public int getUserId() { return userId; }
    public void setUserId(int userId) { this.userId = userId; }
    
    public String getUsername() { return username; }
    public void setUsername(String username) { this.username = username; }
    
    public String getAction() { return action; }
    public void setAction(String action) { this.action = action; }
    
    public String getDetails() { return details; }
    public void setDetails(String details) { this.details = details; }
    
    public String getIpAddress() { return ipAddress; }
    public void setIpAddress(String ipAddress) { this.ipAddress = ipAddress; }
    
    public Timestamp getCreatedAt() { return createdAt; }
    public void setCreatedAt(Timestamp createdAt) { this.createdAt = createdAt; }
    
    // Helper methods for JSP
    public String getTimestamp() {
        return createdAt != null ? createdAt.toString() : "";
    }
    
    public String getDescription() {
        return details;
    }
}
