package com.food.dao;

import java.sql.SQLException;
import com.food.model.User;

public interface UserDAO {

    // REGISTRATION

    boolean registerUser(User user);


    // LOGIN

    User loginUser(String email, String password);


    // GET USER DETAILS

    User getUserById(int userId);


    // UPDATE USER

    boolean updateUser(User user);


    // UPDATE LAST LOGIN

    boolean updateLastLogin(int userId);


    // CUSTOMER PROFILE MANAGEMENT

    boolean isEmailTaken(String email, int userId);


    boolean updateCustomerProfile(
        int userId,
        String username,
        String email,
        String address
    );


    // UPDATE DELIVERY ADDRESS

    boolean updateAddress(
        int userId,
        String address
    );


    // VERIFY CURRENT PASSWORD

    boolean verifyCurrentPassword(
        int userId,
        String currentPassword
    );


    // CHANGE PASSWORD

    boolean changePassword(
        int userId,
        String currentPassword,
        String newPassword
    ) throws SQLException;


    // CHECK DUPLICATE EMAIL

    boolean isEmailExists(
        String email,
        int userId
    );

}