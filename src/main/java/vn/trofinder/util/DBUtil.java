package vn.trofinder.util;

import java.io.IOException;
import java.io.Reader;
import java.nio.charset.StandardCharsets;
import java.nio.file.Files;
import java.nio.file.Path;
import java.sql.Connection;
import java.sql.DriverManager;
import java.sql.SQLException;
import java.util.Properties;

public final class DBUtil {
    private DBUtil() { }

    public static Connection getConnection() throws SQLException {
        String configFile = System.getProperty("trofinder.db.config");
        if (configFile == null || configFile.isBlank()) {
            configFile = System.getenv("TROFINDER_DB_CONFIG");
        }
        if (configFile == null || configFile.isBlank()) {
            throw new SQLException("TroFinder database configuration is missing.");
        }

        Properties config = new Properties();
        try (Reader reader = Files.newBufferedReader(Path.of(configFile), StandardCharsets.UTF_8)) {
            config.load(reader);
        } catch (IOException | IllegalArgumentException e) {
            throw new SQLException("TroFinder database configuration could not be read.");
        }
        String url = config.getProperty("db.url", "").strip();
        String user = config.getProperty("db.user", "").strip();
        String password = config.getProperty("db.password");
        if (!url.startsWith("jdbc:mariadb://") || user.isEmpty() || password == null) {
            throw new SQLException("TroFinder database configuration is invalid.");
        }

        // Tomcat can initialize JDBC before a webapp's driver is visible to DriverManager.
        try {
            Class.forName("org.mariadb.jdbc.Driver", true, DBUtil.class.getClassLoader());
        } catch (ClassNotFoundException e) {
            throw new SQLException("MariaDB Connector/J is unavailable.");
        }
        return DriverManager.getConnection(url, user, password);
    }
}
