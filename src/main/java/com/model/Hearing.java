package com.model;

import java.sql.Date;
import java.sql.Time;

public class Hearing {
    private int hearingId;
    private int caseId;
    private Date hearingDate;
    private Time hearingTime;
    private String courtroom;
    private String status;
    private String notes;
    
    public Hearing() {}
    
    public Hearing(int caseId, Date hearingDate, Time hearingTime, String courtroom) {
        this.caseId = caseId;
        this.hearingDate = hearingDate;
        this.hearingTime = hearingTime;
        this.courtroom = courtroom;
        this.status = "SCHEDULED";
    }
    
    // Getters and Setters
    public int getHearingId() {
        return hearingId;
    }
    
    public void setHearingId(int hearingId) {
        this.hearingId = hearingId;
    }
    
    public int getCaseId() {
        return caseId;
    }
    
    public void setCaseId(int caseId) {
        this.caseId = caseId;
    }
    
    public Date getHearingDate() {
        return hearingDate;
    }
    
    public void setHearingDate(Date hearingDate) {
        this.hearingDate = hearingDate;
    }
    
    public Time getHearingTime() {
        return hearingTime;
    }
    
    public void setHearingTime(Time hearingTime) {
        this.hearingTime = hearingTime;
    }
    
    public String getCourtroom() {
        return courtroom;
    }
    
    public void setCourtroom(String courtroom) {
        this.courtroom = courtroom;
    }
    
    public String getStatus() {
        return status;
    }
    
    public void setStatus(String status) {
        this.status = status;
    }
    
    public String getNotes() {
        return notes;
    }
    
    public void setNotes(String notes) {
        this.notes = notes;
    }
}