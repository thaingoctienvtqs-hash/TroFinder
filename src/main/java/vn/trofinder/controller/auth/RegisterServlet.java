package vn.trofinder.controller.auth;

import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import vn.trofinder.model.bean.UserBean;
import vn.trofinder.model.bo.auth.AuthBO;
import vn.trofinder.util.CsrfUtil;
import vn.trofinder.util.WebUtil;

import java.io.IOException;
import java.sql.SQLException;
import java.util.Map;

@WebServlet("/register")
public final class RegisterServlet extends HttpServlet {
    private final AuthBO auth = new AuthBO();

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws IOException, ServletException {
        UserBean current = (UserBean) request.getSession().getAttribute(WebUtil.LOGGED_USER);
        if (current != null) {
            response.sendRedirect(request.getContextPath() + WebUtil.accountRoute(current));
            return;
        }
        showForm(request, response);
    }

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws IOException, ServletException {
        UserBean current = (UserBean) request.getSession(false).getAttribute(WebUtil.LOGGED_USER);
        if (current != null) {
            WebUtil.seeOther(request, response, WebUtil.accountRoute(current));
            return;
        }

        String fullName = request.getParameter("fullName");
        String email = request.getParameter("email");
        String phone = request.getParameter("phone");
        try {
            Map<String, String> errors = auth.register(fullName, email, request.getParameter("password"),
                    request.getParameter("confirmation"), phone);
            if (errors.isEmpty()) {
                request.getSession().setAttribute(WebUtil.FLASH_SUCCESS, "Đăng ký thành công. Hãy đăng nhập.");
                WebUtil.seeOther(request, response, "/login");
                return;
            }

            request.setAttribute("fullName", bounded(fullName, 100));
            request.setAttribute("email", bounded(email, 254));
            request.setAttribute("phone", bounded(phone, 16));
            request.setAttribute("fieldErrors", errors);
            response.setStatus(HttpServletResponse.SC_BAD_REQUEST);
            showForm(request, response);
        } catch (SQLException e) {
            WebUtil.databaseError(response, e);
        }
    }

    private void showForm(HttpServletRequest request, HttpServletResponse response)
            throws IOException, ServletException {
        request.setAttribute(CsrfUtil.TOKEN, CsrfUtil.ensureToken(request.getSession()));
        request.getRequestDispatcher("/WEB-INF/views/public/register.jsp").forward(request, response);
    }

    private String bounded(String value, int maxLength) {
        return value != null && value.length() <= maxLength ? value : "";
    }
}
