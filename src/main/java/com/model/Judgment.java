package com.model;

import java.sql.Date;
import java.sql.Timestamp;

public class Judgment {
    private int judgmentId;
    private int caseId;
    private int judgeId;
    private String judgmentText;
    private String verdict; // GUILTY, NOT_GUILTY, FAVOR_PLAINTIFF, FAVOR_DEFENDANT
    private String penalties;
    private Date judgmentDate;
    private Timestamp createdAt;
    
    public Judgment() {}
    
    public int getJudgmentId() { return judgmentId; }
    public void setJudgmentId(int judgmentId) { this.judgmentId = judgmentId; }
    
    public int getCaseId() { return caseId; }
    public void setCaseId(int caseId) { this.caseId = caseId; }
    
    public int getJudgeId() { return judgeId; }
    public void setJudgeId(int judgeId) { this.judgeId = judgeId; }
    
    public String getJudgmentText() { return judgmentText; }
    public void setJudgmentText(String judgmentText) { this.judgmentText = judgmentText; }
    
    public String getVerdict() { return verdict; }
    public void setVerdict(String verdict) { this.verdict = verdict; }
    
    public String getPenalties() { return penalties; }
    public void setPenalties(String penalties) { this.penalties = penalties; }
    
    public Date getJudgmentDate() { return judgmentDate; }
    public void setJudgmentDate(Date judgmentDate) { this.judgmentDate = judgmentDate; }
    
    public Timestamp getCreatedAt() { return createdAt; }
    public void setCreatedAt(Timestamp createdAt) { this.createdAt = createdAt; }
}