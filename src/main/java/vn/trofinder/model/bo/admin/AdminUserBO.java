package vn.trofinder.model.bo.admin;

import vn.trofinder.model.bean.PageResult;
import vn.trofinder.model.bean.UserBean;
import vn.trofinder.model.dao.admin.AdminUserDAO;
import vn.trofinder.model.dao.user.MyRoomDAO;
import vn.trofinder.util.DBUtil;

import java.sql.Connection;
import java.sql.SQLException;

public final class AdminUserBO {
    private static final int PAGE_SIZE = 10;
    private final AdminUserDAO dao = new AdminUserDAO();

    public PageResult<UserBean> search(String keyword, UserBean.Status status, int page) throws SQLException {
        try (var db = DBUtil.getConnection()) {
            db.setTransactionIsolation(Connection.TRANSACTION_REPEATABLE_READ);
            db.setAutoCommit(false);
            var result = dao.search(db, keyword, status, page, PAGE_SIZE);
            db.commit();
            return result;
        }
    }

    public void changeStatus(UserBean actor, int targetId, UserBean.Status status) throws SQLException, AdminException {
        AdminWrite.transaction(actor, db -> {
            int actorId = actor.getId();
            MyRoomDAO.Actor first = AdminWrite.lockUser(db, Math.min(actorId, targetId));
            MyRoomDAO.Actor last = actorId == targetId ? first : AdminWrite.lockUser(db, Math.max(actorId, targetId));
            AdminWrite.verifyLocked(actorId <= targetId ? first : last);
            MyRoomDAO.Actor target = actorId <= targetId ? last : first;
            if (target == null) {
                throw new AdminException(404);
            }
            if (status == UserBean.Status.LOCKED && target.role() == UserBean.Role.ADMIN) {
                throw new AdminException(403);
            }
            if (target.status() != status) {
                dao.changeStatus(db, targetId, status);
            }
        });
    }
}
