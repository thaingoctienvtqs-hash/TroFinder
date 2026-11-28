package vn.trofinder.controller.user;

import jakarta.servlet.ServletException;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import vn.trofinder.model.bean.UserBean;
import vn.trofinder.util.CsrfUtil;
import vn.trofinder.util.WebUtil;

import java.io.IOException;

final class UserView {
    private UserView() { }

    static UserBean actor(HttpServletRequest request) {
        return (UserBean) request.getAttribute(WebUtil.LOGGED_USER);
    }

    static String parameter(HttpServletRequest request, String name) {
        String[] values = request.getParameterValues(name);
        if (values == null) {
            return "";
        }
        if (values.length != 1) {
            throw new IllegalArgumentException(name);
        }
        return values[0];
    }

    static int positive(String value) {
        if (!value.matches("[0-9]{1,10}")) {
            throw new IllegalArgumentException();
        }
        int number = Integer.parseInt(value);
        if (number < 1) {
            throw new IllegalArgumentException();
        }
        return number;
    }

    static void forward(HttpServletRequest request, HttpServletResponse response, String item, String view)
            throws IOException, ServletException {
        var session = request.getSession(false);
        request.setAttribute("accountArea", "User");
        request.setAttribute("activeWorkspaceNav", item);
        request.setAttribute(CsrfUtil.TOKEN, CsrfUtil.ensureToken(session));
        Object flash = session.getAttribute(WebUtil.FLASH_SUCCESS);
        if (flash != null) {
            session.removeAttribute(WebUtil.FLASH_SUCCESS);
            request.setAttribute(WebUtil.FLASH_SUCCESS, flash);
        }
        request.getRequestDispatcher("/WEB-INF/views/user/" + view + ".jsp").forward(request, response);
    }

    static void success(HttpServletRequest request, HttpServletResponse response, String path, String message) {
        if (message != null) {
            request.getSession(false).setAttribute(WebUtil.FLASH_SUCCESS, message);
        }
        WebUtil.seeOther(request, response, path);
    }
}
