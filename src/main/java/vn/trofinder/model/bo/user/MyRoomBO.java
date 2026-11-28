package vn.trofinder.model.bo.user;

import vn.trofinder.model.bean.UserBean;
import vn.trofinder.model.dao.user.MyRoomDAO;
import vn.trofinder.model.dao.user.MyRoomDAO.RoomLock;
import vn.trofinder.util.DBUtil;

import java.io.IOException;
import java.sql.Connection;
import java.sql.SQLException;
import java.util.List;

public final class MyRoomBO {
    private final MyRoomDAO dao = new MyRoomDAO();
    private final RoomImageStore storage = new RoomImageStore();

    public RoomImageStore.LocalImage openImage(UserBean actor, int imageId) throws SQLException, IOException {
        try (var db = DBUtil.getConnection()) {
            String file = dao.readableImage(db, imageId, actor);
            return file == null ? null : storage.open(file);
        }
    }

    public void delete(UserBean actor, int roomId) throws SQLException, UserRoomException {
        List<String> files;
        try (var db = DBUtil.getConnection()) {
            db.setAutoCommit(false);
            try {
                lockOwnedRoom(db, actor, roomId, true);
                files = dao.images(db, roomId).stream().map(MyRoomDAO.ImageRow::fileName).toList();
                dao.delete(db, roomId);
                db.commit();
            } catch (SQLException | UserRoomException | RuntimeException error) {
                rollback(db, error);
                throw error;
            }
            storage.cleanup(roomId, files);
        }
    }

    private RoomLock lockOwnedRoom(Connection db, UserBean actor, int roomId, boolean allowAdmin)
            throws SQLException, UserRoomException {
        requireActor(db, actor, allowAdmin);
        RoomLock room = dao.lockRoom(db, roomId);
        if (room == null) {
            throw new UserRoomException(404);
        }
        if (actor.getRole() == UserBean.Role.USER && room.ownerId() != actor.getId()) {
            throw new UserRoomException(403);
        }
        return room;
    }

    private void requireActor(Connection db, UserBean actor, boolean allowAdmin)
            throws SQLException, UserRoomException {
        if (actor == null || actor.getStatus() != UserBean.Status.ACTIVE
                || (!allowAdmin && actor.getRole() != UserBean.Role.USER)) {
            throw new UserRoomException(403);
        }
        var current = dao.lockActor(db, actor.getId());
        if (current == null || current.status() != UserBean.Status.ACTIVE || current.role() != actor.getRole()) {
            throw new UserRoomException(403);
        }
    }

    private static boolean rollback(Connection db, Throwable error) {
        try {
            db.rollback();
            return true;
        } catch (SQLException rollbackError) {
            error.addSuppressed(rollbackError);
            return false;
        }
    }
}
