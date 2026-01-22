package com.dao;

import com.model.User;
import com.util.DatabaseUtil;
import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.util.ArrayList;
import java.util.List;
import java.util.logging.Level;
import java.util.logging.Logger;

public class UserDAO {
    private static final Logger LOGGER = Logger.getLogger(UserDAO.class.getName());
    
    public User authenticate(String username, String password) {
        // First try demo users for immediate functionality
        User demoUser = authenticateDemoUser(username, password);
        if (demoUser != null) {
            return demoUser;
        }
        
        // Then try database authentication
        String sql = "SELECT * FROM users WHERE username = ? AND password = ? AND active = true";
        try (Connection conn = DatabaseUtil.getConnection();
             PreparedStatement stmt = conn.prepareStatement(sql)) {
            
            stmt.setString(1, username);
            stmt.setString(2, password);
            
            try (ResultSet rs = stmt.executeQuery()) {
                if (rs.next()) {
                    User user = new User();
                    user.setUserId(rs.getInt("user_id"));
                    user.setUsername(rs.getString("username"));
                    user.setEmail(rs.getString("email"));
                    user.setFullName(rs.getString("full_name"));
                    user.setRole(rs.getString("role"));
                    user.setPhone(rs.getString("phone"));
                    user.setActive(rs.getBoolean("active"));
                    return user;
                }
            }
        } catch (SQLException e) {
            LOGGER.log(Level.SEVERE, "Error authenticating user: " + username, e);
        }
        return null;
    }
    
    private User authenticateDemoUser(String username, String password) {
        // Demo users for immediate functionality
        switch (username) {
            case "admin":
                if ("admin123".equals(password)) {
                    return createDemoUser(1, "admin", "System Administrator", "admin@court.gov", "ADMIN", "+1-555-0001");
                }
                break;
            case "judge1":
            case "judge.smith":
                if ("judge123".equals(password) || "smith123".equals(password)) {
                    return createDemoUser(2, "judge.smith", "Justice Smith", "judge.smith@court.gov", "JUDGE", "+1-555-0002");
                }
                break;
            case "judge2":
            case "judge.johnson":
                if ("judge123".equals(password) || "johnson123".equals(password)) {
                    return createDemoUser(3, "judge.johnson", "Justice Johnson", "judge.johnson@court.gov", "JUDGE", "+1-555-0003");
                }
                break;
            case "judge.williams":
                if ("williams123".equals(password)) {
                    return createDemoUser(4, "judge.williams", "Justice Williams", "judge.williams@court.gov", "JUDGE", "+1-555-0004");
                }
                break;
            case "clerk1":
            case "john.clerk":
                if ("clerk123".equals(password)) {
                    return createDemoUser(5, "john.clerk", "John Clerk", "john.clerk@court.gov", "CLERK", "+1-555-0005");
                }
                break;
            case "clerk2":
            case "mary.clerk":
                if ("clerk123".equals(password)) {
                    return createDemoUser(6, "mary.clerk", "Mary Johnson", "mary.clerk@court.gov", "CLERK", "+1-555-0006");
                }
                break;
            case "lawyer1":
            case "sarah.lawyer":
                if ("lawyer123".equals(password)) {
                    return createDemoUser(7, "sarah.lawyer", "Sarah Lawyer", "sarah.lawyer@lawfirm.com", "LAWYER", "+1-555-0007");
                }
                break;
            case "lawyer2":
            case "david.lawyer":
                if ("lawyer123".equals(password)) {
                    return createDemoUser(8, "david.lawyer", "David Attorney", "david.lawyer@lawfirm.com", "LAWYER", "+1-555-0008");
                }
                break;
            case "citizen1":
            case "mike.citizen":
                if ("citizen123".equals(password)) {
                    return createDemoUser(9, "mike.citizen", "Mike Citizen", "mike.citizen@email.com", "CITIZEN", "+1-555-0009");
                }
                break;
            case "citizen2":
            case "jane.citizen":
                if ("citizen123".equals(password)) {
                    return createDemoUser(10, "jane.citizen", "Jane Citizen", "jane.citizen@email.com", "CITIZEN", "+1-555-0010");
                }
                break;
        }
        return null;
    }
    
    private User createDemoUser(int id, String username, String fullName, String email, String role, String phone) {
        User user = new User();
        user.setUserId(id);
        user.setUsername(username);
        user.setFullName(fullName);
        user.setEmail(email);
        user.setRole(role);
        user.setPhone(phone);
        user.setActive(true);
        return user;
    }
    
    public boolean usernameExists(String username) {
        String sql = "SELECT COUNT(*) FROM users WHERE username = ?";
        try (Connection conn = DatabaseUtil.getConnection();
             PreparedStatement stmt = conn.prepareStatement(sql)) {
            
            stmt.setString(1, username);
            
            try (ResultSet rs = stmt.executeQuery()) {
                if (rs.next()) {
                    return rs.getInt(1) > 0;
                }
            }
        } catch (SQLException e) {
            LOGGER.log(Level.SEVERE, "Error checking username existence: " + username, e);
        }
        return false;
    }
    
    public boolean createUser(User user) {
        String sql = "INSERT INTO users (username, password, email, full_name, role, phone, active) VALUES (?, ?, ?, ?, ?, ?, ?)";
        try (Connection conn = DatabaseUtil.getConnection();
             PreparedStatement stmt = conn.prepareStatement(sql)) {
            
            stmt.setString(1, user.getUsername());
            stmt.setString(2, user.getPassword());
            stmt.setString(3, user.getEmail());
            stmt.setString(4, user.getFullName());
            stmt.setString(5, user.getRole());
            stmt.setString(6, user.getPhone());
            stmt.setBoolean(7, user.isActive());
            
            return stmt.executeUpdate() > 0;
        } catch (SQLException e) {
            LOGGER.log(Level.SEVERE, "Error creating user: " + user.getUsername(), e);
        }
        return false;
    }
    
    public List<User> getUsersByRole(String role) {
        List<User> users = new ArrayList<>();
        
        // Add demo users first
        if ("JUDGE".equals(role)) {
            users.add(createDemoUser(2, "judge.smith", "Justice Smith", "judge.smith@court.gov", "JUDGE", "+1-555-0002"));
            users.add(createDemoUser(3, "judge.johnson", "Justice Johnson", "judge.johnson@court.gov", "JUDGE", "+1-555-0003"));
            users.add(createDemoUser(4, "judge.williams", "Justice Williams", "judge.williams@court.gov", "JUDGE", "+1-555-0004"));
        }
        
        // Then try database
        String sql = "SELECT * FROM users WHERE role = ? AND active = true";
        try (Connection conn = DatabaseUtil.getConnection();
             PreparedStatement stmt = conn.prepareStatement(sql)) {
            
            stmt.setString(1, role);
            
            try (ResultSet rs = stmt.executeQuery()) {
                while (rs.next()) {
                    User user = new User();
                    user.setUserId(rs.getInt("user_id"));
                    user.setUsername(rs.getString("username"));
                    user.setFullName(rs.getString("full_name"));
                    user.setEmail(rs.getString("email"));
                    user.setRole(rs.getString("role"));
                    users.add(user);
                }
            }
        } catch (SQLException e) {
            LOGGER.log(Level.SEVERE, "Error getting users by role: " + role, e);
        }
        return users;
    }
    
    public User getUserById(int userId) {
        // First check demo users matching database
        switch (userId) {
            case 1: return createDemoUser(1, "admin", "System Administrator", "admin@court.gov", "ADMIN", "+1-555-0001");
            case 2: return createDemoUser(2, "judge.smith", "Justice Smith", "judge.smith@court.gov", "JUDGE", "+1-555-0002");
            case 3: return createDemoUser(3, "judge.johnson", "Justice Johnson", "judge.johnson@court.gov", "JUDGE", "+1-555-0003");
            case 4: return createDemoUser(4, "judge.williams", "Justice Williams", "judge.williams@court.gov", "JUDGE", "+1-555-0004");
            case 5: return createDemoUser(5, "john.clerk", "John Clerk", "john.clerk@court.gov", "CLERK", "+1-555-0005");
            case 6: return createDemoUser(6, "mary.clerk", "Mary Johnson", "mary.clerk@court.gov", "CLERK", "+1-555-0006");
            case 7: return createDemoUser(7, "sarah.lawyer", "Sarah Lawyer", "sarah.lawyer@lawfirm.com", "LAWYER", "+1-555-0007");
            case 8: return createDemoUser(8, "david.lawyer", "David Attorney", "david.lawyer@lawfirm.com", "LAWYER", "+1-555-0008");
            case 9: return createDemoUser(9, "mike.citizen", "Mike Citizen", "mike.citizen@email.com", "CITIZEN", "+1-555-0009");
            case 10: return createDemoUser(10, "jane.citizen", "Jane Citizen", "jane.citizen@email.com", "CITIZEN", "+1-555-0010");
        }
        
        // Then try database
        String sql = "SELECT * FROM users WHERE user_id = ?";
        try (Connection conn = DatabaseUtil.getConnection();
             PreparedStatement stmt = conn.prepareStatement(sql)) {
            
            stmt.setInt(1, userId);
            
            try (ResultSet rs = stmt.executeQuery()) {
                if (rs.next()) {
                    User user = new User();
                    user.setUserId(rs.getInt("user_id"));
                    user.setUsername(rs.getString("username"));
                    user.setFullName(rs.getString("full_name"));
                    user.setEmail(rs.getString("email"));
                    user.setRole(rs.getString("role"));
                    user.setPhone(rs.getString("phone"));
                    return user;
                }
            }
        } catch (SQLException e) {
            LOGGER.log(Level.SEVERE, "Error getting user by ID: " + userId, e);
        }
        return null;
    }
    
    public boolean updateUser(User user) {
        String sql = "UPDATE users SET full_name = ?, email = ?, phone = ? WHERE user_id = ?";
        try (Connection conn = DatabaseUtil.getConnection();
             PreparedStatement stmt = conn.prepareStatement(sql)) {
            
            stmt.setString(1, user.getFullName());
            stmt.setString(2, user.getEmail());
            stmt.setString(3, user.getPhone());
            stmt.setInt(4, user.getUserId());
            
            return stmt.executeUpdate() > 0;
        } catch (SQLException e) {
            LOGGER.log(Level.SEVERE, "Error updating user: " + user.getUserId(), e);
        }
        return false;
    }
    
    public boolean updatePassword(int userId, String newPassword) {
        String sql = "UPDATE users SET password = ? WHERE user_id = ?";
        try (Connection conn = DatabaseUtil.getConnection();
             PreparedStatement stmt = conn.prepareStatement(sql)) {
            
            stmt.setString(1, newPassword);
            stmt.setInt(2, userId);
            
            return stmt.executeUpdate() > 0;
        } catch (SQLException e) {
            LOGGER.log(Level.SEVERE, "Error updating password for user: " + userId, e);
        }
        return false;
    }
    
    public List<User> getAllUsers() {
        List<User> users = new ArrayList<>();
        String sql = "SELECT * FROM users ORDER BY user_id DESC";
        try (Connection conn = DatabaseUtil.getConnection();
             PreparedStatement stmt = conn.prepareStatement(sql)) {
            
            try (ResultSet rs = stmt.executeQuery()) {
                while (rs.next()) {
                    User user = new User();
                    user.setUserId(rs.getInt("user_id"));
                    user.setUsername(rs.getString("username"));
                    user.setFullName(rs.getString("full_name"));
                    user.setEmail(rs.getString("email"));
                    user.setRole(rs.getString("role"));
                    user.setPhone(rs.getString("phone"));
                    user.setActive(rs.getBoolean("active"));
                    users.add(user);
                }
            }
        } catch (SQLException e) {
            LOGGER.log(Level.SEVERE, "Error getting all users", e);
        }
        return users;
    }
    
    public boolean deactivateUser(int userId) {
        String sql = "UPDATE users SET active = false WHERE user_id = ?";
        try (Connection conn = DatabaseUtil.getConnection();
             PreparedStatement stmt = conn.prepareStatement(sql)) {
            
            stmt.setInt(1, userId);
            return stmt.executeUpdate() > 0;
        } catch (SQLException e) {
            LOGGER.log(Level.SEVERE, "Error deactivating user: " + userId, e);
        }
        return false;
    }
    
    public boolean activateUser(int userId) {
        String sql = "UPDATE users SET active = true WHERE user_id = ?";
        try (Connection conn = DatabaseUtil.getConnection();
             PreparedStatement stmt = conn.prepareStatement(sql)) {
            
            stmt.setInt(1, userId);
            return stmt.executeUpdate() > 0;
        } catch (SQLException e) {
            LOGGER.log(Level.SEVERE, "Error activating user: " + userId, e);
        }
        return false;
    }
}
