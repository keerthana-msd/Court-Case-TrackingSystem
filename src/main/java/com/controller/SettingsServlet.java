package com.controller;

import com.dao.UserDAO;
import com.model.User;
import com.util.PasswordUtil;

import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import javax.servlet.http.HttpSession;
import java.io.IOException;

@WebServlet("/settings")
public class SettingsServlet extends HttpServlet {
    private static final long serialVersionUID = 1L;
    private UserDAO userDAO;
    
    @Override
    public void init() {
        userDAO = new UserDAO();
    }
    
    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response) 
            throws ServletException, IOException {
        HttpSession session = request.getSession();
        User user = (User) session.getAttribute("user");
        
        if (user == null) {
            response.sendRedirect("login.jsp");
            return;
        }
        
        request.getRequestDispatcher("/settings.jsp").forward(request, response);
    }
    
    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response) 
            throws ServletException, IOException {
        HttpSession session = request.getSession();
        User user = (User) session.getAttribute("user");
        
        if (user == null) {
            response.sendRedirect("login.jsp");
            return;
        }
        
        String action = request.getParameter("action");
        
        if ("updateProfile".equals(action)) {
            updateProfile(request, response, user);
        } else if ("changePassword".equals(action)) {
            changePassword(request, response, user);
        } else if ("updatePreferences".equals(action)) {
            updatePreferences(request, response, user);
        }
    }
    
    private void updateProfile(HttpServletRequest request, HttpServletResponse response, User user) 
            throws IOException {
        String fullName = request.getParameter("fullName");
        String email = request.getParameter("email");
        String phone = request.getParameter("phone");
        
        user.setFullName(fullName);
        user.setEmail(email);
        user.setPhone(phone);
        
        if (userDAO.updateUser(user)) {
            HttpSession session = request.getSession();
            session.setAttribute("user", user);
            response.sendRedirect("settings?success=profile_updated");
        } else {
            response.sendRedirect("settings?error=update_failed");
        }
    }
    
    private void changePassword(HttpServletRequest request, HttpServletResponse response, User user) 
            throws IOException {
        String currentPassword = request.getParameter("currentPassword");
        String newPassword = request.getParameter("newPassword");
        String confirmPassword = request.getParameter("confirmPassword");
        
        if (!newPassword.equals(confirmPassword)) {
            response.sendRedirect("settings?error=password_mismatch");
            return;
        }
        
        User authUser = userDAO.authenticate(user.getUsername(), currentPassword);
        if (authUser == null) {
            response.sendRedirect("settings?error=wrong_password");
            return;
        }
        
        if (userDAO.updatePassword(user.getUserId(), newPassword)) {
            response.sendRedirect("settings?success=password_changed");
        } else {
            response.sendRedirect("settings?error=password_change_failed");
        }
    }
    
    private void updatePreferences(HttpServletRequest request, HttpServletResponse response, User user) 
            throws IOException {
        String language = request.getParameter("language");
        String theme = request.getParameter("theme");
        
        HttpSession session = request.getSession();
        session.setAttribute("userLanguage", language);
        session.setAttribute("userTheme", theme);
        
        response.sendRedirect("settings?success=preferences_updated");
    }
}
