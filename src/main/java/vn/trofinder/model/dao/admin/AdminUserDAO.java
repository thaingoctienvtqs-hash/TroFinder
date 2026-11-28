package vn.trofinder.model.dao.admin;

import vn.trofinder.model.bean.PageResult;
import vn.trofinder.model.bean.UserBean;

import java.sql.Connection;
import java.sql.SQLException;
import java.time.LocalDateTime;
import java.util.ArrayList;
import java.util.List;

public final class AdminUserDAO {
    public PageResult<UserBean> search(Connection db, String keyword, UserBean.Status status, int page, int pageSize)
            throws SQLException {
        var where = new StringBuilder(" WHERE 1=1");
        List<Object> values = new ArrayList<>();
        if (!keyword.isEmpty()) {
            String pattern = "%" + keyword.replace("!", "!!").replace("%", "!%").replace("_", "!_") + "%";
            where.append(" AND (full_name LIKE ? ESCAPE '!' OR email LIKE ? ESCAPE '!')");
            values.add(pattern);
            values.add(pattern);
        }
        if (status != null) {
            where.append(" AND status = ?");
            values.add(status.name());
        }
        long total = AdminSql.count(db, "SELECT COUNT(*) FROM users" + where, values.toArray());
        var items = new ArrayList<UserBean>();
        values.add(pageSize);
        values.add((long) (page - 1) * pageSize);
        try (var query = AdminSql.bind(db, """
                SELECT id, full_name, email, phone, role, status, created_at FROM users
                """ + where + " ORDER BY created_at DESC, id DESC LIMIT ? OFFSET ?", values.toArray());
             var rows = query.executeQuery()) {
            while (rows.next()) {
                items.add(new UserBean(rows.getInt("id"), rows.getString("full_name"), rows.getString("email"),
                        rows.getString("phone"), UserBean.Role.valueOf(rows.getString("role")),
                        UserBean.Status.valueOf(rows.getString("status")), rows.getObject("created_at", LocalDateTime.class)));
            }
        }
        return new PageResult<>(items, page, pageSize, total);
    }

    public void changeStatus(Connection db, int userId, UserBean.Status status) throws SQLException {
        try (var update = AdminSql.bind(db, "UPDATE users SET status = ? WHERE id = ?", status.name(), userId)) {
            update.executeUpdate();
        }
    }
}
