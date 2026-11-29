package vn.trofinder.model.bo.admin;

import vn.trofinder.model.bean.AmenityBean;
import vn.trofinder.model.bean.ManagedRoomRowBean;
import vn.trofinder.model.bean.PageResult;
import vn.trofinder.model.bean.RoomBean;
import vn.trofinder.model.bean.RoomImageBean;
import vn.trofinder.model.bean.UserBean;
import vn.trofinder.model.bo.user.MyRoomBO;
import vn.trofinder.model.bo.user.UserRoomException;
import vn.trofinder.model.dao.admin.AdminRoomDAO;
import vn.trofinder.util.DBUtil;

import java.sql.Connection;
import java.sql.SQLException;
import java.util.ArrayList;
import java.util.List;
import java.util.Map;

public final class AdminRoomBO {
    public static final int MAX_REASON_LENGTH = 500;
    private final AdminRoomDAO dao = new AdminRoomDAO();

    public record RoomList(PageResult<ManagedRoomRowBean> page, Map<Integer, List<AmenityBean>> amenities,
                           Map<Integer, List<RoomImageBean>> images) { }
    public record RejectForm(int roomId, int revision) { }

    public RoomList search(RoomBean.ApprovalStatus status, int page) throws SQLException {
        return search(status, page, null);
    }

    public RoomList searchForRejectForm(RoomBean.ApprovalStatus status, int page, RejectForm form)
            throws SQLException, AdminException {
        var result = search(status, page, form);
        var room = result.page().getItems().stream().filter(row -> row.getId() == form.roomId()).findFirst().orElse(null);
        if (room == null) {
            throw new AdminException(404);
        }
        requirePendingRevision(room.getApprovalStatus(), room.getContentRevision(), form.revision());
        return result;
    }

    private RoomList search(RoomBean.ApprovalStatus status, int page, RejectForm form) throws SQLException {
        try (var db = DBUtil.getConnection()) {
            db.setTransactionIsolation(Connection.TRANSACTION_REPEATABLE_READ);
            db.setAutoCommit(false);
            var result = dao.search(db, status, page, 10);
            if (form != null && result.getItems().stream().noneMatch(row -> row.getId() == form.roomId())) {
                // Other submissions can shift this card to another page. Keep the failed form in view.
                var room = dao.find(db, form.roomId());
                if (room != null) {
                    var rows = new ArrayList<>(result.getItems());
                    rows.add(0, room);
                    result = new PageResult<>(rows, result.getPageNo(), result.getPageSize(), result.getTotal());
                }
            }
            var ids = result.getItems().stream().map(ManagedRoomRowBean::getId).toList();
            var rooms = new RoomList(result, dao.amenities(db, ids), dao.images(db, ids));
            db.commit();
            return rooms;
        }
    }

    public void approve(UserBean actor, int id, int revision) throws SQLException, AdminException {
        moderate(actor, id, revision, RoomBean.ApprovalStatus.APPROVED, null);
    }

    public void reject(UserBean actor, int id, int revision, String rawReason) throws SQLException, AdminException {
        moderate(actor, id, revision, RoomBean.ApprovalStatus.REJECTED, rawReason);
    }

    private void moderate(UserBean actor, int id, int revision, RoomBean.ApprovalStatus status, String reason)
            throws SQLException, AdminException {
        AdminWrite.run(actor, db -> {
            var current = dao.lockForModeration(db, id);
            if (current == null) {
                throw new AdminException(404);
            }
            requirePendingRevision(current.status(), current.revision(), revision);
            String validatedReason = status == RoomBean.ApprovalStatus.REJECTED ? validReason(reason) : null;
            if (!dao.moderate(db, id, revision, status, validatedReason)) {
                throw new AdminException(409);
            }
        });
    }

    private static void requirePendingRevision(RoomBean.ApprovalStatus status, int actual, int submitted)
            throws AdminException {
        if (status != RoomBean.ApprovalStatus.PENDING || actual != submitted) {
            throw new AdminException(409);
        }
    }

    private static String validReason(String input) throws AdminException {
        String reason = input == null ? "" : input.strip();
        if (reason.isEmpty() || reason.codePointCount(0, reason.length()) > MAX_REASON_LENGTH) {
            throw new AdminException(400, "reason", "Nhập lý do từ chối từ 1 đến 500 ký tự.");
        }
        return reason;
    }

    public void delete(UserBean actor, int id) throws SQLException, AdminException {
        AdminWrite.verify(actor);
        try {
            new MyRoomBO().delete(actor, id);
        } catch (UserRoomException error) {
            throw new AdminException(error.getStatus());
        } catch (SQLException error) {
            if (AdminWrite.isLockConflict(error)) {
                throw new AdminException(409);
            }
            throw error;
        }
    }
}
