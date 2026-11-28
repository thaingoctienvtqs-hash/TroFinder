package vn.trofinder.model.dao.user;

import vn.trofinder.model.bean.RoomBean;
import vn.trofinder.model.bean.ManagedRoomRowBean;
import vn.trofinder.model.bean.UserBean;

import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.sql.Statement;
import java.time.LocalDateTime;
import java.util.ArrayList;
import java.util.Collections;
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

    public List<ManagedRoomRowBean> list(Connection db, int ownerId) throws SQLException {
        String sql = """
                SELECT r.*, a.name AS area_name, u.full_name AS owner_name,
                       (SELECT i.id FROM room_images i WHERE i.room_id = r.id
                        ORDER BY i.is_cover DESC, i.sort_order, i.id LIMIT 1) AS cover_id
                FROM rooms r JOIN areas a ON a.id = r.area_id JOIN users u ON u.id = r.owner_id
                WHERE r.owner_id = ? AND u.role = 'USER' AND u.status = 'ACTIVE'
                ORDER BY r.updated_at DESC, r.id DESC
                """;
        var result = new ArrayList<ManagedRoomRowBean>();
        try (var query = statement(db, sql, ownerId); var rows = query.executeQuery()) {
            while (rows.next()) {
                RoomBean room = readRoom(rows);
                var row = new ManagedRoomRowBean();
                row.setId(room.getId());
                row.setOwnerId(ownerId);
                row.setOwnerName(rows.getString("owner_name"));
                row.setAreaId(room.getAreaId());
                row.setAreaName(rows.getString("area_name"));
                row.setTitle(room.getTitle());
                row.setDescription(room.getDescription());
                row.setAddress(room.getAddress());
                row.setPrice(room.getPrice());
                row.setAreaM2(room.getAreaM2());
                row.setApprovalStatus(room.getApprovalStatus());
                row.setRejectReason(room.getRejectReason());
                row.setAvailability(room.getAvailability());
                row.setContentRevision(room.getContentRevision());
                row.setCoverImageId(rows.getObject("cover_id", Integer.class));
                row.setUpdatedAt(room.getUpdatedAt());
                result.add(row);
            }
        }
        return result;
    }

    public RoomBean find(Connection db, int id) throws SQLException {
        try (var query = statement(db, "SELECT * FROM rooms WHERE id = ?", id); var rows = query.executeQuery()) {
            return rows.next() ? readRoom(rows) : null;
        }
    }

    private RoomBean readRoom(ResultSet rows) throws SQLException {
        var room = new RoomBean();
        room.setId(rows.getInt("id"));
        room.setOwnerId(rows.getInt("owner_id"));
        room.setAreaId(rows.getInt("area_id"));
        room.setTitle(rows.getString("title"));
        room.setDescription(rows.getString("description"));
        room.setAddress(rows.getString("address"));
        room.setPrice(rows.getInt("price"));
        room.setAreaM2(rows.getBigDecimal("area_m2"));
        room.setContactPhone(rows.getString("contact_phone"));
        room.setApprovalStatus(RoomBean.ApprovalStatus.valueOf(rows.getString("approval_status")));
        room.setRejectReason(rows.getString("reject_reason"));
        room.setAvailability(RoomBean.Availability.valueOf(rows.getString("availability")));
        room.setContentRevision(rows.getInt("content_revision"));
        room.setCreatedAt(rows.getObject("created_at", LocalDateTime.class));
        room.setUpdatedAt(rows.getObject("updated_at", LocalDateTime.class));
        return room;
    }

    public List<Integer> amenityIds(Connection db, int id) throws SQLException {
        try (var query = statement(db, "SELECT amenity_id FROM room_amenities WHERE room_id = ? ORDER BY amenity_id", id);
             var rows = query.executeQuery()) {
            var ids = new ArrayList<Integer>();
            while (rows.next()) {
                ids.add(rows.getInt(1));
            }
            return ids;
        }
    }

    public boolean areaExists(Connection db, int id) throws SQLException {
        try (var query = statement(db, "SELECT id FROM areas WHERE id = ? LOCK IN SHARE MODE", id);
             var rows = query.executeQuery()) {
            return rows.next();
        }
    }

    public boolean amenitiesExist(Connection db, List<Integer> ids) throws SQLException {
        if (ids.isEmpty()) {
            return true;
        }
        String placeholders = String.join(",", Collections.nCopies(ids.size(), "?"));
        try (var query = statement(db, "SELECT id FROM amenities WHERE id IN (" + placeholders
                + ") LOCK IN SHARE MODE", ids.toArray()); var rows = query.executeQuery()) {
            int count = 0;
            while (rows.next()) {
                count++;
            }
            return count == ids.size();
        }
    }

    public int insert(Connection db, int ownerId, RoomBean room) throws SQLException {
        try (var query = db.prepareStatement("""
                INSERT INTO rooms (area_id, title, description, address, price, area_m2, contact_phone, owner_id)
                VALUES (?, ?, ?, ?, ?, ?, ?, ?)
                """, Statement.RETURN_GENERATED_KEYS)) {
            bindContent(query, room, ownerId);
            query.executeUpdate();
            try (var rows = query.getGeneratedKeys()) {
                if (!rows.next()) {
                    throw new SQLException("Room ID unavailable.");
                }
                return rows.getInt(1);
            }
        }
    }

    public void update(Connection db, int id, RoomBean room) throws SQLException {
        try (var query = db.prepareStatement("""
                UPDATE rooms SET area_id = ?, title = ?, description = ?, address = ?, price = ?, area_m2 = ?,
                    contact_phone = ?, approval_status = 'PENDING', reject_reason = NULL,
                    content_revision = content_revision + 1 WHERE id = ?
                """)) {
            bindContent(query, room, id);
            query.executeUpdate();
        }
    }

    private void bindContent(PreparedStatement query, RoomBean room, int ownerOrId) throws SQLException {
        query.setInt(1, room.getAreaId());
        query.setString(2, room.getTitle());
        query.setString(3, room.getDescription());
        query.setString(4, room.getAddress());
        query.setInt(5, room.getPrice());
        query.setBigDecimal(6, room.getAreaM2());
        query.setString(7, room.getContactPhone());
        query.setInt(8, ownerOrId);
    }

    public void updateAmenities(Connection db, int roomId, List<Integer> ids) throws SQLException {
        try (var delete = statement(db, "DELETE FROM room_amenities WHERE room_id = ?", roomId);
             var insert = db.prepareStatement("INSERT INTO room_amenities (room_id, amenity_id) VALUES (?, ?)")) {
            delete.executeUpdate();
            for (int id : ids) {
                insert.setInt(1, roomId);
                insert.setInt(2, id);
                insert.addBatch();
            }
            if (!ids.isEmpty()) {
                insert.executeBatch();
            }
        }
    }

    public void insertImage(Connection db, int roomId, String fileName, int order) throws SQLException {
        try (var query = statement(db, """
                INSERT INTO room_images (room_id, file_name, sort_order) VALUES (?, ?, ?)
                """, roomId, fileName, order)) {
            query.executeUpdate();
        }
    }

    public void updateAvailability(Connection db, int id, RoomBean.Availability value) throws SQLException {
        try (var query = statement(db, "UPDATE rooms SET availability = ? WHERE id = ?", value.name(), id)) {
            query.executeUpdate();
        }
    }

    public void deleteImage(Connection db, int roomId, int imageId) throws SQLException {
        try (var query = statement(db, "DELETE FROM room_images WHERE room_id = ? AND id = ?", roomId, imageId)) {
            query.executeUpdate();
        }
    }

    public void setCover(Connection db, int roomId, int imageId) throws SQLException {
        try (var query = statement(db, "UPDATE room_images SET is_cover = (id = ?) WHERE room_id = ?", imageId, roomId)) {
            query.executeUpdate();
        }
    }

    public void reviseImages(Connection db, int roomId) throws SQLException {
        try (var query = statement(db, """
                UPDATE rooms SET approval_status = 'PENDING', reject_reason = NULL,
                    content_revision = content_revision + 1 WHERE id = ?
                """, roomId)) {
            query.executeUpdate();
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
