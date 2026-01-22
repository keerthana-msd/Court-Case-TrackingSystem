package com.util;

import javax.mail.*;
import javax.mail.internet.InternetAddress;
import javax.mail.internet.MimeMessage;
import java.util.Properties;
import java.util.logging.Level;
import java.util.logging.Logger;

public class EmailUtil {
    private static final Logger LOGGER = Logger.getLogger(EmailUtil.class.getName());
    
    // Configure these with your SMTP settings
    private static final String SMTP_HOST = "smtp.gmail.com";
    private static final String SMTP_PORT = "587";
    private static final String FROM_EMAIL = "court@example.com";
    private static final String EMAIL_PASSWORD = "your_password";
    
    public static boolean sendEmail(String toEmail, String subject, String body) {
        Properties props = new Properties();
        props.put("mail.smtp.auth", "true");
        props.put("mail.smtp.starttls.enable", "true");
        props.put("mail.smtp.host", SMTP_HOST);
        props.put("mail.smtp.port", SMTP_PORT);
        
        Session session = Session.getInstance(props, new Authenticator() {
            @Override
            protected PasswordAuthentication getPasswordAuthentication() {
                return new PasswordAuthentication(FROM_EMAIL, EMAIL_PASSWORD);
            }
        });
        
        try {
            Message message = new MimeMessage(session);
            message.setFrom(new InternetAddress(FROM_EMAIL));
            message.setRecipients(Message.RecipientType.TO, InternetAddress.parse(toEmail));
            message.setSubject(subject);
            message.setText(body);
            
            Transport.send(message);
            return true;
        } catch (MessagingException e) {
            LOGGER.log(Level.SEVERE, "Error sending email to: " + toEmail, e);
        }
        return false;
    }
    
    public static void sendCaseAssignmentEmail(String judgeEmail, String judgeName, String caseNumber, String caseTitle) {
        String subject = "New Case Assigned: " + caseNumber;
        String body = "Dear " + judgeName + ",\n\n" +
                     "A new case has been assigned to you:\n\n" +
                     "Case Number: " + caseNumber + "\n" +
                     "Case Title: " + caseTitle + "\n\n" +
                     "Please log in to the Court Case Tracking System to view details.\n\n" +
                     "Best regards,\n" +
                     "Court Administration";
        
        sendEmail(judgeEmail, subject, body);
    }
    
    public static void sendHearingNotification(String email, String name, String caseNumber, String hearingDate, String hearingTime) {
        String subject = "Hearing Scheduled: " + caseNumber;
        String body = "Dear " + name + ",\n\n" +
                     "A hearing has been scheduled for case " + caseNumber + ":\n\n" +
                     "Date: " + hearingDate + "\n" +
                     "Time: " + hearingTime + "\n\n" +
                     "Please ensure your presence at the scheduled time.\n\n" +
                     "Best regards,\n" +
                     "Court Administration";
        
        sendEmail(email, subject, body);
    }
    
    public static void sendStatusUpdateEmail(String email, String name, String caseNumber, String newStatus) {
        String subject = "Case Status Update: " + caseNumber;
        String body = "Dear " + name + ",\n\n" +
                     "The status of case " + caseNumber + " has been updated to: " + newStatus + "\n\n" +
                     "Please log in to view more details.\n\n" +
                     "Best regards,\n" +
                     "Court Administration";
        
        sendEmail(email, subject, body);
    }
}
