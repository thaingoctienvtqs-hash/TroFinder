package vn.trofinder.model.bo.user;

import vn.trofinder.model.dao.user.FavoriteDAO;
import vn.trofinder.util.DBUtil;

import java.sql.SQLException;
import java.util.List;
import java.util.Objects;
import java.util.Set;

public final class FavoriteBO {
    private final FavoriteDAO dao = new FavoriteDAO();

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
