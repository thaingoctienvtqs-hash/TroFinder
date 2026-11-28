package vn.trofinder.controller.publicroom;

import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import vn.trofinder.model.bo.catalog.CatalogBO;
import vn.trofinder.model.bo.publicroom.PublicRoomBO;
import vn.trofinder.util.WebUtil;

import java.io.IOException;
import java.sql.SQLException;
import java.util.Set;

@WebServlet("/home")
public final class HomeServlet extends HttpServlet {
    private final CatalogBO catalog = new CatalogBO();
    private final PublicRoomBO rooms = new PublicRoomBO();

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws IOException, ServletException {
        try {
            request.setAttribute("areas", catalog.findAllAreas());
            request.setAttribute("latestRooms", rooms.latest(6));
        } catch (SQLException error) {
            WebUtil.databaseError(response, error);
            return;
        }
        request.setAttribute("favoriteRoomIds", Set.of());
        request.getRequestDispatcher("/WEB-INF/views/public/home.jsp").forward(request, response);
    }
}
