package vn.trofinder.model.dao.publicroom;

import vn.trofinder.model.bean.AmenityBean;
import vn.trofinder.model.bean.RoomBean;
import vn.trofinder.model.bean.RoomFilterBean;
import vn.trofinder.model.bean.RoomImageBean;

import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.time.LocalDateTime;
import java.util.ArrayList;
import java.util.Arrays;
import java.util.Collections;
import java.util.HashMap;
import java.util.List;
import java.util.Map;

public final class PublicRoomDAO {
    private static final String PUBLIC_ROOMS = """
            FROM rooms r
            """;
    private static final String PUBLIC_VISIBILITY = """
            JOIN users u ON u.id = r.owner_id
            JOIN areas a ON a.id = r.area_id
            WHERE r.approval_status = 'APPROVED' AND u.status = 'ACTIVE'
            """;
    private static final String ROOM_COLUMNS = """
            SELECT r.id, r.area_id, r.title, r.address, r.description, r.contact_phone,
                   r.price, r.area_m2, r.availability, r.created_at, r.updated_at,
                   a.name AS area_name, u.full_name AS owner_name
            """;
    // Keep the documented phone variants in sync with ContactPhone. Only digits,
    // a leading plus and fixed separators can enter the generated regex.
    // The replacement uses a doubled backslash to emit the literal regex escape.
    private static final String KEYWORD_PHONE_CTE = """
            WITH compact_phones AS (
                SELECT id, TRIM(contact_phone) AS literal,
                       REGEXP_REPLACE(contact_phone, CONCAT('[', CHAR(92), 'h()./-]'), '') AS compact
                FROM rooms
            ), national_phones AS (
                SELECT id, literal, compact,
                       CASE
                           WHEN compact REGEXP '^[+]84[0-9]{9,10}$' THEN SUBSTRING(compact, 4)
                           WHEN compact REGEXP '^0084[0-9]{9,10}$' THEN SUBSTRING(compact, 5)
                           WHEN compact NOT LIKE '0084%' AND compact REGEXP '^0[0-9]{9,10}$'
                               THEN SUBSTRING(compact, 2)
                       END AS national
                FROM compact_phones
            ), phone_variants AS (
                SELECT id, literal,
                       CASE
                           WHEN national IS NOT NULL THEN CONCAT('0', national, '|+84', national, '|0084', national)
                           WHEN compact REGEXP '^[+]?[0-9]{8,15}$' THEN compact
                       END AS variants
                FROM national_phones
            ), phone_patterns AS (
                SELECT id, literal,
                       CONCAT('(?<![0-9])(?:',
                              REPLACE(REGEXP_REPLACE(variants, '([+0-9])(?=[0-9])',
                                      CONCAT(CHAR(92), '1[', CHAR(92, 92), 'h()./-]*')), '+', '[+]'),
                              ')(?![0-9])') AS pattern
                FROM phone_variants
            )
            """;
    private static final String KEYWORD_MATCH = """
             AND (
                 REPLACE(COALESCE(REGEXP_REPLACE(r.title, p.pattern, ' '), r.title), p.literal, ' ') LIKE ? ESCAPE '!'
                 OR REPLACE(COALESCE(REGEXP_REPLACE(r.address, p.pattern, ' '), r.address), p.literal, ' ') LIKE ? ESCAPE '!'
             )
            """;

    public record RoomRow(RoomBean room, String areaName, String ownerName) {
    }

    public record SearchPage(List<RoomRow> rows, long total) {
    }

    public List<RoomRow> latest(Connection connection, int limit) throws SQLException {
        return findRooms(connection, ROOM_COLUMNS + PUBLIC_ROOMS + PUBLIC_VISIBILITY
                + " AND r.availability = 'AVAILABLE' ORDER BY r.created_at DESC, r.id DESC LIMIT ?", List.of(limit));
    }

    public SearchPage search(Connection connection, RoomFilterBean filter, int pageSize) throws SQLException {
        String keyword = filter.getKeyword();
        boolean searchText = keyword != null && !keyword.isBlank();
        String cte = searchText ? KEYWORD_PHONE_CTE : "";
        StringBuilder where = new StringBuilder(PUBLIC_ROOMS);
        if (searchText) {
            where.append(" JOIN phone_patterns p ON p.id = r.id ");
        }
        where.append(PUBLIC_VISIBILITY);
        List<Object> parameters = new ArrayList<>();
        if (!filter.isIncludeRented()) {
            where.append(" AND r.availability = 'AVAILABLE'");
        }
        if (searchText) {
            String literal = "%" + keyword.replace("!", "!!").replace("%", "!%").replace("_", "!_") + "%";
            where.append(KEYWORD_MATCH);
            parameters.add(literal);
            parameters.add(literal);
        }
        appendFilter(where, parameters, " AND r.area_id = ?", filter.getAreaId());
        appendFilter(where, parameters, " AND r.price >= ?", filter.getMinPrice());
        appendFilter(where, parameters, " AND r.price <= ?", filter.getMaxPrice());
        appendFilter(where, parameters, " AND r.area_m2 >= ?", filter.getMinArea());
        appendFilter(where, parameters, " AND r.area_m2 <= ?", filter.getMaxArea());
        var amenities = Arrays.stream(filter.getAmenityIds()).distinct().boxed().toList();
        if (!amenities.isEmpty()) {
            where.append(" AND (SELECT COUNT(*) FROM room_amenities ra WHERE ra.room_id = r.id AND ra.amenity_id IN (")
                    .append(placeholders(amenities)).append(")) = ?");
            parameters.addAll(amenities);
            parameters.add(amenities.size());
        }
        String order = switch (filter.getSort()) {
            case "newest" -> "r.created_at DESC";
            case "price_asc" -> "r.price ASC";
            case "price_desc" -> "r.price DESC";
            case "area_desc" -> "r.area_m2 DESC";
            default -> throw new IllegalArgumentException("Unsupported room sort");
        };
        long total;
        try (var statement = prepare(connection, cte + "SELECT COUNT(*) " + where, parameters);
             var count = statement.executeQuery()) {
            count.next();
            total = count.getLong(1);
        }
        long offset = ((long) filter.getPage() - 1) * pageSize;
        if (offset >= total) {
            return new SearchPage(List.of(), total);
        }
        parameters.add(pageSize);
        parameters.add(offset);
        return new SearchPage(findRooms(connection, cte + ROOM_COLUMNS + where + " ORDER BY " + order
                + ", r.id DESC LIMIT ? OFFSET ?", parameters), total);
    }

    private static void appendFilter(StringBuilder where, List<Object> parameters, String clause, Object value) {
        if (value != null) {
            where.append(clause);
            parameters.add(value);
        }
    }

    public List<RoomRow> findByIds(Connection connection, List<Integer> ids) throws SQLException {
        if (ids.isEmpty()) {
            return List.of();
        }
        return findRooms(connection, ROOM_COLUMNS + PUBLIC_ROOMS + PUBLIC_VISIBILITY
                + " AND r.id IN (" + placeholders(ids) + ")", ids);
    }

    public Map<Integer, List<RoomImageBean>> findImages(Connection connection, List<Integer> ids) throws SQLException {
        if (ids.isEmpty()) {
            return Map.of();
        }
        String sql = """
                SELECT id, room_id, is_cover, sort_order
                FROM room_images WHERE room_id IN (%s)
                ORDER BY room_id, is_cover DESC, sort_order, id
                """.formatted(placeholders(ids));
        Map<Integer, List<RoomImageBean>> images = new HashMap<>();
        try (var statement = prepare(connection, sql, ids);
             var rows = statement.executeQuery()) {
            while (rows.next()) {
                var image = new RoomImageBean();
                image.setId(rows.getInt("id"));
                image.setRoomId(rows.getInt("room_id"));
                image.setCover(rows.getBoolean("is_cover"));
                image.setSortOrder(rows.getInt("sort_order"));
                images.computeIfAbsent(image.getRoomId(), ignored -> new ArrayList<>()).add(image);
            }
        }
        return images;
    }

    public Map<Integer, List<AmenityBean>> findAmenities(Connection connection, List<Integer> ids) throws SQLException {
        if (ids.isEmpty()) {
            return Map.of();
        }
        String sql = """
                SELECT ra.room_id, a.id, a.name
                FROM room_amenities ra JOIN amenities a ON a.id = ra.amenity_id
                WHERE ra.room_id IN (%s)
                ORDER BY ra.room_id, a.name, a.id
                """.formatted(placeholders(ids));
        Map<Integer, List<AmenityBean>> amenities = new HashMap<>();
        try (var statement = prepare(connection, sql, ids);
             var rows = statement.executeQuery()) {
            while (rows.next()) {
                amenities.computeIfAbsent(rows.getInt("room_id"), ignored -> new ArrayList<>())
                        .add(new AmenityBean(rows.getInt("id"), rows.getString("name")));
            }
        }
        return amenities;
    }

    private List<RoomRow> findRooms(Connection connection, String sql, List<?> parameters) throws SQLException {
        List<RoomRow> rooms = new ArrayList<>();
        try (var statement = prepare(connection, sql, parameters);
             var rows = statement.executeQuery()) {
            while (rows.next()) {
                rooms.add(mapRoom(rows));
            }
        }
        return rooms;
    }

    private RoomRow mapRoom(ResultSet row) throws SQLException {
        var room = new RoomBean();
        room.setId(row.getInt("id"));
        room.setAreaId(row.getInt("area_id"));
        room.setTitle(row.getString("title"));
        room.setAddress(row.getString("address"));
        room.setDescription(row.getString("description"));
        room.setContactPhone(row.getString("contact_phone"));
        room.setPrice(row.getInt("price"));
        room.setAreaM2(row.getBigDecimal("area_m2"));
        room.setAvailability(RoomBean.Availability.valueOf(row.getString("availability")));
        room.setCreatedAt(row.getObject("created_at", LocalDateTime.class));
        room.setUpdatedAt(row.getObject("updated_at", LocalDateTime.class));
        return new RoomRow(room, row.getString("area_name"), row.getString("owner_name"));
    }

    private static String placeholders(List<?> values) {
        return String.join(",", Collections.nCopies(values.size(), "?"));
    }

    private PreparedStatement prepare(Connection connection, String sql, List<?> parameters) throws SQLException {
        PreparedStatement statement = connection.prepareStatement(sql);
        try {
            for (int i = 0; i < parameters.size(); i++) {
                statement.setObject(i + 1, parameters.get(i));
            }
            return statement;
        } catch (SQLException error) {
            try {
                statement.close();
            } catch (SQLException closeError) {
                error.addSuppressed(closeError);
            }
            throw error;
        }
    }
}
