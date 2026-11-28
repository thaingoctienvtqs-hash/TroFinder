package vn.trofinder.model.dao.admin;

import java.sql.Connection;
import java.sql.SQLException;

public final class AdminCatalogDAO {
    public enum Catalog {
        AREAS("areas"), AMENITIES("amenities");

        private final String table;
        Catalog(String table) { this.table = table; }
    }

    public void create(Connection db, Catalog catalog, String name) throws SQLException {
        try (var query = AdminSql.bind(db, "INSERT INTO " + catalog.table + " (name) VALUES (?)", name)) {
            query.executeUpdate();
        }
    }

    public boolean update(Connection db, Catalog catalog, int id, String name) throws SQLException {
        String sql = "SELECT id FROM " + catalog.table + " WHERE id = ? FOR UPDATE";
        try (var query = AdminSql.bind(db, sql, id); var rows = query.executeQuery()) {
            if (!rows.next()) {
                return false;
            }
        }
        try (var query = AdminSql.bind(db, "UPDATE " + catalog.table + " SET name = ? WHERE id = ?", name, id)) {
            query.executeUpdate();
            return true;
        }
    }

    public boolean delete(Connection db, Catalog catalog, int id) throws SQLException {
        try (var query = AdminSql.bind(db, "DELETE FROM " + catalog.table + " WHERE id = ?", id)) {
            return query.executeUpdate() == 1;
        }
    }
}
