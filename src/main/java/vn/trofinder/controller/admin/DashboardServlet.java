package vn.trofinder.controller.admin;

import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import vn.trofinder.util.CsrfUtil;

import java.io.IOException;

@WebServlet("/admin/dashboard")
public final class DashboardServlet extends HttpServlet {
    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws IOException, ServletException {
        // Module C extends this handler when the dashboard is implemented.
        request.setAttribute("accountArea", "Admin");
        request.setAttribute(CsrfUtil.TOKEN, CsrfUtil.ensureToken(request.getSession(false)));
        request.getRequestDispatcher("/WEB-INF/views/auth/account-check.jsp").forward(request, response);
    }
}
