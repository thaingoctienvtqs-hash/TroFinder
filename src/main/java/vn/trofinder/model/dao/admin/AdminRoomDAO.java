package vn.trofinder.model.dao.admin;

import vn.trofinder.model.bean.AmenityBean;
import vn.trofinder.model.bean.ManagedRoomRowBean;
import vn.trofinder.model.bean.PageResult;
import vn.trofinder.model.bean.RoomBean;
import vn.trofinder.model.bean.RoomImageBean;

import java.sql.Connection;
import java.sql.SQLException;
import java.time.LocalDateTime;
import java.util.ArrayList;
import java.util.HashMap;
import java.util.List;
import java.util.Map;

public final class AdminRoomDAO {
    public record ModerationState(RoomBean.ApprovalStatus status, int revision) { }

    private static final String LIST = """
            SELECT r.id, r.owner_id, u.full_name, r.area_id, a.name AS area_name,
                   r.title, r.address, r.description, r.price, r.area_m2,
                   r.approval_status, r.reject_reason, r.availability, r.content_revision, r.updated_at,
                   (SELECT i.id FROM room_images i WHERE i.room_id = r.id
                    ORDER BY i.is_cover DESC, i.sort_order, i.id LIMIT 1) AS cover_id
            FROM rooms r JOIN areas a ON a.id = r.area_id JOIN users u ON u.id = r.owner_id
            """;

    public PageResult<ManagedRoomRowBean> search(Connection db, RoomBean.ApprovalStatus status, int page, int size)
            throws SQLException {
        long total = status == null ? AdminSql.count(db, "SELECT COUNT(*) FROM rooms")
                : AdminSql.count(db, "SELECT COUNT(*) FROM rooms WHERE approval_status = ?", status.name());
        return new PageResult<>(list(db, status, size, (long) (page - 1) * size), page, size, total);
    }

    public List<ManagedRoomRowBean> list(Connection db, RoomBean.ApprovalStatus status, int limit, long offset)
            throws SQLException {
        String where = status == null ? "" : " WHERE r.approval_status = ?";
        Object[] params = status == null ? new Object[]{limit, offset} : new Object[]{status.name(), limit, offset};
        return readRooms(db, where + " ORDER BY r.created_at DESC, r.id DESC LIMIT ? OFFSET ?", params);
    }

    public ManagedRoomRowBean find(Connection db, int id) throws SQLException {
        return readRooms(db, " WHERE r.id = ?", id).stream().findFirst().orElse(null);
    }

    public ModerationState lockForModeration(Connection db, int id) throws SQLException {
        try (var query = AdminSql.bind(db, "SELECT approval_status, content_revision FROM rooms WHERE id = ? FOR UPDATE", id);
             var row = query.executeQuery()) {
            return row.next() ? new ModerationState(RoomBean.ApprovalStatus.valueOf(row.getString(1)), row.getInt(2)) : null;
        }
    }

    private List<ManagedRoomRowBean> readRooms(Connection db, String suffix, Object... params) throws SQLException {
        var result = new ArrayList<ManagedRoomRowBean>();
        try (var query = AdminSql.bind(db, LIST + suffix, params);
             var rows = query.executeQuery()) {
            while (rows.next()) {
                var room = new ManagedRoomRowBean();
                room.setId(rows.getInt("id"));
                room.setOwnerId(rows.getInt("owner_id"));
                room.setOwnerName(rows.getString("full_name"));
                room.setAreaId(rows.getInt("area_id"));
                room.setAreaName(rows.getString("area_name"));
                room.setTitle(rows.getString("title"));
                room.setAddress(rows.getString("address"));
                room.setDescription(rows.getString("description"));
                room.setPrice(rows.getInt("price"));
                room.setAreaM2(rows.getBigDecimal("area_m2"));
                room.setApprovalStatus(RoomBean.ApprovalStatus.valueOf(rows.getString("approval_status")));
                room.setRejectReason(rows.getString("reject_reason"));
                room.setAvailability(RoomBean.Availability.valueOf(rows.getString("availability")));
                room.setContentRevision(rows.getInt("content_revision"));
                room.setCoverImageId(rows.getObject("cover_id", Integer.class));
                room.setUpdatedAt(rows.getObject("updated_at", LocalDateTime.class));
                result.add(room);
            }
        }
        return result;
    }

    public Map<Integer, List<AmenityBean>> amenities(Connection db, List<Integer> ids) throws SQLException {
        if (ids.isEmpty()) {
            return Map.of();
        }
        var result = new HashMap<Integer, List<AmenityBean>>();
        try (var query = AdminSql.bind(db, """
                SELECT ra.room_id, a.id, a.name FROM room_amenities ra
                JOIN amenities a ON a.id = ra.amenity_id WHERE ra.room_id IN (%s)
                ORDER BY ra.room_id, a.name, a.id
                """.formatted(AdminSql.slots(ids.size())), ids.toArray()); var rows = query.executeQuery()) {
            while (rows.next()) {
                result.computeIfAbsent(rows.getInt("room_id"), ignored -> new ArrayList<>())
                        .add(new AmenityBean(rows.getInt("id"), rows.getString("name")));
            }
        }
        return result;
    }

    public Map<Integer, List<RoomImageBean>> images(Connection db, List<Integer> ids) throws SQLException {
        if (ids.isEmpty()) {
            return Map.of();
        }
        var result = new HashMap<Integer, List<RoomImageBean>>();
        try (var query = AdminSql.bind(db, """
                SELECT id, room_id, is_cover, sort_order FROM room_images WHERE room_id IN (%s)
                ORDER BY room_id, is_cover DESC, sort_order, id
                """.formatted(AdminSql.slots(ids.size())), ids.toArray()); var rows = query.executeQuery()) {
            while (rows.next()) {
                var image = new RoomImageBean();
                image.setId(rows.getInt("id"));
                image.setRoomId(rows.getInt("room_id"));
                image.setCover(rows.getBoolean("is_cover"));
                image.setSortOrder(rows.getInt("sort_order"));
                result.computeIfAbsent(image.getRoomId(), ignored -> new ArrayList<>()).add(image);
            }
        }
        return result;
    }

    public boolean moderate(Connection db, int id, int revision, RoomBean.ApprovalStatus result, String reason)
            throws SQLException {
        try (var query = AdminSql.bind(db, """
                UPDATE rooms SET approval_status = ?, reject_reason = ?
                WHERE id = ? AND content_revision = ? AND approval_status = 'PENDING'
                """, result.name(), reason, id, revision)) {
            return query.executeUpdate() == 1;
        }
    }
}
