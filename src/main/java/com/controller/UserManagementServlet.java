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
import java.util.List;

@WebServlet("/user-management")
public class UserManagementServlet extends HttpServlet {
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
        
        if (user == null || !"ADMIN".equals(user.getRole())) {
            response.sendRedirect(request.getContextPath() + "/login.jsp");
            return;
        }
        
        // Get all users
        List<User> users = userDAO.getAllUsers();
        request.setAttribute("users", users);
        
        // Get success/error messages
        String success = request.getParameter("success");
        String error = request.getParameter("error");
        if (success != null) request.setAttribute("successMessage", success);
        if (error != null) request.setAttribute("errorMessage", error);
        
        request.getRequestDispatcher("/user-management.jsp").forward(request, response);
    }
    
    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response) 
            throws ServletException, IOException {
        HttpSession session = request.getSession();
        User user = (User) session.getAttribute("user");
        
        if (user == null || !"ADMIN".equals(user.getRole())) {
            response.sendRedirect(request.getContextPath() + "/login.jsp");
            return;
        }
        
        String action = request.getParameter("action");
        
        if ("create".equals(action)) {
            createUser(request, response);
        } else if ("update".equals(action)) {
            updateUser(request, response);
        } else if ("deactivate".equals(action)) {
            deactivateUser(request, response);
        } else if ("activate".equals(action)) {
            activateUser(request, response);
        }
    }
    
    private void createUser(HttpServletRequest request, HttpServletResponse response) 
            throws IOException {
        String username = request.getParameter("username");
        String password = request.getParameter("password");
        String email = request.getParameter("email");
        String fullName = request.getParameter("fullName");
        String role = request.getParameter("role");
        String phone = request.getParameter("phone");
        
        User newUser = new User();
        newUser.setUsername(username);
        newUser.setPassword(password);
        newUser.setEmail(email);
        newUser.setFullName(fullName);
        newUser.setRole(role);
        newUser.setPhone(phone);
        newUser.setActive(true);
        
        if (userDAO.createUser(newUser)) {
            response.sendRedirect("user-management?success=user_created");
        } else {
            response.sendRedirect("user-management?error=creation_failed");
        }
    }
    
    private void updateUser(HttpServletRequest request, HttpServletResponse response) 
            throws IOException {
        int userId = Integer.parseInt(request.getParameter("userId"));
        String email = request.getParameter("email");
        String fullName = request.getParameter("fullName");
        String phone = request.getParameter("phone");
        
        User user = userDAO.getUserById(userId);
        if (user != null) {
            user.setEmail(email);
            user.setFullName(fullName);
            user.setPhone(phone);
            
            if (userDAO.updateUser(user)) {
                response.sendRedirect("user-management?success=user_updated");
            } else {
                response.sendRedirect("user-management?error=update_failed");
            }
        }
    }
    
    private void deactivateUser(HttpServletRequest request, HttpServletResponse response) 
            throws IOException {
        int userId = Integer.parseInt(request.getParameter("userId"));
        
        if (userDAO.deactivateUser(userId)) {
            response.sendRedirect("user-management?success=user_deactivated");
        } else {
            response.sendRedirect("user-management?error=deactivation_failed");
        }
    }
    
    private void activateUser(HttpServletRequest request, HttpServletResponse response) 
            throws IOException {
        int userId = Integer.parseInt(request.getParameter("userId"));
        
        if (userDAO.activateUser(userId)) {
            response.sendRedirect("user-management?success=user_activated");
        } else {
            response.sendRedirect("user-management?error=activation_failed");
        }
    }
}
