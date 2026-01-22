<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ page import="com.model.User" %>
<%@ page import="com.model.Case" %>
<%@ page import="java.util.List" %>
<%@ page import="com.util.LanguageUtil" %>
<%
    User user = (User) session.getAttribute("user");
    if (user == null || !"CITIZEN".equals(user.getRole())) {
        response.sendRedirect("login.jsp");
        return;
    }
    
    List<Case> cases = (List<Case>) request.getAttribute("cases");
    Integer totalCases = (Integer) request.getAttribute("totalCases");
    
    String lang = (String) session.getAttribute("userLanguage");
    if (lang == null) lang = "en";
%>
<!DOCTYPE html>
<html>
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Citizen Portal - Court Case Tracking System</title>
    <link rel="stylesheet" href="css/style.css">
    <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.0.0/css/all.min.css">
    <script>
        (function() {
            var theme = '<%= session.getAttribute("userTheme") != null ? session.getAttribute("userTheme") : "light" %>';
            if (theme === 'dark') {
                document.documentElement.classList.add('dark-theme');
                document.body.classList.add('dark-theme');
            }
        })();
    </script>
</head>
<body class="dashboard <%= session.getAttribute("userTheme") != null && "dark".equals(session.getAttribute("userTheme")) ? "dark-theme" : "" %>" data-theme="<%= session.getAttribute("userTheme") != null ? session.getAttribute("userTheme") : "light" %>">
    <script src="js/theme.js"></script>
    <div class="header">
        <h1><i class="fas fa-user-circle"></i> Citizen Portal</h1>
        <div class="user-info">
            <span><i class="fas fa-user"></i> <%= LanguageUtil.translate("welcome", lang) %>, <%= user.getFullName() %> (Citizen)</span>
            <a href="settings" class="btn btn-sm" style="background: #6c757d; color: white; margin-right: 0.5rem;"><i class="fas fa-cog"></i> <%= LanguageUtil.translate("settings", lang) %></a>
            <form action="login" method="post" style="display: inline;">
                <input type="hidden" name="action" value="logout">
                <button type="submit" class="logout-btn"><i class="fas fa-sign-out-alt"></i> <%= LanguageUtil.translate("logout", lang) %></button>
            </form>
        </div>
    </div>
    
    <div class="dashboard-container">
        <div class="card">
            <h3><i class="fas fa-search"></i> <%= LanguageUtil.translate("track_your_case", lang) %></h3>
            <p style="margin-bottom: 2rem; color: var(--text-light);"><%= lang.equals("en") ? "Enter your case number to get real-time updates on your case status and hearing schedules." : lang.equals("hi") ? "अपने मामले की स्थिति और सुनवाई कार्यक्रम पर वास्तविक समय अपडेट प्राप्त करने के लिए अपना मामला नंबर दर्ज करें।" : lang.equals("te") ? "మీ కేసు స్థితి మరియు విచారణ షెడ్యూల్‌లపై నిజ-సమయ నవీకరణలను పొందడానికి మీ కేసు నంబర్‌ను నమోదు చేయండి।" : lang.equals("ta") ? "உங்கள் வழக்கு நிலை மற்றும் விசாரணை அட்டவணைகள் பற்றிய நேரடி புதுப்பிப்புகளைப் பெற உங்கள் வழக்கு எண்ணை உள்ளிடவும்." : "আপনার মামলার স্থিতি এবং শুনানির সময়সূচীতে রিয়েল-টাইম আপডেট পেতে আপনার মামলা নম্বর লিখুন।" %></p>
            
            <form action="case/search" method="get" style="display: flex; gap: 1rem; align-items: end; flex-wrap: wrap;">
                <div class="form-col" style="flex: 1; min-width: 300px;">
                    <label for="caseNumber"><i class="fas fa-hashtag"></i> <%= LanguageUtil.translate("case_number", lang) %></label>
                    <input type="text" id="caseNumber" name="caseNumber" placeholder="e.g., CIV/2024/0001 or CRM/2024/0001" required style="font-family: monospace;">
                </div>
                <button type="submit" class="btn btn-primary" style="height: fit-content;">
                    <i class="fas fa-search"></i> <%= LanguageUtil.translate("track_case", lang) %>
                </button>
            </form>
        </div>
        
        <div class="card">
            <h3><i class="fas fa-info-circle"></i> Case Status Guide</h3>
            <p style="margin-bottom: 1.5rem; color: var(--text-light);">Understanding what each case status means:</p>
            
            <div style="display: grid; grid-template-columns: repeat(auto-fit, minmax(280px, 1fr)); gap: 1.5rem;">
                <div style="padding: 1.5rem; background: linear-gradient(135deg, #dbeafe 0%, #bfdbfe 100%); border-radius: 12px; border-left: 4px solid #1d4ed8;">
                    <h4 style="color: #1d4ed8; margin-bottom: 0.75rem; display: flex; align-items: center; gap: 0.5rem;">
                        <i class="fas fa-file-alt"></i> Filed
                    </h4>
                    <p style="color: #1e40af; font-size: 0.9rem; line-height: 1.5;">Your case has been registered and is awaiting initial review by court officials.</p>
                </div>
                
                <div style="padding: 1.5rem; background: linear-gradient(135deg, #fed7aa 0%, #fdba74 100%); border-radius: 12px; border-left: 4px solid #c2410c;">
                    <h4 style="color: #c2410c; margin-bottom: 0.75rem; display: flex; align-items: center; gap: 0.5rem;">
                        <i class="fas fa-calendar-alt"></i> Hearing
                    </h4>
                    <p style="color: #c2410c; font-size: 0.9rem; line-height: 1.5;">Case is scheduled for hearing or currently in the hearing phase. Check for hearing dates.</p>
                </div>
                
                <div style="padding: 1.5rem; background: linear-gradient(135deg, #e9d5ff 0%, #d8b4fe 100%); border-radius: 12px; border-left: 4px solid #7c3aed;">
                    <h4 style="color: #7c3aed; margin-bottom: 0.75rem; display: flex; align-items: center; gap: 0.5rem;">
                        <i class="fas fa-folder-open"></i> Evidence
                    </h4>
                    <p style="color: #7c3aed; font-size: 0.9rem; line-height: 1.5;">Evidence submission and review phase is ongoing. Documents are being examined.</p>
                </div>
                
                <div style="padding: 1.5rem; background: linear-gradient(135deg, #dcfce7 0%, #bbf7d0 100%); border-radius: 12px; border-left: 4px solid #166534;">
                    <h4 style="color: #166534; margin-bottom: 0.75rem; display: flex; align-items: center; gap: 0.5rem;">
                        <i class="fas fa-gavel"></i> Judgment
                    </h4>
                    <p style="color: #166534; font-size: 0.9rem; line-height: 1.5;">Final judgment has been delivered by the honorable court. Decision is available.</p>
                </div>
                
                <div style="padding: 1.5rem; background: linear-gradient(135deg, #f1f5f9 0%, #e2e8f0 100%); border-radius: 12px; border-left: 4px solid #475569;">
                    <h4 style="color: #475569; margin-bottom: 0.75rem; display: flex; align-items: center; gap: 0.5rem;">
                        <i class="fas fa-check-circle"></i> Closed
                    </h4>
                    <p style="color: #475569; font-size: 0.9rem; line-height: 1.5;">Case has been completed and officially closed. All proceedings are finalized.</p>
                </div>
            </div>
        </div>
        
        <div class="card">
            <h3><i class="fas fa-lightbulb"></i> Important Guidelines</h3>
            <div style="display: grid; grid-template-columns: repeat(auto-fit, minmax(300px, 1fr)); gap: 1.5rem;">
                <div style="padding: 1.5rem; background: #f0f9ff; border-radius: 12px; border-left: 3px solid #0ea5e9;">
                    <h4 style="color: #0369a1; margin-bottom: 1rem; display: flex; align-items: center; gap: 0.5rem;">
                        <i class="fas fa-shield-alt"></i> Keep Your Case Number Safe
                    </h4>
                    <ul style="color: #0369a1; font-size: 0.9rem; line-height: 1.6; margin-left: 1rem;">
                        <li>Store your case number in a secure location</li>
                        <li>Don't share it with unauthorized persons</li>
                        <li>Use it for all court-related communications</li>
                    </ul>
                </div>
                
                <div style="padding: 1.5rem; background: #f0fdf4; border-radius: 12px; border-left: 3px solid #22c55e;">
                    <h4 style="color: #166534; margin-bottom: 1rem; display: flex; align-items: center; gap: 0.5rem;">
                        <i class="fas fa-clock"></i> Stay Updated
                    </h4>
                    <ul style="color: #166534; font-size: 0.9rem; line-height: 1.6; margin-left: 1rem;">
                        <li>Check regularly for hearing dates and updates</li>
                        <li>Attend all scheduled hearings on time</li>
                        <li>Contact court clerk for any queries</li>
                    </ul>
                </div>
                
                <div style="padding: 1.5rem; background: #fefce8; border-radius: 12px; border-left: 3px solid #eab308;">
                    <h4 style="color: #a16207; margin-bottom: 1rem; display: flex; align-items: center; gap: 0.5rem;">
                        <i class="fas fa-file-upload"></i> Document Submission
                    </h4>
                    <ul style="color: #a16207; font-size: 0.9rem; line-height: 1.6; margin-left: 1rem;">
                        <li>Ensure all required documents are submitted</li>
                        <li>Submit documents before deadlines</li>
                        <li>Keep copies of all submitted documents</li>
                    </ul>
                </div>
            </div>
        </div>
        
        <div class="card">
            <h3><i class="fas fa-phone"></i> Need Help?</h3>
            <div style="display: grid; grid-template-columns: repeat(auto-fit, minmax(250px, 1fr)); gap: 1rem;">
                <div style="text-align: center; padding: 1.5rem; background: var(--light); border-radius: 12px;">
                    <i class="fas fa-phone-alt" style="font-size: 2rem; color: var(--primary); margin-bottom: 1rem;"></i>
                    <h4 style="color: var(--dark); margin-bottom: 0.5rem;">Court Helpline</h4>
                    <p style="color: var(--text-light); font-size: 0.9rem;">Call for general inquiries</p>
                    <p style="color: var(--primary); font-weight: 600;">+1-800-COURT-HELP</p>
                </div>
                
                <div style="text-align: center; padding: 1.5rem; background: var(--light); border-radius: 12px;">
                    <i class="fas fa-envelope" style="font-size: 2rem; color: var(--success); margin-bottom: 1rem;"></i>
                    <h4 style="color: var(--dark); margin-bottom: 0.5rem;">Email Support</h4>
                    <p style="color: var(--text-light); font-size: 0.9rem;">Send your queries via email</p>
                    <p style="color: var(--success); font-weight: 600;">support@court.gov</p>
                </div>
                
                <div style="text-align: center; padding: 1.5rem; background: var(--light); border-radius: 12px;">
                    <i class="fas fa-map-marker-alt" style="font-size: 2rem; color: var(--warning); margin-bottom: 1rem;"></i>
                    <h4 style="color: var(--dark); margin-bottom: 0.5rem;">Visit Court</h4>
                    <p style="color: var(--text-light); font-size: 0.9rem;">Visit during office hours</p>
                    <p style="color: var(--warning); font-weight: 600;">Mon-Fri: 9AM-5PM</p>
                </div>
            </div>
        </div>
    </div>
    
    <script>
        document.addEventListener('DOMContentLoaded', function() {
            const caseNumberInput = document.getElementById('caseNumber');
            
            // Format case number input
            caseNumberInput.addEventListener('input', function() {
                let value = this.value.toUpperCase();
                // Remove any characters that aren't letters, numbers, or forward slashes
                value = value.replace(/[^A-Z0-9\/]/g, '');
                this.value = value;
            });
            
            // Add placeholder animation
            caseNumberInput.addEventListener('focus', function() {
                this.style.transform = 'scale(1.02)';
            });
            
            caseNumberInput.addEventListener('blur', function() {
                this.style.transform = 'scale(1)';
            });
        });
    </script>
</body>
</html>