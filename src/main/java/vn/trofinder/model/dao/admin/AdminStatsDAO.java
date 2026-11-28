package vn.trofinder.model.dao.admin;

import vn.trofinder.model.bean.AdminStatsBean;

import java.sql.Connection;
import java.sql.SQLException;
import java.time.LocalDate;
import java.time.YearMonth;
import java.util.LinkedHashMap;

public final class AdminStatsDAO {
    public AdminStatsBean load(Connection db) throws SQLException {
        var byArea = new LinkedHashMap<String, Long>();
        try (var query = db.prepareStatement("""
                SELECT a.name, COUNT(r.id) AS total FROM areas a LEFT JOIN rooms r ON r.area_id = a.id
                GROUP BY a.id, a.name ORDER BY a.name, a.id
                """); var rows = query.executeQuery()) {
            while (rows.next()) {
                byArea.put(rows.getString("name"), rows.getLong("total"));
            }
        }

        YearMonth current;
        try (var query = db.prepareStatement("SELECT CURRENT_DATE"); var row = query.executeQuery()) {
            row.next();
            current = YearMonth.from(row.getObject(1, LocalDate.class));
        }
        YearMonth first = current.minusMonths(5);
        var byMonth = new LinkedHashMap<String, Long>();
        for (int offset = 0; offset < 6; offset++) {
            byMonth.put(first.plusMonths(offset).toString(), 0L);
        }
        try (var query = AdminSql.bind(db, """
                SELECT DATE_FORMAT(created_at, '%Y-%m') AS month, COUNT(*) AS total
                FROM rooms WHERE created_at >= ? AND created_at < ?
                GROUP BY DATE_FORMAT(created_at, '%Y-%m')
                """, first.atDay(1), current.plusMonths(1).atDay(1)); var rows = query.executeQuery()) {
            while (rows.next()) {
                byMonth.put(rows.getString("month"), rows.getLong("total"));
            }
        }

        try (var query = db.prepareStatement("""
                SELECT (SELECT COUNT(*) FROM users WHERE role = 'USER') AS users,
                       (SELECT COUNT(*) FROM users WHERE role = 'USER' AND status = 'ACTIVE') AS active_users,
                       (SELECT COUNT(*) FROM users WHERE role = 'USER' AND status = 'LOCKED') AS locked_users,
                       (SELECT COUNT(*) FROM rooms WHERE approval_status = 'PENDING') AS pending_rooms,
                       (SELECT COUNT(*) FROM rooms WHERE approval_status = 'APPROVED') AS approved_rooms,
                       (SELECT COUNT(*) FROM areas) AS areas, (SELECT COUNT(*) FROM amenities) AS amenities
                """); var row = query.executeQuery()) {
            row.next();
            return new AdminStatsBean(row.getLong("users"), row.getLong("active_users"), row.getLong("locked_users"),
                    row.getLong("pending_rooms"), row.getLong("approved_rooms"), row.getLong("areas"),
                    row.getLong("amenities"), byArea, byMonth);
        }
    }
}
