package com.food.daoimpl;


import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.sql.Timestamp;
import com.food.util.PasswordSecurity;


//import org.mindrot.jbcrypt.BCrypt;

import com.food.dao.UserDAO;
import com.food.model.User;
import com.food.util.DBConnection;

public class UserDAOImpl implements UserDAO {

    // 1. REGISTER USER

	@Override
	public boolean registerUser(User user) {

	    String query = "INSERT INTO `user` "
	            + "(Username, Password, Email, Address, Role) "
	            + "VALUES (?, ?, ?, ?, ?)";

	    String hashedPassword =
	            PasswordSecurity.hashPassword(user.getPassword());

	    try (Connection con = DBConnection.getConnection();

	         PreparedStatement ps = con.prepareStatement(query)) {

	        ps.setString(1, user.getUsername());

	        ps.setString(2, hashedPassword);

	        ps.setString(3, user.getEmail());

	        ps.setString(4, user.getAddress());

	        ps.setString(5, "CUSTOMER");

	        int rowsAffected = ps.executeUpdate();

	        if (rowsAffected == 1) {

	            System.out.println("Registration Successful!");

	            return true;
	        }

	        return false;

	    } catch (SQLException e) {

	        System.err.println("Registration Failed!");

	        System.err.println("SQL State: " + e.getSQLState());

	        System.err.println("Error Code: " + e.getErrorCode());

	        e.printStackTrace();

	        return false;
	    }
	}

    // 2. LOGIN USER
	@Override
	public User loginUser(
	        String email,
	        String password) {

	    String query =
	        "SELECT * FROM `user` "
	        + "WHERE Email = ? "
	        + "AND Role = 'CUSTOMER'";

	    User authenticatedUser = null;

	    try (Connection con = DBConnection.getConnection();

	         PreparedStatement ps =
	             con.prepareStatement(query)) {

	        ps.setString(1, email);

	        try (ResultSet rs = ps.executeQuery()) {

	            if (rs.next()) {

	                String storedPassword =
	                    rs.getString("Password");

	                if (PasswordSecurity.verifyPassword(
	                        password, storedPassword)) {

	                    authenticatedUser = mapUser(rs);
	                }
	            }
	        }

	    } catch (SQLException e) {

	        e.printStackTrace();

	        return null;
	    }

	    if (authenticatedUser != null) {

	        updateLastLogin(
	            authenticatedUser.getUserId()
	        );
	    }

	    return authenticatedUser;
	}


    // 3. GET USER BY ID
    @Override
    public User getUserById(int userId) {

        String query = "SELECT * FROM `user` WHERE UserID = ?";

        try (Connection con = DBConnection.getConnection();
             PreparedStatement ps = con.prepareStatement(query)) {

            ps.setInt(1, userId);

            try (ResultSet rs = ps.executeQuery()) {

                if (rs.next()) {
                    return mapUser(rs);
                }
            }

        } catch (SQLException e) {
            e.printStackTrace();
        }

        return null;
    }


    // 4. UPDATE USER PROFILE
    @Override
    public boolean updateUser(User user) {

        String query = "UPDATE `user` SET "
                     + "Username = ?, "
                     + "Email = ?, "
                     + "Address = ? "
                     + "WHERE UserID = ? "
                     + "AND Role = 'CUSTOMER'";

        try (Connection con = DBConnection.getConnection();
             PreparedStatement ps = con.prepareStatement(query)) {

            ps.setString(1, user.getUsername());
            ps.setString(2, user.getEmail());
            ps.setString(3, user.getAddress());
            ps.setInt(4, user.getUserId());

            return ps.executeUpdate() > 0;

        } catch (SQLException e) {

            e.printStackTrace();
        }

        return false;
    }


    // 5. UPDATE LAST LOGIN
    @Override
    public boolean updateLastLogin(int userId) {

        String query = "UPDATE `user` "
                + "SET LastLoginDate = CURRENT_TIMESTAMP "
                + "WHERE UserID = ?";

        try (Connection con = DBConnection.getConnection();
             PreparedStatement ps = con.prepareStatement(query)) {

            ps.setInt(1, userId);

            return ps.executeUpdate() > 0;

        } catch (SQLException e) {
            e.printStackTrace();
        }

        return false;
    }
    
 // 6. CHECK DUPLICATE EMAIL

    @Override
    public boolean isEmailTaken(String email, int userId) {

        String query = "SELECT UserID FROM `user` "
                + "WHERE Email = ? AND UserID <> ?";

        try (Connection con = DBConnection.getConnection();
             PreparedStatement ps = con.prepareStatement(query)) {

            ps.setString(1, email);
            ps.setInt(2, userId);

            try (ResultSet rs = ps.executeQuery()) {

                return rs.next();
            }

        } catch (SQLException e) {

            e.printStackTrace();

            // Prevent update if validation fails
            return true;
        }
    }
 // 7. UPDATE CUSTOMER PROFILE

    @Override
    public boolean updateCustomerProfile(
            int userId,
            String username,
            String email,
            String address) {

        String query = "UPDATE `user` SET "
                + "Username = ?, Email = ?, Address = ? "
                + "WHERE UserID = ? "
                + "AND Role = 'CUSTOMER'";

        try (Connection con = DBConnection.getConnection();
             PreparedStatement ps = con.prepareStatement(query)) {

            ps.setString(1, username);
            ps.setString(2, email);
            ps.setString(3, address);
            ps.setInt(4, userId);

            return ps.executeUpdate() > 0;

        } catch (SQLException e) {

            e.printStackTrace();
        }

        return false;
    }
 // 8. UPDATE DELIVERY ADDRESS

    @Override
    public boolean updateAddress(int userId, String address) {

        String query = "UPDATE `user` "
                + "SET Address = ? "
                + "WHERE UserID = ? "
                + "AND Role = 'CUSTOMER'";

        try (Connection con = DBConnection.getConnection();
             PreparedStatement ps = con.prepareStatement(query)) {

            ps.setString(1, address);
            ps.setInt(2, userId);

            return ps.executeUpdate() > 0;

        } catch (SQLException e) {

            e.printStackTrace();
        }

        return false;
    }
 // 9. VERIFY CURRENT PASSWORD

    @Override
    public boolean verifyCurrentPassword(
            int userId,
            String currentPassword) {

        String query =
            "SELECT Password FROM `user` "
            + "WHERE UserID = ? "
            + "AND Role = 'CUSTOMER'";

        try (Connection con = DBConnection.getConnection();

             PreparedStatement ps =
                 con.prepareStatement(query)) {

            ps.setInt(1, userId);

            try (ResultSet rs = ps.executeQuery()) {

                if (rs.next()) {

                    return PasswordSecurity.verifyPassword(
                        currentPassword,
                        rs.getString("Password")
                    );
                }
            }

        } catch (SQLException e) {

            e.printStackTrace();
        }

        return false;
    }
 // 10. CHANGE CUSTOMER PASSWORD

 // CHANGE CUSTOMER PASSWORD

    @Override
    public boolean changePassword(
            int userId,
            String currentPassword,
            String newPassword) throws SQLException {

        String selectQuery =
            "SELECT Password FROM `user` "
            + "WHERE UserID = ? "
            + "AND Role = 'CUSTOMER'";

        String updateQuery =
            "UPDATE `user` SET Password = ? "
            + "WHERE UserID = ? "
            + "AND BINARY Password = BINARY ? "
            + "AND Role = 'CUSTOMER'";

        try (Connection con =
                DBConnection.getConnection()) {

            String storedPassword;

            // Retrieve existing password hash

            try (PreparedStatement ps =
                    con.prepareStatement(selectQuery)) {

                ps.setInt(1, userId);

                try (ResultSet rs = ps.executeQuery()) {

                    if (!rs.next()) {
                        return false;
                    }

                    storedPassword =
                        rs.getString("Password");
                }
            }

            // Verify current password

            if (!PasswordSecurity.verifyPassword(
                    currentPassword, storedPassword)) {

                return false;
            }

            // Prevent reuse of current password

            if (PasswordSecurity.verifyPassword(
                    newPassword, storedPassword)) {

                return false;
            }

            // Generate new hash with a fresh salt

            String newHash =
                PasswordSecurity.hashPassword(
                    newPassword
                );

            // Update only if password has not changed

            try (PreparedStatement ps =
                    con.prepareStatement(updateQuery)) {

                ps.setString(1, newHash);

                ps.setInt(2, userId);

                ps.setString(3, storedPassword);

                return ps.executeUpdate() == 1;
            }
        }
    }

    // COMMON METHOD TO CONVERT RESULTSET INTO USER OBJECT
    private User mapUser(ResultSet rs) throws SQLException {

        User user = new User();

        user.setUserId(rs.getInt("UserID"));
        user.setUsername(rs.getString("Username"));
        user.setEmail(rs.getString("Email"));
        user.setAddress(rs.getString("Address"));
        user.setRole(rs.getString("Role"));
        user.setCreatedDate(rs.getTimestamp("CreatedDate"));
        user.setLastLoginDate(rs.getTimestamp("LastLoginDate"));

        // Do not expose the stored password hash
        user.setPassword(null);

        return user;
    }
    @Override
    public boolean isEmailExists(String email, int userId) {

        String query = "SELECT UserID FROM `user` "
                     + "WHERE Email = ? AND UserID <> ?";

        try (Connection con = DBConnection.getConnection();
             PreparedStatement ps = con.prepareStatement(query)) {

            ps.setString(1, email);
            ps.setInt(2, userId);

            try (ResultSet rs = ps.executeQuery()) {

                return rs.next();
            }

        } catch (SQLException e) {

            throw new IllegalStateException(
                "Unable to verify email address", e
            );
        }
    }
    
    
 
}