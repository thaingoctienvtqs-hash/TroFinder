package vn.trofinder.model.dao.user;

import java.sql.Connection;
import java.sql.SQLException;
import java.util.Collections;
import java.util.HashSet;
import java.util.List;
import java.util.Set;

public final class FavoriteDAO {
    public Set<Integer> findSavedRoomIds(Connection db, int userId, List<Integer> ids) throws SQLException {
        String sql = """
                SELECT f.room_id FROM favorites f JOIN users u ON u.id = f.user_id
                WHERE f.user_id = ? AND u.role = 'USER' AND u.status = 'ACTIVE' AND f.room_id IN (%s)
                """.formatted(String.join(",", Collections.nCopies(ids.size(), "?")));
        try (var query = db.prepareStatement(sql)) {
            query.setInt(1, userId);
            for (int index = 0; index < ids.size(); index++) {
                query.setInt(index + 2, ids.get(index));
            }
            try (var rows = query.executeQuery()) {
                Set<Integer> result = new HashSet<>();
                while (rows.next()) {
                    result.add(rows.getInt(1));
                }
                return Set.copyOf(result);
            }
        }
    }
}
