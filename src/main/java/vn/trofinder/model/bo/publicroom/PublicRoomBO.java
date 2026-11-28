package vn.trofinder.model.bo.publicroom;

import vn.trofinder.model.bean.RoomCardBean;
import vn.trofinder.model.dao.publicroom.PublicRoomDAO;
import vn.trofinder.model.dao.publicroom.PublicRoomDAO.RoomRow;
import vn.trofinder.util.DBUtil;

import java.sql.Connection;
import java.sql.SQLException;
import java.util.List;
import java.util.Map;
import java.util.Objects;
import java.util.function.Function;
import java.util.stream.Collectors;

public final class PublicRoomBO {
    private static final int DESCRIPTION_PREVIEW_LENGTH = 160;
    private final PublicRoomDAO dao = new PublicRoomDAO();

    public List<RoomCardBean> findPublicCardsByIds(List<Integer> roomIds) throws SQLException {
        List<Integer> ids = roomIds.stream().filter(Objects::nonNull).filter(id -> id > 0).distinct().toList();
        if (ids.isEmpty()) {
            return List.of();
        }
        try (Connection connection = openReadSnapshot()) {
            Map<Integer, RoomRow> rows = dao.findByIds(connection, ids).stream()
                    .collect(Collectors.toMap(row -> row.room().getId(), Function.identity()));
            List<RoomRow> ordered = ids.stream().map(rows::get).filter(Objects::nonNull).toList();
            return toCards(connection, ordered);
        }
    }

    private List<RoomCardBean> toCards(Connection connection, List<RoomRow> rows) throws SQLException {
        List<Integer> ids = rows.stream().map(row -> row.room().getId()).toList();
        var imagesByRoom = dao.findImages(connection, ids);
        var amenitiesByRoom = dao.findAmenities(connection, ids);
        return rows.stream().map(row -> {
            var room = row.room();
            var phone = new ContactPhone(room.getContactPhone());
            var images = imagesByRoom.getOrDefault(room.getId(), List.of());
            Integer cover = images.isEmpty() ? null : images.get(0).getId();
            String text = phone.redact(room.getDescription());
            String preview = text.codePointCount(0, text.length()) > DESCRIPTION_PREVIEW_LENGTH
                    ? text.substring(0, text.offsetByCodePoints(0, DESCRIPTION_PREVIEW_LENGTH)) + "…"
                    : text;
            return new RoomCardBean(room.getId(), phone.redact(room.getTitle()), room.getPrice(), room.getAreaM2(),
                    phone.redact(row.areaName()), phone.redact(room.getAddress()), preview, room.getAvailability(),
                    room.getCreatedAt(), room.getUpdatedAt(), cover, images.size(),
                    amenitiesByRoom.getOrDefault(room.getId(), List.of()));
        }).toList();
    }

    private Connection openReadSnapshot() throws SQLException {
        Connection connection = DBUtil.getConnection();
        try {
            connection.setTransactionIsolation(Connection.TRANSACTION_REPEATABLE_READ);
            connection.setReadOnly(true);
            connection.setAutoCommit(false);
            return connection;
        } catch (SQLException error) {
            try {
                connection.close();
            } catch (SQLException closeError) {
                error.addSuppressed(closeError);
            }
            throw error;
        }
    }
}
