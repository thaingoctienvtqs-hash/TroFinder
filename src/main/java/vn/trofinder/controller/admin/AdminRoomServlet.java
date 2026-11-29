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
                    if (!reject(request, response, id)) {
                        return;
                    }
                    message = "Đã từ chối tin phòng.";
                }
            }
            AdminView.success(request, response, LIST, message);
        } catch (IllegalArgumentException error) {
            response.sendError(400);
        } catch (AdminException error) {
            response.sendError(error.getStatus());
        } catch (SQLException error) {
            WebUtil.databaseError(response, error);
        }
    }

    private boolean reject(HttpServletRequest request, HttpServletResponse response, int id)
            throws IOException, ServletException, SQLException, AdminException {
        int revision = AdminView.positive(AdminView.single(request, "contentRevision"));
        String rawReason = AdminView.singleRaw(request, "reason");
        String listStatus = AdminView.single(request, "listStatus");
        if (listStatus != null && !"ALL".equals(listStatus) && !"PENDING".equals(listStatus)) {
            throw new IllegalArgumentException("listStatus");
        }
        var status = "ALL".equals(listStatus) ? null : RoomBean.ApprovalStatus.PENDING;
        String listPage = AdminView.single(request, "listPage");
        int page = listPage == null ? 1 : AdminView.positive(listPage);
        try {
            rooms.reject(AdminView.actor(request), id, revision, rawReason);
            return true;
        } catch (AdminException error) {
            if (!"reason".equals(error.getField())) {
                throw error;
            }
            var result = rooms.searchForRejectForm(status, page, new AdminRoomBO.RejectForm(id, revision));
            String reason = rawReason == null ? "" : rawReason;
            int visibleLength = Math.min(reason.codePointCount(0, reason.length()), AdminRoomBO.MAX_REASON_LENGTH);
            request.setAttribute("rejectedRoomId", id);
            request.setAttribute("rejectRevision", revision);
            request.setAttribute("rejectReasonInput", reason.substring(0, reason.offsetByCodePoints(0, visibleLength)));
            request.setAttribute("rejectReasonLength", visibleLength);
            request.setAttribute("rejectReasonError", error.getMessage());
            response.setStatus(error.getStatus());
            render(request, response, status, result);
            return false;
        }
    }

    private void render(HttpServletRequest request, HttpServletResponse response, RoomBean.ApprovalStatus status, int page)
            throws IOException, ServletException, SQLException {
        render(request, response, status, rooms.search(status, page));
    }

    private void render(HttpServletRequest request, HttpServletResponse response, RoomBean.ApprovalStatus status,
                        AdminRoomBO.RoomList result) throws IOException, ServletException {
        request.setAttribute("rooms", result.page().getItems());
        request.setAttribute("page", result.page());
        request.setAttribute("status", status == null ? "ALL" : status.name());
        request.setAttribute("roomAmenities", result.amenities());
        request.setAttribute("roomImages", result.images());
        AdminView.forward(request, response, "rooms", "rooms");
    }
}
