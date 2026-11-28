package vn.trofinder.controller.publicroom;

import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import vn.trofinder.model.bean.UserBean;
import vn.trofinder.model.bo.publicroom.PublicRoomBO;
import vn.trofinder.util.WebUtil;

import java.io.IOException;
import java.sql.SQLException;
import java.util.List;

@WebServlet("/room")
public final class RoomDetailServlet extends HttpServlet {
    private final PublicRoomBO rooms = new PublicRoomBO();

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws IOException, ServletException {
        int id;
        try {
            id = PublicRoomQuery.roomId(request);
        } catch (IllegalArgumentException error) {
            response.sendError(HttpServletResponse.SC_BAD_REQUEST, "Mã phòng không hợp lệ.");
            return;
        }
        // A signed-in USER can receive a full phone number on this URL.
        response.setHeader("Cache-Control", "private, no-store");
        try {
            var actor = (UserBean) request.getAttribute(WebUtil.LOGGED_USER);
            var detail = rooms.findPublicDetail(id, actor);
            if (detail.isEmpty()) {
                response.sendError(HttpServletResponse.SC_NOT_FOUND);
                return;
            }
            var data = detail.get();
            request.setAttribute("room", data.room());
            request.setAttribute("areaName", data.areaName());
            request.setAttribute("ownerName", data.ownerName());
            request.setAttribute("images", data.images());
            request.setAttribute("amenities", data.amenities());
            request.setAttribute("contactPhoneDisplay", data.contactPhoneDisplay());
            request.setAttribute("showFullContactPhone", data.showFullContactPhone());
            PublicFavoriteView.prepare(request, List.of(data.room().getId()));
        } catch (SQLException error) {
            WebUtil.databaseError(response, error);
            return;
        }
        request.getRequestDispatcher("/WEB-INF/views/public/room-detail.jsp").forward(request, response);
    }
}
