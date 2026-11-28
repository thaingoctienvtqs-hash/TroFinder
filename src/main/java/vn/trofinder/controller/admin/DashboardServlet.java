package vn.trofinder.controller.admin;

import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import vn.trofinder.model.bo.admin.StatsBO;
import vn.trofinder.util.WebUtil;

import java.io.IOException;
import java.sql.SQLException;

@WebServlet("/admin/dashboard")
public final class DashboardServlet extends HttpServlet {
    private final StatsBO stats = new StatsBO();

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws IOException, ServletException {
        try {
            var dashboard = stats.load();
            request.setAttribute("stats", dashboard.stats());
            request.setAttribute("pendingRooms", dashboard.pendingRooms());
            AdminView.forward(request, response, "dashboard", "dashboard");
        } catch (SQLException error) {
            WebUtil.databaseError(response, error);
        }
    }
}
