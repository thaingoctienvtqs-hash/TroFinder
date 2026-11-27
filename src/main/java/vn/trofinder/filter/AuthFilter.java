package vn.trofinder.filter;

import jakarta.servlet.Filter;
import jakarta.servlet.FilterChain;
import jakarta.servlet.ServletException;
import jakarta.servlet.ServletRequest;
import jakarta.servlet.ServletResponse;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;
import vn.trofinder.model.bean.UserBean;
import vn.trofinder.model.bo.auth.AuthBO;
import vn.trofinder.util.WebUtil;

import java.io.IOException;
import java.sql.SQLException;

public final class AuthFilter implements Filter {
    private final AuthBO auth = new AuthBO();

    @Override
    public void doFilter(ServletRequest req, ServletResponse res, FilterChain chain)
            throws IOException, ServletException {
        HttpServletRequest request = (HttpServletRequest) req;
        HttpServletResponse response = (HttpServletResponse) res;
        String path = request.getServletPath();
        boolean adminPath = path.equals("/admin") || path.startsWith("/admin/");
        boolean userPath = path.equals("/user") || path.startsWith("/user/");
        boolean logout = path.equals("/logout");

        HttpSession session = request.getSession(false);
        UserBean current = session == null ? null : (UserBean) session.getAttribute(WebUtil.LOGGED_USER);
        if (current != null) {
            try {
                // Allow a session to be ended even when the database is unavailable.
                if (!logout) {
                    // Observe the current DB state. A lock lifted between requests is not recorded in the session.
                    current = auth.findActiveUser(current.getId()).orElse(null);
                    if (current == null) {
                        session.invalidate();
                    } else {
                        session.setAttribute(WebUtil.LOGGED_USER, current);
                    }
                }
            } catch (SQLException e) {
                WebUtil.databaseError(response, e);
                return;
            }
        }

        if (adminPath || userPath || logout || path.equals("/login") || path.equals("/register") || current != null) {
            response.setHeader("Cache-Control", "no-store");
        }

        if (current == null && (adminPath || userPath || logout)) {
            response.sendRedirect(request.getContextPath() + "/login");
            return;
        }
        if ((adminPath && current.getRole() != UserBean.Role.ADMIN)
                || (userPath && current.getRole() != UserBean.Role.USER)) {
            response.sendError(HttpServletResponse.SC_FORBIDDEN);
            return;
        }
        request.setAttribute(WebUtil.LOGGED_USER, current);
        chain.doFilter(request, response);
    }
}
