package com.controller;

import com.dao.UserDAO;
import com.model.User;
import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import javax.servlet.http.HttpSession;
import java.io.IOException;

@WebServlet("/login")
public class LoginServlet extends HttpServlet {
    private static final long serialVersionUID = 1L;
    private UserDAO userDAO;
    
    @Override
    public void init() {
        userDAO = new UserDAO();
    }
    
    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response) 
            throws ServletException, IOException {
        request.getRequestDispatcher("/login.jsp").forward(request, response);
    }
    
    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response) 
            throws ServletException, IOException {
        String action = request.getParameter("action");
        
        if (action != null) {
            if ("login".equals(action)) {
                handleLogin(request, response);
            } else if ("register".equals(action)) {
                handleRegister(request, response);
            } else if ("logout".equals(action)) {
                handleLogout(request, response);
            }
        }
    }
    
    private void handleLogin(HttpServletRequest request, HttpServletResponse response) 
            throws ServletException, IOException {
        String username = request.getParameter("username");
        String password = request.getParameter("password");
        String role = request.getParameter("role");
        
        if (username == null || password == null || role == null) {
            response.sendRedirect("login.jsp?error=missing_parameters");
            return;
        }
        
        User user = userDAO.authenticate(username, password);
        
        if (user != null && role.equals(user.getRole())) {
            HttpSession session = request.getSession();
            session.setAttribute("user", user);
            session.setAttribute("role", user.getRole());
            
            // Redirect based on role
            String redirectUrl;
            switch (user.getRole()) {
                case "ADMIN":
                    redirectUrl = "dashboard";
                    break;
                case "JUDGE":
                    redirectUrl = "dashboard";
                    break;
                case "CLERK":
                    redirectUrl = "dashboard";
                    break;
                case "LAWYER":
                    redirectUrl = "dashboard";
                    break;
                case "CITIZEN":
                    redirectUrl = "dashboard";
                    break;
                default:
                    redirectUrl = "login.jsp?error=invalid_role";
            }
            response.sendRedirect(redirectUrl);
        } else {
            response.sendRedirect("login.jsp?error=invalid_credentials");
        }
    }
    
    private void handleRegister(HttpServletRequest request, HttpServletResponse response) 
            throws ServletException, IOException {
        String username = request.getParameter("username");
        String password = request.getParameter("password");
        String email = request.getParameter("email");
        String fullName = request.getParameter("fullName");
        String role = request.getParameter("role");
        String phone = request.getParameter("phone");
        
        if (username == null || password == null || email == null || fullName == null || role == null) {
            response.sendRedirect("register.jsp?error=missing_parameters");
            return;
        }
        
        // Check if username already exists
        if (userDAO.usernameExists(username)) {
            response.sendRedirect("register.jsp?error=username_exists");
            return;
        }
        
        // Create new user
        User newUser = new User();
        newUser.setUsername(username);
        newUser.setPassword(password);
        newUser.setEmail(email);
        newUser.setFullName(fullName);
        newUser.setRole(role);
        newUser.setPhone(phone);
        newUser.setActive(true);
        
        if (userDAO.createUser(newUser)) {
            response.sendRedirect("login.jsp?message=registration_success");
        } else {
            response.sendRedirect("register.jsp?error=registration_failed");
        }
    }
    
    private void handleLogout(HttpServletRequest request, HttpServletResponse response) 
            throws IOException {
        HttpSession session = request.getSession(false);
        if (session != null) {
            session.invalidate();
        }
        response.sendRedirect("login.jsp?message=logged_out");
    }
}
