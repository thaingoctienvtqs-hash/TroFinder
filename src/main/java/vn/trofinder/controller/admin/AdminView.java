package vn.trofinder.controller.admin;

import jakarta.servlet.ServletException;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import vn.trofinder.model.bean.UserBean;
import vn.trofinder.model.bo.admin.AdminException;
import vn.trofinder.util.CsrfUtil;
import vn.trofinder.util.WebUtil;

import java.io.IOException;
import java.util.Map;

final class AdminView {
    private AdminView() { }

    static UserBean actor(HttpServletRequest request) {
        return (UserBean) request.getAttribute(WebUtil.LOGGED_USER);
    }

    static String single(HttpServletRequest request, String name) {
        String value = singleRaw(request, name);
        return value == null ? null : value.strip();
    }

    static String singleRaw(HttpServletRequest request, String name) {
        String[] values = request.getParameterValues(name);
        if (values == null) {
            return null;
        }
        if (values.length != 1) {
            throw new IllegalArgumentException(name);
        }
        return values[0];
    }

    static String text(HttpServletRequest request, String name) {
        String value = single(request, name);
        return value == null ? "" : value;
    }

    static int positive(String value) {
        if (value == null || !value.matches("[0-9]{1,10}")) {
            throw new IllegalArgumentException("positive number");
        }
        int id = Integer.parseInt(value);
        if (id <= 0) {
            throw new IllegalArgumentException("positive number");
        }
        return id;
    }

    static int page(HttpServletRequest request) {
        String value = single(request, "page");
        return value == null ? 1 : positive(value);
    }

    static void forward(HttpServletRequest request, HttpServletResponse response, String nav, String view)
            throws ServletException, IOException {
        var session = request.getSession(false);
        request.setAttribute("activeWorkspaceNav", nav);
        request.setAttribute("accountArea", "Admin");
        request.setAttribute(CsrfUtil.TOKEN, CsrfUtil.ensureToken(session));
        Object flash = session.getAttribute(WebUtil.FLASH_SUCCESS);
        if (flash != null) {
            request.setAttribute(WebUtil.FLASH_SUCCESS, flash);
            session.removeAttribute(WebUtil.FLASH_SUCCESS);
        }
        request.getRequestDispatcher("/WEB-INF/views/admin/" + view + ".jsp").forward(request, response);
    }

    static void success(HttpServletRequest request, HttpServletResponse response, String route, String message) {
        request.getSession(false).setAttribute(WebUtil.FLASH_SUCCESS, message);
        WebUtil.seeOther(request, response, route);
    }

    static void fieldError(HttpServletRequest request, HttpServletResponse response, AdminException error) {
        response.setStatus(error.getStatus());
        request.setAttribute("fieldErrors", Map.of(error.getField(), error.getMessage()));
    }
}
