package com.lca.listener;

import com.lca.dao.UserDAO;
import com.lca.model.User;

import javax.servlet.annotation.WebListener;
import javax.servlet.http.HttpSession;
import javax.servlet.http.HttpSessionEvent;
import javax.servlet.http.HttpSessionListener;

/**
 * SessionCleanupListener
 *
 * Listens for session destruction events (timeout OR explicit invalidation).
 * When a session ends, it resets the is_logged_in flag in the DB so the
 * user can log in again from a new browser/tab without being blocked.
 */
@WebListener
public class SessionCleanupListener implements HttpSessionListener {

    private final UserDAO userDAO = new UserDAO();

    @Override
    public void sessionCreated(HttpSessionEvent se) {
        // nothing to do on creation
    }

    @Override
    public void sessionDestroyed(HttpSessionEvent se) {
        HttpSession session = se.getSession();
        try {
            User user = (User) session.getAttribute("user");
            if (user != null) {
                // Reset the DB flag so the account is unlocked for next login
                userDAO.setLoggedIn(user.getUserId(), false);
            }
        } catch (Exception e) {
            // Log but do not rethrow — listener must not crash Tomcat's cleanup
            System.err.println("[SessionCleanupListener] Failed to reset is_logged_in: " + e.getMessage());
        }
    }
}
