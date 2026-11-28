package vn.trofinder.model.bo.user;

import vn.trofinder.model.bean.RoomCardBean;
import vn.trofinder.model.bean.UserBean;
import vn.trofinder.model.bo.publicroom.PublicRoomBO;
import vn.trofinder.model.dao.user.FavoriteDAO;
import vn.trofinder.model.dao.user.MyRoomDAO;
import vn.trofinder.util.DBUtil;

import java.sql.SQLException;
import java.util.List;
import java.util.Objects;
import java.util.Set;
import java.util.stream.Collectors;

public final class FavoriteBO {
    private final FavoriteDAO dao = new FavoriteDAO();
    private final MyRoomDAO rooms = new MyRoomDAO();
    private final PublicRoomBO publicRooms = new PublicRoomBO();

    public record Favorites(List<RoomCardBean> rooms, List<Integer> hiddenRoomIds) { }

    public Favorites list(UserBean user) throws SQLException, UserRoomException {
        requireUser(user);
        List<Integer> ids;
        try (var db = DBUtil.getConnection()) {
            ids = dao.list(db, user.getId());
        }
        var cards = publicRooms.findPublicCardsByIds(ids);
        var publicIds = cards.stream().map(RoomCardBean::getId).collect(Collectors.toSet());
        return new Favorites(cards, ids.stream().filter(id -> !publicIds.contains(id)).toList());
    }

    public void toggle(UserBean user, int roomId) throws SQLException, UserRoomException {
        requireUser(user);
        int id = user.getId();
        try (var db = DBUtil.getConnection()) {
            db.setAutoCommit(false);
            var current = rooms.lockActor(db, id);
            if (current == null || current.role() != UserBean.Role.USER || current.status() != UserBean.Status.ACTIVE) {
                throw new UserRoomException(403);
            }
            if (rooms.lockRoom(db, roomId) == null || (!dao.remove(db, id, roomId) && !dao.addPublic(db, id, roomId))) {
                throw new UserRoomException(404);
            }
            db.commit();
        }
    }

    private static void requireUser(UserBean user) throws UserRoomException {
        if (user == null || user.getRole() != UserBean.Role.USER || user.getStatus() != UserBean.Status.ACTIVE) {
            throw new UserRoomException(403);
        }
    }

    public Set<Integer> findSavedRoomIds(int userId, List<Integer> roomIds) throws SQLException {
        var ids = roomIds.stream().filter(Objects::nonNull).filter(id -> id > 0).distinct().toList();
        if (userId <= 0 || ids.isEmpty()) {
            return Set.of();
        }
        try (var db = DBUtil.getConnection()) {
            return dao.findSavedRoomIds(db, userId, ids);
        }
    }
}
