package com.model;

import java.sql.Date;
import java.sql.Timestamp;

public class Case {
    private int caseId;
    private String caseNumber;
    private String caseType;
    private String title;
    private String description;
    private String plaintiff;
    private String defendant;
    private String plaintiffLawyer;
    private String defendantLawyer;
    private int judgeId;
    private String status;
    private String priority;
    private Date filingDate;
    private Date nextHearingDate;
    private Timestamp createdAt;
    private Timestamp updatedAt;
    
    public Case() {
        this.status = "FILED";
        this.priority = "MEDIUM";
        this.filingDate = new Date(System.currentTimeMillis());
    }
    
    public Case(String caseType, String title, String description, String plaintiff, String defendant) {
        this();
        this.caseType = caseType;
        this.title = title;
        this.description = description;
        this.plaintiff = plaintiff;
        this.defendant = defendant;
    }
    
    // Getters and Setters
    public int getCaseId() { return caseId; }
    public void setCaseId(int caseId) { this.caseId = caseId; }
    
    public String getCaseNumber() { return caseNumber; }
    public void setCaseNumber(String caseNumber) { this.caseNumber = caseNumber; }
    
    public String getCaseType() { return caseType; }
    public void setCaseType(String caseType) { this.caseType = caseType; }
    
    public String getTitle() { return title; }
    public void setTitle(String title) { this.title = title; }
    
    public String getDescription() { return description; }
    public void setDescription(String description) { this.description = description; }
    
    public String getPlaintiff() { return plaintiff; }
    public void setPlaintiff(String plaintiff) { this.plaintiff = plaintiff; }
    
    public String getDefendant() { return defendant; }
    public void setDefendant(String defendant) { this.defendant = defendant; }
    
    public String getPlaintiffLawyer() { return plaintiffLawyer; }
    public void setPlaintiffLawyer(String plaintiffLawyer) { this.plaintiffLawyer = plaintiffLawyer; }
    
    public String getDefendantLawyer() { return defendantLawyer; }
    public void setDefendantLawyer(String defendantLawyer) { this.defendantLawyer = defendantLawyer; }
    
    public int getJudgeId() { return judgeId; }
    public void setJudgeId(int judgeId) { this.judgeId = judgeId; }
    
    public String getStatus() { return status; }
    public void setStatus(String status) { this.status = status; }
    
    public String getPriority() { return priority; }
    public void setPriority(String priority) { this.priority = priority; }
    
    public Date getFilingDate() { return filingDate; }
    public void setFilingDate(Date filingDate) { this.filingDate = filingDate; }
    
    public Date getNextHearingDate() { return nextHearingDate; }
    public void setNextHearingDate(Date nextHearingDate) { this.nextHearingDate = nextHearingDate; }
    
    public Timestamp getCreatedAt() { return createdAt; }
    public void setCreatedAt(Timestamp createdAt) { this.createdAt = createdAt; }
    
    public Timestamp getUpdatedAt() { return updatedAt; }
    public void setUpdatedAt(Timestamp updatedAt) { this.updatedAt = updatedAt; }
}
