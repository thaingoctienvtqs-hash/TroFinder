package vn.trofinder.controller.admin;

import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import vn.trofinder.model.bean.RoomBean;
import vn.trofinder.model.bo.admin.AdminException;
import vn.trofinder.model.bo.admin.AdminRoomBO;
import vn.trofinder.util.WebUtil;

import java.io.IOException;
import java.sql.SQLException;

@WebServlet({"/admin/rooms", "/admin/rooms/approve", "/admin/rooms/reject", "/admin/rooms/delete"})
public final class AdminRoomServlet extends HttpServlet {
    private static final String LIST = "/admin/rooms";
    private final AdminRoomBO rooms = new AdminRoomBO();

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response) throws IOException, ServletException {
        if (!LIST.equals(request.getServletPath())) {
            response.sendError(405);
            return;
        }
        try {
            String value = AdminView.single(request, "status");
            RoomBean.ApprovalStatus status = value == null ? RoomBean.ApprovalStatus.PENDING
                    : "ALL".equals(value) || value.isEmpty() ? null : RoomBean.ApprovalStatus.valueOf(value);
            render(request, response, status, AdminView.page(request));
        } catch (IllegalArgumentException error) {
            response.sendError(400);
        } catch (SQLException error) {
            WebUtil.databaseError(response, error);
        }
    }

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response) throws IOException, ServletException {
        String action = request.getServletPath();
        if (LIST.equals(action)) {
            response.sendError(405);
            return;
        }
        try {
            int id = AdminView.positive(AdminView.single(request, "id"));
            var actor = AdminView.actor(request);
            String message;
            switch (action) {
                case "/admin/rooms/delete" -> {
                    rooms.delete(actor, id);
                    message = "Đã xóa tin phòng.";
                }
                case "/admin/rooms/approve" -> {
                    rooms.approve(actor, id, AdminView.positive(AdminView.single(request, "contentRevision")));
                    message = "Đã duyệt tin phòng.";
                }
                default -> {
                    rooms.reject(actor, id, AdminView.positive(AdminView.single(request, "contentRevision")),
                            AdminView.text(request, "reason"));
                    message = "Đã từ chối tin phòng.";
                }
            }
            AdminView.success(request, response, LIST, message);
        } catch (IllegalArgumentException error) {
            response.sendError(400);
        } catch (AdminException error) {
            if (error.getField() == null) {
                response.sendError(error.getStatus());
            } else {
                AdminView.fieldError(request, response, error);
                try {
                    render(request, response, RoomBean.ApprovalStatus.PENDING, 1);
                } catch (SQLException failure) {
                    WebUtil.databaseError(response, failure);
                }
            }
        } catch (SQLException error) {
            WebUtil.databaseError(response, error);
        }
    }

    private void render(HttpServletRequest request, HttpServletResponse response, RoomBean.ApprovalStatus status, int page)
            throws IOException, ServletException, SQLException {
        var result = rooms.search(status, page);
        request.setAttribute("rooms", result.page().getItems());
        request.setAttribute("page", result.page());
        request.setAttribute("status", status == null ? "ALL" : status.name());
        request.setAttribute("roomAmenities", result.amenities());
        request.setAttribute("roomImages", result.images());
        AdminView.forward(request, response, "rooms", "rooms");
    }
}
