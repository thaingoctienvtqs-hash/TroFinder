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
import vn.trofinder.model.dao.user.MyRoomDAO;
import vn.trofinder.util.DBUtil;

import java.sql.Connection;
import java.sql.SQLException;
import java.util.List;
import java.util.Map;

public final class AdminRoomBO {
    private final AdminRoomDAO dao = new AdminRoomDAO();

    public record RoomList(PageResult<ManagedRoomRowBean> page, Map<Integer, List<AmenityBean>> amenities,
                           Map<Integer, List<RoomImageBean>> images) { }

    public RoomList search(RoomBean.ApprovalStatus status, int page) throws SQLException {
        try (var db = DBUtil.getConnection()) {
            db.setTransactionIsolation(Connection.TRANSACTION_REPEATABLE_READ);
            db.setAutoCommit(false);
            var result = dao.search(db, status, page, 10);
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
        String reason = rawReason == null ? "" : rawReason.strip();
        if (reason.isEmpty() || reason.codePointCount(0, reason.length()) > 500) {
            throw new AdminException(400, "reason", "Nhập lý do từ chối từ 1 đến 500 ký tự.");
        }
        moderate(actor, id, revision, RoomBean.ApprovalStatus.REJECTED, reason);
    }

    private void moderate(UserBean actor, int id, int revision, RoomBean.ApprovalStatus status, String reason)
            throws SQLException, AdminException {
        AdminWrite.run(actor, db -> {
            if (new MyRoomDAO().lockRoom(db, id) == null) {
                throw new AdminException(404);
            }
            if (!dao.moderate(db, id, revision, status, reason)) {
                throw new AdminException(409);
            }
        });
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
