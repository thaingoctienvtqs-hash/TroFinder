package vn.trofinder.model.bo.publicroom;

import vn.trofinder.model.bean.AmenityBean;
import vn.trofinder.model.bean.PageResult;
import vn.trofinder.model.bean.RoomBean;
import vn.trofinder.model.bean.RoomCardBean;
import vn.trofinder.model.bean.RoomFilterBean;
import vn.trofinder.model.bean.RoomImageBean;
import vn.trofinder.model.bean.UserBean;
import vn.trofinder.model.dao.publicroom.PublicRoomDAO;
import vn.trofinder.model.dao.publicroom.PublicRoomDAO.RoomRow;
import vn.trofinder.util.DBUtil;

import java.sql.Connection;
import java.sql.SQLException;
import java.util.List;
import java.util.Map;
import java.util.Objects;
import java.util.Optional;
import java.util.function.Function;
import java.util.stream.Collectors;

public final class PublicRoomBO {
    private static final int PAGE_SIZE = 9;
    private static final int DESCRIPTION_PREVIEW_LENGTH = 160;
    private final PublicRoomDAO dao = new PublicRoomDAO();

    public record RoomDetail(RoomBean room, String areaName, String ownerName, List<RoomImageBean> images,
                             List<AmenityBean> amenities, String contactPhoneDisplay, boolean showFullContactPhone) {
    }

    public List<RoomCardBean> latest(int limit) throws SQLException {
        if (limit <= 0) {
            return List.of();
        }
        try (Connection connection = openReadSnapshot()) {
            return toCards(connection, dao.latest(connection, limit));
        }
    }

    public PageResult<RoomCardBean> search(RoomFilterBean filter) throws SQLException {
        try (Connection connection = openReadSnapshot()) {
            var page = dao.search(connection, filter, PAGE_SIZE);
            return new PageResult<>(toCards(connection, page.rows()), filter.getPage(), PAGE_SIZE, page.total());
        }
    }

    public Optional<RoomBean> findPublicById(int id) throws SQLException {
        try (Connection connection = openReadSnapshot()) {
            return dao.findByIds(connection, List.of(id)).stream().findFirst()
                    .map(row -> projectDetail(row, null, List.of(), List.of()).room());
        }
    }

    public Optional<RoomDetail> findPublicDetail(int id, UserBean actor) throws SQLException {
        try (Connection connection = openReadSnapshot()) {
            var ids = List.of(id);
            var rows = dao.findByIds(connection, ids);
            if (rows.isEmpty()) {
                return Optional.empty();
            }
            var images = List.copyOf(dao.findImages(connection, ids).getOrDefault(id, List.of()));
            var amenities = List.copyOf(dao.findAmenities(connection, ids).getOrDefault(id, List.of()));
            return Optional.of(projectDetail(rows.get(0), actor, images, amenities));
        }
    }

    private RoomDetail projectDetail(RoomRow row, UserBean actor,
                                     List<RoomImageBean> images, List<AmenityBean> amenities) {
        // The DAO creates a fresh projection with only the public room fields and the stored number.
        RoomBean room = row.room();
        var phone = new ContactPhone(room.getContactPhone());
        boolean full = actor != null && actor.getRole() == UserBean.Role.USER
                && actor.getStatus() == UserBean.Status.ACTIVE && phone.display(true) != null;
        room.setContactPhone(null);
        room.setTitle(phone.redact(room.getTitle()));
        room.setDescription(phone.redact(room.getDescription()));
        room.setAddress(phone.redact(room.getAddress()));
        return new RoomDetail(room, phone.redact(row.areaName()), phone.redact(row.ownerName()), images, amenities,
                phone.display(full), full);
    }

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
