package vn.trofinder.model.dao.auth;

import vn.trofinder.model.bean.UserBean;
import vn.trofinder.util.DBUtil;

import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.time.LocalDateTime;
import java.util.Optional;

public final class AuthDAO {
    private static final String USER_COLUMNS = "id, full_name, email, phone, role, status, created_at";

    public record Credentials(UserBean user, String passwordHash) { }

    public Optional<Credentials> findByEmail(String email) throws SQLException {
        String sql = "SELECT " + USER_COLUMNS + ", password_hash FROM users WHERE email = ?";
        try (Connection connection = DBUtil.getConnection();
             PreparedStatement statement = connection.prepareStatement(sql)) {
            statement.setString(1, email);
            try (ResultSet row = statement.executeQuery()) {
                return row.next()
                        ? Optional.of(new Credentials(readUser(row), row.getString("password_hash")))
                        : Optional.empty();
            }
        }
    }

    public Optional<UserBean> findById(int id) throws SQLException {
        String sql = "SELECT " + USER_COLUMNS + " FROM users WHERE id = ?";
        try (Connection connection = DBUtil.getConnection();
             PreparedStatement statement = connection.prepareStatement(sql)) {
            statement.setInt(1, id);
            try (ResultSet row = statement.executeQuery()) {
                return row.next() ? Optional.of(readUser(row)) : Optional.empty();
            }
        }
    }

    public boolean insertUser(String fullName, String email, String hash, String phone) throws SQLException {
        String sql = """
                INSERT INTO users (full_name, email, password_hash, phone, role, status)
                VALUES (?, ?, ?, ?, 'USER', 'ACTIVE')
                """;
        try (Connection connection = DBUtil.getConnection();
             PreparedStatement statement = connection.prepareStatement(sql)) {
            statement.setString(1, fullName);
            statement.setString(2, email);
            statement.setString(3, hash);
            statement.setString(4, phone);
            statement.executeUpdate();
            return true;
        } catch (SQLException e) {
            // Email is the only unique value supplied to this INSERT.
            if (e.getErrorCode() == 1062 && "23000".equals(e.getSQLState())) {
                return false;
            }
            throw e;
        }
    }

    private UserBean readUser(ResultSet row) throws SQLException {
        return new UserBean(row.getInt("id"), row.getString("full_name"), row.getString("email"),
                row.getString("phone"), UserBean.Role.valueOf(row.getString("role")),
                UserBean.Status.valueOf(row.getString("status")),
                row.getObject("created_at", LocalDateTime.class));
    }
}
