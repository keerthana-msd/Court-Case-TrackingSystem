package com.util;

import java.util.concurrent.ConcurrentHashMap;
import java.util.Map;

public class CaseStatusManager {
    private static final Map<Integer, String> caseStatuses = new ConcurrentHashMap<>();
    private static final Map<Integer, String> caseJudgments = new ConcurrentHashMap<>();
    
    public static void updateCaseStatus(int caseId, String status) {
        caseStatuses.put(caseId, status);
        System.out.println("Case " + caseId + " status updated to: " + status);
    }
    
    public static String getCaseStatus(int caseId) {
        return caseStatuses.getOrDefault(caseId, "FILED");
    }
    
    public static void addJudgment(int caseId, String judgment) {
        caseJudgments.put(caseId, judgment);
        updateCaseStatus(caseId, "CLOSED");
        System.out.println("Judgment added for case " + caseId + ": " + judgment);
    }
    
    public static String getJudgment(int caseId) {
        return caseJudgments.get(caseId);
    }
    
    public static boolean hasJudgment(int caseId) {
        return caseJudgments.containsKey(caseId);
    }
    
    public static Map<Integer, String> getAllCaseStatuses() {
        return new ConcurrentHashMap<>(caseStatuses);
    }
}