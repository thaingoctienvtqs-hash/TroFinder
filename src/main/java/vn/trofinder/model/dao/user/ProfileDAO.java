package vn.trofinder.model.dao.user;

import java.sql.Connection;
import java.sql.SQLException;

public final class ProfileDAO {
    public String lockPasswordHash(Connection db, int userId) throws SQLException {
        try (var query = MyRoomDAO.statement(db, """
                SELECT password_hash FROM users WHERE id = ? AND role = 'USER' AND status = 'ACTIVE' FOR UPDATE
                """, userId); var rows = query.executeQuery()) {
            return rows.next() ? rows.getString(1) : null;
        }
    }

    public void update(Connection db, int userId, String fullName, String phone, String newHash) throws SQLException {
        try (var query = MyRoomDAO.statement(db, """
                UPDATE users SET full_name = ?, phone = ?, password_hash = COALESCE(?, password_hash)
                WHERE id = ?
                """, fullName, phone, newHash, userId)) {
            query.executeUpdate();
        }
    }
}
