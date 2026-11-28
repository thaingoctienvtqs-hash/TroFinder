package vn.trofinder.controller.publicroom;

import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import vn.trofinder.model.bean.RoomCardBean;
import vn.trofinder.model.bo.catalog.CatalogBO;
import vn.trofinder.model.bo.publicroom.PublicRoomBO;
import vn.trofinder.util.WebUtil;

import java.io.IOException;
import java.sql.SQLException;

@WebServlet("/home")
public final class HomeServlet extends HttpServlet {
    private final CatalogBO catalog = new CatalogBO();
    private final PublicRoomBO rooms = new PublicRoomBO();

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws IOException, ServletException {
        try {
            request.setAttribute("areas", catalog.findAllAreas());
            var latest = rooms.latest(6);
            request.setAttribute("latestRooms", latest);
            PublicFavoriteView.prepare(request, latest.stream().map(RoomCardBean::getId).toList());
        } catch (SQLException error) {
            WebUtil.databaseError(response, error);
            return;
        }
        request.getRequestDispatcher("/WEB-INF/views/public/home.jsp").forward(request, response);
    }
}
