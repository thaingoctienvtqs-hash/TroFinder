package vn.trofinder.model.bo.user;

import vn.trofinder.model.bean.ManagedRoomRowBean;
import vn.trofinder.model.bean.RoomBean;
import vn.trofinder.model.bean.RoomImageBean;
import vn.trofinder.model.bean.UserBean;
import vn.trofinder.model.bo.publicroom.ContactPhone;
import vn.trofinder.model.bo.user.RoomImageStore.RoomUpload;
import vn.trofinder.model.bo.user.RoomImageStore.StagedImage;
import vn.trofinder.model.dao.user.MyRoomDAO;
import vn.trofinder.model.dao.user.MyRoomDAO.RoomLock;
import vn.trofinder.util.DBUtil;

import java.io.IOException;
import java.sql.Connection;
import java.sql.SQLException;
import java.nio.charset.StandardCharsets;
import java.math.BigDecimal;
import java.util.ArrayList;
import java.util.Arrays;
import java.util.LinkedHashMap;
import java.util.List;
import java.util.Map;
import java.util.Objects;

public final class MyRoomBO {
    private final MyRoomDAO dao = new MyRoomDAO();
    private final RoomImageStore storage = new RoomImageStore();

    public record EditData(RoomBean room, List<RoomImageBean> images, List<Integer> amenityIds) { }

    public List<ManagedRoomRowBean> list(UserBean actor) throws SQLException {
        try (var db = DBUtil.getConnection()) {
            return dao.list(db, actor.getId());
        }
    }

    public EditData editData(UserBean actor, int id) throws SQLException, UserRoomException {
        try (var db = DBUtil.getConnection()) {
            db.setAutoCommit(false);
            lockOwnedRoom(db, actor, id, false);
            EditData data = new EditData(dao.find(db, id),
                    dao.images(db, id).stream().map(row -> imageBean(id, row)).toList(), dao.amenityIds(db, id));
            db.commit();
            return data;
        }
    }

    private RoomImageBean imageBean(int roomId, MyRoomDAO.ImageRow row) {
        var image = new RoomImageBean();
        image.setId(row.id());
        image.setRoomId(roomId);
        image.setCover(row.cover());
        image.setSortOrder(row.sortOrder());
        return image;
    }

    public int create(UserBean actor, RoomBean room, int[] amenityIds, List<RoomUpload> uploads)
            throws SQLException, UserRoomException, IOException {
        return save(actor, 0, 0, room, amenityIds, uploads);
    }

    public void edit(UserBean actor, int id, int revision, RoomBean room, int[] amenityIds, List<RoomUpload> uploads)
            throws SQLException, UserRoomException, IOException {
        if (id <= 0 || revision <= 0) {
            throw new UserRoomException(400);
        }
        save(actor, id, revision, room, amenityIds, uploads);
    }

    private int save(UserBean actor, int id, int revision, RoomBean room, int[] amenityIds, List<RoomUpload> uploads)
            throws SQLException, UserRoomException, IOException {
        List<Integer> amenities = Arrays.stream(amenityIds).distinct().sorted().boxed().toList();
        var staged = new ArrayList<StagedImage>();
        var published = new ArrayList<String>();
        try (var db = DBUtil.getConnection()) {
            db.setAutoCommit(false);
            int roomId = id;
            boolean committing = false;
            try {
                List<MyRoomDAO.ImageRow> existing;
                if (id == 0) {
                    requireActor(db, actor, false);
                    existing = List.of();
                } else {
                    requireRevision(lockOwnedRoom(db, actor, id, false), revision);
                    existing = dao.images(db, id);
                }
                validateContent(room);
                if (existing.size() + uploads.size() > RoomImageStore.MAX_IMAGES) {
                    throw new UserRoomException("images", "Mỗi phòng có tối đa 5 ảnh.");
                }
                if (!dao.areaExists(db, room.getAreaId())) {
                    throw new UserRoomException("areaId", "Khu vực không tồn tại.");
                }
                if (!dao.amenitiesExist(db, amenities)) {
                    throw new UserRoomException("amenityId", "Có tiện nghi không tồn tại.");
                }
                for (RoomUpload upload : uploads) {
                    staged.add(storage.stage(upload));
                }
                if (id == 0) {
                    roomId = dao.insert(db, actor.getId(), room);
                    dao.updateAmenities(db, roomId, amenities);
                } else {
                    var currentAmenities = dao.amenityIds(db, id);
                    if (!uploads.isEmpty() || !currentAmenities.equals(amenities) || changed(room, dao.find(db, id))) {
                        dao.update(db, id, room);
                        if (!currentAmenities.equals(amenities)) {
                            dao.updateAmenities(db, id, amenities);
                        }
                    }
                }
                int order = existing.stream().mapToInt(MyRoomDAO.ImageRow::sortOrder).max().orElse(-1);
                for (var image : staged) {
                    dao.insertImage(db, roomId, image.name(), ++order);
                    storage.publish(image);
                    published.add(image.name());
                }
                committing = true;
                db.commit();
                return roomId;
            } catch (SQLException | UserRoomException | IOException | RuntimeException error) {
                if (rollback(db, error) && !committing) {
                    storage.cleanup(roomId, published);
                }
                throw error;
            } finally {
                for (var image : staged) {
                    storage.discard(image.temporary());
                }
            }
        }
    }

    private static boolean changed(RoomBean incoming, RoomBean existing) {
        return incoming.getAreaId() != existing.getAreaId() || incoming.getPrice() != existing.getPrice()
                || incoming.getAreaM2().compareTo(existing.getAreaM2()) != 0
                || !Objects.equals(incoming.getTitle(), existing.getTitle())
                || !Objects.equals(incoming.getDescription(), existing.getDescription())
                || !Objects.equals(incoming.getAddress(), existing.getAddress())
                || !Objects.equals(incoming.getContactPhone(), existing.getContactPhone());
    }

    private static void validateContent(RoomBean room) throws UserRoomException {
        Map<String, String> errors = new LinkedHashMap<>();
        room.setTitle(required(room.getTitle(), 150, "title", errors));
        room.setDescription(required(room.getDescription(), 65535, "description", errors));
        if (room.getDescription().getBytes(StandardCharsets.UTF_8).length > 65535) {
            errors.put("description", "Mô tả quá dài.");
        }
        room.setAddress(required(room.getAddress(), 255, "address", errors));
        if (room.getAreaId() <= 0) {
            errors.put("areaId", "Chọn khu vực hợp lệ.");
        }
        if (room.getPrice() <= 0) {
            errors.put("price", "Giá thuê phải lớn hơn 0.");
        }
        BigDecimal size = room.getAreaM2();
        if (size == null || size.signum() <= 0 || size.compareTo(new BigDecimal("9999.9")) > 0
                || size.stripTrailingZeros().scale() > 1) {
            errors.put("areaM2", "Diện tích phải từ 0,1 đến 9999,9 m², tối đa một chữ số lẻ.");
        }
        var phone = new ContactPhone(room.getContactPhone());
        String normalized = phone.display(true);
        if (normalized == null) {
            errors.put("contactPhone", "Nhập số liên hệ từ 8 đến 15 chữ số.");
        } else {
            room.setContactPhone(normalized);
            if (phone.occursIn(room.getTitle())) {
                errors.put("title", "Chuyển số điện thoại sang ô liên hệ.");
            }
            if (phone.occursIn(room.getAddress())) {
                errors.put("address", "Chuyển số điện thoại sang ô liên hệ.");
            }
        }
        if (!errors.isEmpty()) {
            throw new UserRoomException(errors);
        }
    }

    private static String required(String value, int max, String field, Map<String, String> errors) {
        String clean = value == null ? "" : value.strip();
        if (clean.isEmpty() || clean.codePointCount(0, clean.length()) > max) {
            errors.put(field, "Trường này phải có từ 1 đến " + max + " ký tự.");
        }
        return clean;
    }

    public void changeAvailability(UserBean actor, int id, RoomBean.Availability value)
            throws SQLException, UserRoomException {
        try (var db = DBUtil.getConnection()) {
            db.setAutoCommit(false);
            lockOwnedRoom(db, actor, id, false);
            dao.updateAvailability(db, id, value);
            db.commit();
        }
    }

    public void changeImage(UserBean actor, int roomId, int revision, int imageId, boolean cover)
            throws SQLException, UserRoomException {
        String deleted = null;
        try (var db = DBUtil.getConnection()) {
            db.setAutoCommit(false);
            requireRevision(lockOwnedRoom(db, actor, roomId, false), revision);
            var image = dao.images(db, roomId).stream().filter(row -> row.id() == imageId).findFirst()
                    .orElseThrow(() -> new UserRoomException(404));
            if (cover) {
                if (!image.cover()) {
                    dao.setCover(db, roomId, imageId);
                    dao.reviseImages(db, roomId);
                }
            } else {
                dao.deleteImage(db, roomId, imageId);
                dao.reviseImages(db, roomId);
                deleted = image.fileName();
            }
            db.commit();
            if (deleted != null) {
                storage.cleanup(roomId, List.of(deleted));
            }
        }
    }

    private static void requireRevision(RoomLock locked, int revision) throws UserRoomException {
        if (locked.revision() != revision) {
            throw new UserRoomException(409);
        }
    }

    public RoomImageStore.LocalImage openImage(UserBean actor, int imageId, String deploymentRoot)
            throws SQLException, IOException {
        try (var db = DBUtil.getConnection()) {
            String file = dao.readableImage(db, imageId, actor);
            if (file == null) {
                return null;
            }
            storage.requireOutside(deploymentRoot);
            return storage.open(file);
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
