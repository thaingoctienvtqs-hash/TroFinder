package vn.trofinder.model.bo.admin;

import vn.trofinder.model.bean.UserBean;
import vn.trofinder.model.dao.user.MyRoomDAO;
import vn.trofinder.util.DBUtil;

import java.sql.Connection;
import java.sql.SQLException;

final class AdminWrite {
    @FunctionalInterface
    interface Change {
        void apply(Connection db) throws SQLException, AdminException;
    }

    private AdminWrite() { }

    static void verify(UserBean actor) throws AdminException {
        if (actor == null || actor.getRole() != UserBean.Role.ADMIN || actor.getStatus() != UserBean.Status.ACTIVE) {
            throw new AdminException(403);
        }
    }

    static MyRoomDAO.Actor lockUser(Connection db, int id) throws SQLException {
        return new MyRoomDAO().lockActor(db, id);
    }

    static void verifyLocked(MyRoomDAO.Actor actor) throws AdminException {
        if (actor == null || actor.role() != UserBean.Role.ADMIN || actor.status() != UserBean.Status.ACTIVE) {
            throw new AdminException(403);
        }
    }

    static void run(UserBean actor, Change change) throws SQLException, AdminException {
        transaction(actor, db -> {
            verifyLocked(lockUser(db, actor.getId()));
            change.apply(db);
        });
    }

    // User-management operations may need two user rows. They acquire them in ID order.
    static void transaction(UserBean actor, Change change) throws SQLException, AdminException {
        verify(actor);
        try (var db = DBUtil.getConnection()) {
            db.setAutoCommit(false);
            try {
                change.apply(db);
                db.commit();
            } catch (SQLException | AdminException | RuntimeException error) {
                try {
                    db.rollback();
                } catch (SQLException rollbackError) {
                    error.addSuppressed(rollbackError);
                    throw error;
                }
                if (error instanceof SQLException sql && isLockConflict(sql)) {
                    throw new AdminException(409);
                }
                throw error;
            }
        }
    }

    static boolean isLockConflict(SQLException error) {
        return error.getErrorCode() == 1213 || error.getErrorCode() == 1205;
    }
}
