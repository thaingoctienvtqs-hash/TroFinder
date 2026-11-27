package vn.trofinder.controller.auth;

import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;
import vn.trofinder.model.bean.UserBean;
import vn.trofinder.model.bo.auth.AuthBO;
import vn.trofinder.util.CsrfUtil;
import vn.trofinder.util.WebUtil;

import java.io.IOException;
import java.sql.SQLException;

@WebServlet("/login")
public final class LoginServlet extends HttpServlet {
    private final AuthBO auth = new AuthBO();

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws IOException, ServletException {
        HttpSession session = request.getSession();
        UserBean current = (UserBean) session.getAttribute(WebUtil.LOGGED_USER);
        if (current != null) {
            response.sendRedirect(request.getContextPath() + WebUtil.accountRoute(current));
            return;
        }
        request.setAttribute(WebUtil.FLASH_SUCCESS, session.getAttribute(WebUtil.FLASH_SUCCESS));
        session.removeAttribute(WebUtil.FLASH_SUCCESS);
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

        String email = request.getParameter("email");
        try {
            UserBean user = auth.login(email, request.getParameter("password")).orElse(null);
            if (user == null) {
                request.setAttribute("email", email != null && email.length() <= 254 ? email : "");
                request.setAttribute("error", "Email hoặc mật khẩu không đúng, hoặc tài khoản không hoạt động.");
                response.setStatus(HttpServletResponse.SC_BAD_REQUEST);
                showForm(request, response);
                return;
            }

            request.getSession(false).invalidate();
            HttpSession session = request.getSession(true);
            session.setAttribute(WebUtil.LOGGED_USER, user);
            CsrfUtil.ensureToken(session);
            WebUtil.seeOther(request, response, WebUtil.accountRoute(user));
        } catch (SQLException e) {
            WebUtil.databaseError(response, e);
        }
    }

    private void showForm(HttpServletRequest request, HttpServletResponse response)
            throws IOException, ServletException {
        request.setAttribute(CsrfUtil.TOKEN, CsrfUtil.ensureToken(request.getSession()));
        request.getRequestDispatcher("/WEB-INF/views/public/login.jsp").forward(request, response);
    }
}
