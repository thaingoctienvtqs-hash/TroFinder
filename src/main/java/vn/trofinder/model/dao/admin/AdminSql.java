package vn.trofinder.model.dao.admin;

import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.SQLException;
import java.util.Collections;

final class AdminSql {
    private AdminSql() { }

    static PreparedStatement bind(Connection db, String sql, Object... values) throws SQLException {
        var query = db.prepareStatement(sql);
        try {
            for (int index = 0; index < values.length; index++) {
                query.setObject(index + 1, values[index]);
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

    static long count(Connection db, String sql, Object... values) throws SQLException {
        try (var query = bind(db, sql, values); var rows = query.executeQuery()) {
            rows.next();
            return rows.getLong(1);
        }
    }

    static String slots(int size) {
        return String.join(",", Collections.nCopies(size, "?"));
    }
}
