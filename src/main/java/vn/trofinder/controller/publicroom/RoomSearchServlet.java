package vn.trofinder.controller.publicroom;

import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import vn.trofinder.model.bean.RoomCardBean;
import vn.trofinder.model.bean.RoomFilterBean;
import vn.trofinder.model.bo.catalog.CatalogBO;
import vn.trofinder.model.bo.publicroom.PublicRoomBO;
import vn.trofinder.util.WebUtil;

import java.io.IOException;
import java.sql.SQLException;

@WebServlet("/rooms")
public final class RoomSearchServlet extends HttpServlet {
    private final CatalogBO catalog = new CatalogBO();
    private final PublicRoomBO rooms = new PublicRoomBO();

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws IOException, ServletException {
        RoomFilterBean filter;
        try {
            filter = PublicRoomQuery.readFilters(request);
        } catch (IllegalArgumentException error) {
            response.sendError(HttpServletResponse.SC_BAD_REQUEST, "Bộ lọc phòng không hợp lệ.");
            return;
        }
        try {
            var page = rooms.search(filter);
            request.setAttribute("page", page);
            request.setAttribute("rooms", page.getItems());
            request.setAttribute("filter", filter);
            request.setAttribute("areas", catalog.findAllAreas());
            request.setAttribute("amenities", catalog.findAllAmenities());
            PublicFavoriteView.prepare(request, page.getItems().stream().map(RoomCardBean::getId).toList());
        } catch (SQLException error) {
            WebUtil.databaseError(response, error);
            return;
        }
        request.getRequestDispatcher("/WEB-INF/views/public/rooms.jsp").forward(request, response);
    }
}
