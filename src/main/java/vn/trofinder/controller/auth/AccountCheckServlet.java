package vn.trofinder.controller.auth;

import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import vn.trofinder.util.CsrfUtil;

import java.io.IOException;

@WebServlet("/user/account")
public final class AccountCheckServlet extends HttpServlet {
    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws IOException, ServletException {
        request.setAttribute("accountArea", "User");
        request.setAttribute(CsrfUtil.TOKEN, CsrfUtil.ensureToken(request.getSession(false)));
        request.getRequestDispatcher("/WEB-INF/views/auth/account-check.jsp").forward(request, response);
    }
}
