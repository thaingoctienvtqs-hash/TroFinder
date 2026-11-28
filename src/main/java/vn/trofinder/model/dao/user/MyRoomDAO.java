package vn.trofinder.model.dao.user;

import vn.trofinder.model.bean.RoomBean;
import vn.trofinder.model.bean.UserBean;

import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.util.ArrayList;
import java.util.List;

public final class MyRoomDAO {
    public record Actor(UserBean.Role role, UserBean.Status status) { }
    public record RoomLock(int ownerId, int revision) { }
    public record ImageRow(int id, String fileName, boolean cover, int sortOrder) { }

    public Actor lockActor(Connection db, int id) throws SQLException {
        try (var query = statement(db, "SELECT role, status FROM users WHERE id = ? FOR UPDATE", id);
             var rows = query.executeQuery()) {
            return rows.next() ? new Actor(UserBean.Role.valueOf(rows.getString("role")),
                    UserBean.Status.valueOf(rows.getString("status"))) : null;
        }
    }

    public RoomLock lockRoom(Connection db, int id) throws SQLException {
        try (var query = statement(db, "SELECT owner_id, content_revision FROM rooms WHERE id = ? FOR UPDATE", id);
             var rows = query.executeQuery()) {
            return rows.next() ? new RoomLock(rows.getInt(1), rows.getInt(2)) : null;
        }
    }

    public List<ImageRow> images(Connection db, int roomId) throws SQLException {
        var images = new ArrayList<ImageRow>();
        try (var query = statement(db, """
                SELECT id, file_name, is_cover, sort_order FROM room_images
                WHERE room_id = ? ORDER BY is_cover DESC, sort_order, id
                """, roomId); var rows = query.executeQuery()) {
            while (rows.next()) {
                images.add(new ImageRow(rows.getInt("id"), rows.getString("file_name"),
                        rows.getBoolean("is_cover"), rows.getInt("sort_order")));
            }
        }
        return images;
    }

    public void delete(Connection db, int roomId) throws SQLException {
        try (var query = statement(db, "DELETE FROM rooms WHERE id = ?", roomId)) {
            query.executeUpdate();
        }
    }

    public String readableImage(Connection db, int imageId, UserBean actor) throws SQLException {
        boolean active = actor != null && actor.getStatus() == UserBean.Status.ACTIVE;
        try (var query = statement(db, """
                SELECT i.file_name FROM room_images i
                JOIN rooms r ON r.id = i.room_id JOIN users owner ON owner.id = r.owner_id
                LEFT JOIN users viewer ON viewer.id = ? AND viewer.status = 'ACTIVE' AND viewer.role = ?
                WHERE i.id = ? AND (
                    (r.approval_status = 'APPROVED' AND owner.status = 'ACTIVE')
                    OR viewer.role = 'ADMIN'
                    OR (viewer.role = 'USER' AND viewer.id = r.owner_id)
                )
                """, active ? actor.getId() : null, active ? actor.getRole().name() : null, imageId);
             var rows = query.executeQuery()) {
            return rows.next() ? rows.getString(1) : null;
        }
    }

    static PreparedStatement statement(Connection db, String sql, Object... parameters) throws SQLException {
        PreparedStatement query = db.prepareStatement(sql);
        try {
            for (int index = 0; index < parameters.length; index++) {
                query.setObject(index + 1, parameters[index]);
            }
            return query;
        } catch (SQLException error) {
            try {
                query.close();
            } catch (SQLException closeError) {
                error.addSuppressed(closeError);
            }
            throw error;
        }
    }
}
