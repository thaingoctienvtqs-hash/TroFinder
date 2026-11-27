import vn.trofinder.util.DBUtil;
import vn.trofinder.util.PasswordUtil;

import javax.swing.text.MutableAttributeSet;
import javax.swing.text.html.HTML;
import javax.swing.text.html.HTMLEditorKit;
import javax.swing.text.html.parser.ParserDelegator;
import java.io.IOException;
import java.io.StringReader;
import java.net.URI;
import java.net.URLEncoder;
import java.net.http.HttpClient;
import java.net.http.HttpRequest;
import java.net.http.HttpResponse;
import java.nio.charset.StandardCharsets;
import java.sql.SQLException;
import java.time.Duration;
import java.util.ArrayList;
import java.util.List;
import java.util.Locale;
import java.util.Map;
import java.util.UUID;
import java.util.stream.Collectors;

class LocalSmoke {
    private static final String BASE = "http://127.0.0.1:8082/trofinder";
    private static final String DEMO_PASSWORD = "TroFinder-Demo-001!";
    private static final HttpClient HTTP = HttpClient.newBuilder()
            .connectTimeout(Duration.ofSeconds(5)).build();

    public static void main(String[] args) throws Exception {
        try {
            verifyDatabase();
            if (args.length == 1 && "--db-only".equals(args[0])) {
                return;
            }
            require(args.length == 0, "Unexpected smoke test argument");
            verifyHttp();
        } catch (SQLException error) {
            throw new AssertionError("JDBC smoke check failed with SQLSTATE " + error.getSQLState()
                    + " and code " + error.getErrorCode());
        }
    }

    private static void verifyDatabase() throws SQLException {
        try (var db = DBUtil.getConnection();
             var check = db.prepareStatement("SELECT DATABASE(), CURRENT_USER(), @@port");
             var row = check.executeQuery()) {
            require(row.next() && "trofinder".equals(row.getString(1))
                    && "trofinder_app@127.0.0.1".equals(row.getString(2)) && row.getInt(3) == 3306,
                    "Expected the dedicated app account in the XAMPP TroFinder schema");
        }

        try (var db = DBUtil.getConnection();
             var check = db.prepareStatement("SELECT role, status FROM users WHERE email = ?")) {
            verifyDemo(check, "an@example.test", "USER", "ACTIVE");
            verifyDemo(check, "chi@example.test", "USER", "LOCKED");
            verifyDemo(check, "admin@example.test", "ADMIN", "ACTIVE");
        }
        System.out.println("PASS LD-DB JDBC to trofinder on port 3306 as dedicated app user; demo roles verified");
    }

    private static void verifyDemo(java.sql.PreparedStatement check, String email, String role, String status)
            throws SQLException {
        check.setString(1, email);
        try (var row = check.executeQuery()) {
            require(row.next() && role.equals(row.getString(1)) && status.equals(row.getString(2)),
                    "A required demo account is missing or has an unexpected role or status");
        }
    }

    private static void verifyHttp() throws Exception {
        Reply home = get("/", null);
        require(home.status == 200 && home.body.contains("data-tf-page=\"home\""), "Home page did not open");
        System.out.println("PASS LD-01 home HTTP 200");

        String email = "task002-smoke-" + UUID.randomUUID() + "@example.test";
        String password = UUID.randomUUID() + "Aa1!";
        String name = "Người dùng kiểm thử Tiếng Việt";
        Reply register = get("/register", null);
        require(register.status == 200 && register.cookie != null, "Registration form did not open");
        Reply registered = post("/register", register.cookie, Map.of("csrfToken", register.token(),
                "fullName", name, "email", email, "phone", "", "password", password, "confirmation", password));
        require(registered.redirect(303, "/login"), "Registration did not redirect to login");
        try (var db = DBUtil.getConnection(); var query = db.prepareStatement(
                "SELECT full_name, role, status, password_hash FROM users WHERE email = ?")) {
            query.setString(1, email);
            try (var row = query.executeQuery()) {
                require(row.next() && name.equals(row.getString(1)) && "USER".equals(row.getString(2))
                        && "ACTIVE".equals(row.getString(3)) && PasswordUtil.verify(password.toCharArray(), row.getString(4)),
                        "JDBC did not find the newly registered demo user with expected fields");
            }
        }
        System.out.println("PASS LD-02 registration persisted in MariaDB and verified through JDBC");

        Reply user = login(email, password);
        require(user.redirect(303, "/user/account") && user.cookie != null, "User login did not redirect correctly");
        Reply account = get("/user/account", user.cookie);
        require(account.status == 200 && account.body.contains("data-tf-role=\"USER\"")
                && get("/admin/dashboard", user.cookie).status == 403, "User role boundary failed");
        System.out.println("PASS LD-03 User login and Admin denial HTTP 403");

        Reply admin = login("admin@example.test", DEMO_PASSWORD);
        require(admin.redirect(303, "/admin/dashboard") && admin.cookie != null, "Admin login redirect failed");
        Reply dashboard = get("/admin/dashboard", admin.cookie);
        require(dashboard.status == 200 && dashboard.body.contains("data-tf-role=\"ADMIN\""), "Admin dashboard did not open");
        System.out.println("PASS LD-04 Admin login and dashboard HTTP 200");

        Reply locked = login("chi@example.test", DEMO_PASSWORD);
        require(locked.status == 400 && locked.cookie == null, "Locked account was not rejected");
        System.out.println("PASS LD-05 LOCKED account rejected");

        Reply logout = post("/logout", user.cookie, Map.of("csrfToken", account.token()));
        require(logout.redirect(303, "/home") && get("/user/account", user.cookie).redirect(302, "/login"),
                "User session still works after logout");
        Reply adminLogout = post("/logout", admin.cookie, Map.of("csrfToken", dashboard.token()));
        require(adminLogout.redirect(303, "/home") && get("/admin/dashboard", admin.cookie).redirect(302, "/login"),
                "Admin session still works after logout");
        System.out.println("PASS LD-06 logout and invalidated User/Admin sessions");

        require(home.contentType.toLowerCase(Locale.ROOT).contains("charset=utf-8")
                && home.body.contains("Đăng nhập") && account.body.contains(name),
                "Vietnamese text did not render as expected");
        System.out.println("PASS LD-07 UTF-8 Vietnamese rendered and persisted");
    }

    private static Reply login(String email, String password) throws Exception {
        Reply form = get("/login", null);
        require(form.status == 200 && form.cookie != null, "Login form did not open");
        return post("/login", form.cookie, Map.of("csrfToken", form.token(), "email", email, "password", password));
    }

    private static Reply get(String path, String cookie) throws IOException, InterruptedException {
        return send(request(path, cookie).GET());
    }

    private static Reply post(String path, String cookie, Map<String, String> fields)
            throws IOException, InterruptedException {
        String body = fields.entrySet().stream()
                .map(field -> URLEncoder.encode(field.getKey(), StandardCharsets.UTF_8) + "="
                        + URLEncoder.encode(field.getValue(), StandardCharsets.UTF_8))
                .collect(Collectors.joining("&"));
        return send(request(path, cookie).header("Content-Type", "application/x-www-form-urlencoded; charset=UTF-8")
                .POST(HttpRequest.BodyPublishers.ofString(body)));
    }

    private static HttpRequest.Builder request(String path, String cookie) {
        var request = HttpRequest.newBuilder(URI.create(BASE + path)).timeout(Duration.ofSeconds(12));
        return cookie == null ? request : request.header("Cookie", cookie);
    }

    private static Reply send(HttpRequest.Builder request) throws IOException, InterruptedException {
        var result = HTTP.send(request.build(), HttpResponse.BodyHandlers.ofString(StandardCharsets.UTF_8));
        String cookie = result.headers().allValues("Set-Cookie").stream().filter(value -> value.startsWith("JSESSIONID="))
                .map(value -> value.split(";", 2)[0]).findFirst().orElse(null);
        return new Reply(result.statusCode(), result.headers().firstValue("Location").orElse(""),
                result.headers().firstValue("Content-Type").orElse(""), cookie, result.body());
    }

    private static void require(boolean condition, String message) {
        if (!condition) {
            throw new AssertionError(message);
        }
    }

    private record Reply(int status, String location, String contentType, String cookie, String body) {
        boolean redirect(int targetStatus, String path) {
            return status == targetStatus && (location.equals(BASE + path) || location.equals("/trofinder" + path));
        }

        String token() throws IOException {
            List<String> tokens = new ArrayList<>();
            new ParserDelegator().parse(new StringReader(body), new HTMLEditorKit.ParserCallback() {
                @Override
                public void handleSimpleTag(HTML.Tag tag, MutableAttributeSet attributes, int pos) {
                    if (tag == HTML.Tag.INPUT && "csrfToken".equals(attributes.getAttribute(HTML.Attribute.NAME))
                            && "hidden".equals(attributes.getAttribute(HTML.Attribute.TYPE))) {
                        tokens.add(String.valueOf(attributes.getAttribute(HTML.Attribute.VALUE)));
                    }
                }
            }, true);
            require(tokens.size() == 1 && tokens.get(0).matches("[A-Za-z0-9_-]{43}"), "Expected one hidden CSRF token");
            return tokens.get(0);
        }
    }
}
