import vn.trofinder.model.bean.UserBean;
import vn.trofinder.model.bean.AmenityBean;
import vn.trofinder.model.bean.AreaBean;
import vn.trofinder.model.bo.catalog.CatalogBO;
import vn.trofinder.util.DBUtil;
import vn.trofinder.util.PasswordUtil;

import java.net.URI;
import java.io.IOException;
import java.io.StringReader;
import java.net.URLEncoder;
import java.net.http.HttpClient;
import java.net.http.HttpRequest;
import java.net.http.HttpResponse;
import java.nio.charset.StandardCharsets;
import java.nio.file.Files;
import java.nio.file.Path;
import java.sql.Connection;
import java.sql.SQLException;
import java.time.Duration;
import java.util.Arrays;
import java.util.ArrayList;
import java.util.HashMap;
import java.util.List;
import java.util.Map;
import java.util.Set;
import java.util.UUID;
import java.util.regex.Pattern;
import java.util.stream.Collectors;
import javax.swing.text.AttributeSet;
import javax.swing.text.MutableAttributeSet;
import javax.swing.text.html.HTML;
import javax.swing.text.html.HTMLEditorKit;
import javax.swing.text.html.parser.ParserDelegator;

class FoundationCheck {
    private static final String DEMO_PASSWORD = "TroFinder-Demo-001!";
    private static final String TEST_PASSWORD = "Mật khẩu kiểm thử 🌿";
    private static final Pattern TOKEN = Pattern.compile("[A-Za-z0-9_-]{43}");
    private static final HttpClient HTTP = HttpClient.newBuilder().connectTimeout(Duration.ofSeconds(4)).build();
    private static String base;

    public static void main(String[] args) throws Exception {
        base = args[0];
        check(base.equals("http://127.0.0.1:18081/trofinder"), "TEST-GUARD Loopback test port and context");
        try (Connection connection = DBUtil.getConnection()) {
            check(connection.getCatalog().equals("trofinder")
                    && connection.getMetaData().getURL().startsWith("jdbc:mariadb://127.0.0.1:13306/trofinder"),
                    "DB-01 JDBC connects to isolated TroFinder");
            verifySchema(connection);
        }
        verifyCatalog();

        Reply home = get("/", null);
        check(home.status == 200 && home.cookie == null && home.contentType.toLowerCase(java.util.Locale.ROOT).contains("charset=utf-8")
                        && home.html().marker("data-tf-page", "home")
                        && home.html().link("/login") && home.html().link("/register"),
                "RT-01 WAR root renders UTF-8 JSP/JSTL without creating a guest session");
        check(get("/WEB-INF/views/public/login.jsp", null).status == 404, "RT-02 JSP is protected");
        Reply missing = get("/missing", null);
        check(missing.status == 404 && missing.html().marker("data-tf-error", "404") && missing.html().link("/home"),
                "RT-03 Friendly 404");

        for (String area : new String[]{"/user/account", "/admin/dashboard"}) {
            check(get(area, null).redirect(302, "/login"), "AZ-01 Guest blocked at " + area);
        }

        String email = "task001-" + UUID.randomUUID() + "@example.test";
        Reply form = get("/register", null);
        String initialCookie = form.cookie;
        String initialToken = form.form("/register").token();
        check(initialCookie != null && form.httpOnly, "SEC-01 Session cookie is HttpOnly");

        Reply noToken = post("/register", initialCookie, Map.of("email", email));
        Reply wrongToken = post("/register", initialCookie, Map.of("csrfToken", "x".repeat(43)));
        Reply queryToken = post("/register?csrfToken=" + initialToken, initialCookie, Map.of());
        check(noToken.status == 403 && wrongToken.status == 403 && queryToken.status == 403
                && noToken.html().marker("data-tf-error", "403"), "SEC-02 CSRF rejects missing, wrong and query tokens");
        verifyCsrfFormats(initialCookie, initialToken);

        String name = "Nguyễn O’An O'Reilly <kiểm thử> 🌿";
        Reply malformed = post("/register", initialCookie,
                registration(initialToken, name, "sai'dinh'dang", "short"));
        check(malformed.status == 400 && malformed.html().marker("data-tf-field-error", "email")
                && malformed.html().marker("data-tf-field-error", "password")
                && name.equals(malformed.form("/register").fields.get("fullName").value)
                && malformed.body.contains("&lt;kiểm thử&gt;")
                && !malformed.body.contains("<kiểm thử>"), "AU-01 Invalid email and password, escaped form values");

        Reply registered = post("/register", initialCookie, registration(initialToken, name, email, TEST_PASSWORD));
        check(registered.redirect(303, "/login"), "AU-02 Registration uses PRG");
        Reply loginForm = get("/login", initialCookie);
        check(loginForm.html().marker("data-tf-flash", "registered")
                && !get("/login", initialCookie).html().marker("data-tf-flash", "registered"),
                "AU-03 Registration flash appears once");
        Reply duplicate = post("/register", initialCookie, registration(initialToken, name,
                email.toUpperCase(java.util.Locale.ROOT), TEST_PASSWORD));
        check(duplicate.status == 400 && duplicate.html().marker("data-tf-field-error", "email"),
                "AU-04 Case-insensitive duplicate email");

        int id;
        try (Connection connection = DBUtil.getConnection();
             var query = connection.prepareStatement("SELECT id, full_name, password_hash, role, status FROM users WHERE email = ?")) {
            query.setString(1, email);
            try (var row = query.executeQuery()) {
                check(row.next() && name.equals(row.getString("full_name"))
                        && row.getString("role").equals("USER") && row.getString("status").equals("ACTIVE")
                        && PasswordUtil.verify(TEST_PASSWORD.toCharArray(), row.getString("password_hash")),
                        "DB-05 UTF-8 round trip, bound values, USER default, PBKDF2 persisted");
                id = row.getInt("id");
            }
        }

        check(post("/login", initialCookie, login(initialToken, email, "wrong password")).status == 400
                && post("/login", initialCookie, login(initialToken, "bad'email@example.test", TEST_PASSWORD)).status == 400,
                "AU-05 Incorrect password and malformed email rejected");
        Reply signedIn = post("/login", initialCookie, login(initialToken, email, TEST_PASSWORD));
        check(signedIn.redirect(303, "/user/account") && signedIn.cookie != null
                && !initialCookie.equals(signedIn.cookie) && get("/user/account", initialCookie).redirect(302, "/login"),
                "AU-06 Login replaces session and old session cannot enter");
        Reply account = get("/user/account", signedIn.cookie);
        check(account.status == 200 && get("/home", signedIn.cookie).html().link("/user/account")
                && account.body.contains("&lt;kiểm thử&gt;")
                && !account.body.contains("<kiểm thử>") && !account.body.contains("pbkdf2-sha256")
                && !account.body.contains(TEST_PASSWORD)
                && !account.form("/logout").token().equals(initialToken)
                && Arrays.stream(UserBean.class.getDeclaredFields()).noneMatch(field -> {
                    String fieldName = field.getName().toLowerCase(java.util.Locale.ROOT);
                    return fieldName.contains("password") || fieldName.contains("hash");
                }), "SEC-03 Stored value escaped, session bean has no password/hash, CSRF rotated");
        check(get("/admin/dashboard?role=ADMIN&userId=1", signedIn.cookie).status == 403,
                "AZ-02 User cannot gain Admin with client parameters");
        check(get("/logout", signedIn.cookie).status == 405 && get("/user/account", signedIn.cookie).status == 200,
                "AU-07 GET logout cannot change the session");
        check(post("/logout", signedIn.cookie, Map.of("csrfToken", initialToken)).status == 403
                && post("/logout", signedIn.cookie, Map.of("csrfToken", account.form("/logout").token())).redirect(303, "/home")
                && get("/user/account", signedIn.cookie).redirect(302, "/login"),
                "AU-08 Logout requires current token and invalidates session");

        Reply admin = demoLogin("admin@example.test");
        Reply dashboard = get("/admin/dashboard", admin.cookie);
        check(admin.redirect(303, "/admin/dashboard") && dashboard.status == 200
                && get("/user/account", admin.cookie).status == 403, "AZ-03 Admin allowed in Admin area with distinct roles");
        check(dashboard.html().marker("data-tf-page", "account") && dashboard.html().marker("data-tf-role", "ADMIN")
                && account.html().marker("data-tf-role", "USER"),
                "F01-01 Admin dashboard route serves the Admin account contract");
        check(form.form("/register").hasFields("csrfToken", "fullName", "email", "phone", "password", "confirmation")
                && loginForm.form("/login").hasFields("csrfToken", "email", "password")
                && account.form("/logout").hasFields("csrfToken") && dashboard.form("/logout").hasFields("csrfToken"),
                "F07-01 POST form actions, named controls and unique hidden tokens are stable");
        Reply seededUser = demoLogin("an@example.test");
        check(seededUser.redirect(303, "/user/account") && get("/user/account", seededUser.cookie).status == 200
                && get("/user/account", demoLogin("binh@example.test").cookie).status == 200
                && demoLogin("chi@example.test").status == 400, "AU-09 Seeded Users work and locked User cannot login");

        Reply secondForm = get("/login", null);
        Reply secondLogin = post("/login", secondForm.cookie, login(secondForm.form("/login").token(), email, TEST_PASSWORD));
        check(secondLogin.redirect(303, "/user/account")
                && get("/user/account", secondLogin.cookie).status == 200, "AU-10 New session before account lock");
        try {
            setStatus(id, "LOCKED");
            check(get("/user/account", secondLogin.cookie).redirect(302, "/login"), "AZ-04 Lock revokes active session");
        } finally {
            setStatus(id, "ACTIVE");
        }
        check(get("/user/account", secondLogin.cookie).redirect(302, "/login"),
                "AZ-05 Locked session stays invalid after unlock");
        Reply thirdForm = get("/login", null);
        Reply thirdLogin = post("/login", thirdForm.cookie, login(thirdForm.form("/login").token(), email, TEST_PASSWORD));
        if (!thirdLogin.redirect(303, "/user/account") || thirdLogin.cookie == null) {
            throw new AssertionError("Expected a new authenticated session before a lock/unlock without requests.");
        }
        setStatus(id, "LOCKED");
        setStatus(id, "ACTIVE");
        check(get("/user/account", thirdLogin.cookie).status == 200,
                "F04-01 A session survives lock/unlock when no request observes LOCKED");
        verifyDatabaseError(Path.of(System.getenv("TROFINDER_DB_CONFIG")));
    }

    private static void verifySchema(Connection connection) throws SQLException {
        check(scalar(connection, """
                SELECT COUNT(*) FROM information_schema.tables
                WHERE table_schema=DATABASE() AND engine='InnoDB' AND table_collation='utf8mb4_unicode_ci'
                """) == 7 && scalar(connection, """
                SELECT COUNT(*) FROM information_schema.table_constraints
                WHERE constraint_schema=DATABASE() AND constraint_type='PRIMARY KEY'
                """) == 7, "DB-02 Seven InnoDB utf8mb4 tables and primary keys");
        check(scalar(connection, "SELECT COUNT(*) FROM users WHERE email IN ('admin@example.test','an@example.test','binh@example.test','chi@example.test')") == 4
                && scalar(connection, "SELECT COUNT(*) FROM areas") == 6
                && scalar(connection, "SELECT COUNT(*) FROM amenities") == 8
                && scalar(connection, "SELECT COUNT(*) FROM rooms") == 6
                && scalar(connection, "SELECT COUNT(*) FROM favorites") == 1
                && scalar(connection, "SELECT COUNT(*) FROM room_amenities") == 2
                && scalar(connection, "SELECT COUNT(*) FROM room_images") == 0
                && scalar(connection, """
                   SELECT COUNT(*) FROM rooms r JOIN users u ON u.id=r.owner_id
                   WHERE r.approval_status='APPROVED' AND r.availability='AVAILABLE' AND u.status='ACTIVE'
                   """) == 2, "DB-03 Seed and database visibility predicate");

        connection.setAutoCommit(false);
        try {
            expectSqlError(connection, "INSERT INTO areas(name) VALUES ('Liên Chiểu')", 1062);
            expectSqlError(connection, "INSERT INTO favorites(user_id,room_id) SELECT user_id,room_id FROM favorites", 1062);
            expectSqlError(connection, "UPDATE rooms SET owner_id=-1 WHERE id=(SELECT MIN(id) FROM rooms)", 1452);
            expectSqlError(connection, "DELETE FROM areas WHERE id=(SELECT MIN(area_id) FROM rooms)", 1451);
            expectSqlError(connection, "DELETE FROM users WHERE id=(SELECT MIN(owner_id) FROM rooms)", 1451);
            expectSqlError(connection, "DELETE FROM amenities WHERE id=(SELECT MIN(amenity_id) FROM room_amenities)", 1451);
            try (var unused = connection.prepareStatement("DELETE FROM amenities WHERE name = ?")) {
                unused.setString(1, "Ban công");
                check(unused.executeUpdate() == 1 && scalar(connection, "SELECT COUNT(*) FROM room_amenities") == 2
                        && scalar(connection, "SELECT COUNT(*) FROM rooms WHERE content_revision <> 1") == 0,
                        "F03-02 Referenced amenity deletion is rejected; unused deletion leaves links and revisions intact");
            }
            expectSqlError(connection, "UPDATE rooms SET price=0 WHERE id=(SELECT MIN(id) FROM rooms)", 4025);
            expectSqlError(connection, "UPDATE rooms SET area_m2=0 WHERE id=(SELECT MIN(id) FROM rooms)", 4025);
            expectSqlError(connection, "UPDATE rooms SET reject_reason=NULL WHERE approval_status='REJECTED'", 4025);
            try (var statement = connection.prepareStatement("""
                    INSERT INTO room_images(room_id,file_name)
                    SELECT room_id, 'foundation-constraint-fixture.jpg' FROM favorites
                    """)) {
                statement.executeUpdate();
            }
            try (var statement = connection.prepareStatement("DELETE FROM rooms WHERE title = ?")) {
                statement.setString(1, "Phòng có ban công");
                check(statement.executeUpdate() == 1 && scalar(connection, "SELECT COUNT(*) FROM favorites") == 0
                        && scalar(connection, "SELECT COUNT(*) FROM room_images") == 0,
                        "DB-04 Unique, FK/cascade/restrict and CHECK constraints");
            }
        } finally {
            connection.rollback();
            connection.setAutoCommit(true);
        }
    }

    private static void verifyCatalog() throws SQLException {
        var catalog = new CatalogBO();
        var areas = catalog.findAllAreas();
        var amenities = catalog.findAllAmenities();
        check(areas.stream().allMatch(area -> area.getId() > 0)
                && areas.stream().map(AreaBean::getName).toList().equals(List.of(
                        "Cẩm Lệ", "Hải Châu", "Liên Chiểu", "Ngũ Hành Sơn", "Sơn Trà", "Thanh Khê"))
                && amenities.stream().allMatch(amenity -> amenity.getId() > 0)
                && amenities.stream().map(AmenityBean::getName).toList().equals(List.of(
                        "Ban công", "Bếp riêng", "Chỗ để xe", "Gác lửng", "Máy giặt", "Máy lạnh", "WC riêng", "Wi-Fi")),
                "F05-01 Shared catalog reads both ordered lists and maps IDs from MariaDB");
    }

    private static void verifyCsrfFormats(String cookie, String token) throws Exception {
        String duplicateBody = "csrfToken=" + token + "&csrfToken=" + token;
        Reply duplicate = postBody("/register", cookie, "application/x-www-form-urlencoded", duplicateBody);
        String form = "--trofinder-qa\r\nContent-Disposition: form-data; name=\"csrfToken\"\r\n\r\n"
                + token + "\r\n--trofinder-qa--\r\n";
        Reply multipart = postBody("/register", cookie, "multipart/form-data; boundary=trofinder-qa", form);
        check(duplicate.status == 403 && multipart.status == 403
                && duplicate.html().marker("data-tf-error", "403") && multipart.html().marker("data-tf-error", "403"),
                "F02-01 Duplicate body token and multipart on a Foundation route are rejected");
    }

    private static int scalar(Connection connection, String sql) throws SQLException {
        try (var statement = connection.prepareStatement(sql); var result = statement.executeQuery()) {
            result.next();
            return result.getInt(1);
        }
    }

    private static void expectSqlError(Connection connection, String sql, int code) throws SQLException {
        try (var statement = connection.prepareStatement(sql)) {
            statement.executeUpdate();
            throw new AssertionError("Constraint accepted an invalid test row");
        } catch (SQLException e) {
            if (e.getErrorCode() != code) {
                throw new AssertionError("Unexpected constraint error code " + e.getErrorCode());
            }
        }
    }

    private static void setStatus(int id, String status) throws SQLException {
        try (Connection connection = DBUtil.getConnection();
             var statement = connection.prepareStatement("UPDATE users SET status=? WHERE id=?")) {
            statement.setString(1, status);
            statement.setInt(2, id);
            if (statement.executeUpdate() != 1) {
                throw new AssertionError("Test account status did not change");
            }
        }
    }

    private static void verifyDatabaseError(Path config) throws Exception {
        Path paused = config.resolveSibling("paused-test.properties");
        String credentials = Files.readString(config);
        String password = credentials.lines().filter(line -> line.startsWith("db.password="))
                .findFirst().orElseThrow().substring("db.password=".length());
        Files.move(config, paused);
        try {
            Reply form = get("/login", null);
            Reply error = post("/login", form.cookie, login(form.form("/login").token(), "admin@example.test", DEMO_PASSWORD));
            check(error.status == 500 && error.html().marker("data-tf-error", "500")
                    && error.html().link("/home") && !error.body.contains("SQLException")
                    && !error.body.contains("jdbc:") && !error.body.contains(password),
                    "SEC-04 Configuration failure returns friendly 500 without credentials or trace");
        } finally {
            Files.move(paused, config);
        }
    }

    private static Map<String, String> registration(String token, String name, String email, String password) {
        return Map.of("csrfToken", token, "fullName", name, "email", email, "password", password,
                "confirmation", password, "phone", "+84000000000", "role", "ADMIN", "userId", "1");
    }

    private static Map<String, String> login(String token, String email, String password) {
        return Map.of("csrfToken", token, "email", email, "password", password);
    }

    private static Reply demoLogin(String email) throws Exception {
        Reply form = get("/login", null);
        return post("/login", form.cookie, login(form.form("/login").token(), email, DEMO_PASSWORD));
    }

    private static Reply get(String path, String cookie) throws Exception {
        return send(request(path, cookie).GET());
    }

    private static Reply post(String path, String cookie, Map<String, String> values) throws Exception {
        String form = values.entrySet().stream()
                .map(entry -> entry.getKey() + "=" + URLEncoder.encode(entry.getValue(), StandardCharsets.UTF_8))
                .collect(Collectors.joining("&"));
        return postBody(path, cookie, "application/x-www-form-urlencoded", form);
    }

    private static Reply postBody(String path, String cookie, String type, String body) throws Exception {
        return send(request(path, cookie).header("Content-Type", type)
                .POST(HttpRequest.BodyPublishers.ofString(body)));
    }

    private static HttpRequest.Builder request(String path, String cookie) {
        var request = HttpRequest.newBuilder(URI.create(base + path)).timeout(Duration.ofSeconds(12));
        return cookie == null ? request : request.header("Cookie", cookie);
    }

    private static Reply send(HttpRequest.Builder request) throws Exception {
        var response = HTTP.send(request.build(), HttpResponse.BodyHandlers.ofString(StandardCharsets.UTF_8));
        String sessionCookie = response.headers().allValues("Set-Cookie").stream()
                .filter(value -> value.startsWith("JSESSIONID=")).findFirst().orElse("");
        String location = response.headers().firstValue("Location").orElse("");
        return new Reply(response.statusCode(), location, sessionCookie.isEmpty() ? null : sessionCookie.split(";", 2)[0],
                sessionCookie.contains("HttpOnly"), response.headers().firstValue("Content-Type").orElse(""), response.body());
    }

    private static void check(boolean condition, String label) {
        if (!condition) {
            throw new AssertionError("FAIL " + label);
        }
        System.out.println("PASS " + label);
    }

    private record Reply(int status, String location, String cookie, boolean httpOnly, String contentType, String body) {
        boolean redirect(int statusCode, String path) {
            return status == statusCode && (location.equals("/trofinder" + path) || location.equals(base + path));
        }

        Html html() throws IOException {
            Html html = new Html();
            new ParserDelegator().parse(new StringReader(body), html, true);
            return html;
        }

        Form form(String path) throws IOException {
            return html().forms.stream()
                    .filter(form -> form.action.equals("/trofinder" + path) && "post".equalsIgnoreCase(form.method))
                    .findFirst().orElseThrow(() -> new AssertionError("Missing POST form for " + path + ", HTTP " + status));
        }
    }

    private record Field(String type, String value) { }

    private record Form(String action, String method, Map<String, Field> fields) {
        boolean hasFields(String... names) {
            token();
            return fields.keySet().containsAll(Set.of(names));
        }

        String token() {
            Field field = fields.get("csrfToken");
            if (field == null || !"hidden".equalsIgnoreCase(field.type) || !TOKEN.matcher(field.value).matches()) {
                throw new AssertionError("Expected a hidden CSRF token for " + action);
            }
            return field.value;
        }
    }

    private static final class Html extends HTMLEditorKit.ParserCallback {
        private final List<Form> forms = new ArrayList<>();
        private final List<AttributeSet> elements = new ArrayList<>();
        private final List<String> links = new ArrayList<>();
        private Form currentForm;

        @Override
        public void handleStartTag(HTML.Tag tag, MutableAttributeSet attrs, int position) {
            if (tag == HTML.Tag.FORM) {
                currentForm = new Form(value(attrs, HTML.Attribute.ACTION), value(attrs, HTML.Attribute.METHOD),
                        new HashMap<>());
                forms.add(currentForm);
            } else if (tag == HTML.Tag.A) {
                links.add(value(attrs, HTML.Attribute.HREF));
            }
            elements.add(attrs.copyAttributes());
        }

        @Override
        public void handleSimpleTag(HTML.Tag tag, MutableAttributeSet attrs, int position) {
            elements.add(attrs.copyAttributes());
            if (tag == HTML.Tag.INPUT && currentForm != null) {
                var name = value(attrs, HTML.Attribute.NAME);
                var field = new Field(value(attrs, HTML.Attribute.TYPE), value(attrs, HTML.Attribute.VALUE));
                if (currentForm.fields.put(name, field) != null && "csrfToken".equals(name)) {
                    throw new AssertionError("Duplicate CSRF input in " + currentForm.action);
                }
            }
        }

        @Override
        public void handleEndTag(HTML.Tag tag, int position) {
            if (tag == HTML.Tag.FORM) {
                currentForm = null;
            }
        }

        boolean marker(String name, String expected) {
            return elements.stream().anyMatch(attrs -> expected.equals(value(attrs, name)));
        }

        boolean link(String path) {
            return links.contains("/trofinder" + path);
        }

        private static String value(AttributeSet attrs, Object key) {
            Object value = attrs.getAttribute(key);
            return value == null ? "" : value.toString();
        }
    }
}
