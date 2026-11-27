package vn.trofinder.util;

import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import vn.trofinder.model.bean.UserBean;

import java.io.IOException;
import java.sql.SQLException;
import java.util.logging.Logger;

public final class WebUtil {
    public static final String LOGGED_USER = "loggedUser";
    public static final String FLASH_SUCCESS = "flashSuccess";
    private static final Logger LOG = Logger.getLogger(WebUtil.class.getName());

    private WebUtil() { }

    public static String accountRoute(UserBean user) {
        return user.getRole() == UserBean.Role.ADMIN ? "/admin/dashboard" : "/user/account";
    }

    public static void seeOther(HttpServletRequest request, HttpServletResponse response, String path) {
        response.setStatus(HttpServletResponse.SC_SEE_OTHER);
        response.setHeader("Location", request.getContextPath() + path);
    }

    public static void databaseError(HttpServletResponse response, SQLException error) throws IOException {
        LOG.warning(() -> "Database operation failed (" + error.getClass().getSimpleName() + ")");
        response.sendError(HttpServletResponse.SC_INTERNAL_SERVER_ERROR);
    }
}
