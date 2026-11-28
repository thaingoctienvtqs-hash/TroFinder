import vn.trofinder.util.DBUtil;

import java.net.URI;
import java.net.URLEncoder;
import java.net.http.HttpClient;
import java.net.http.HttpRequest;
import java.net.http.HttpResponse;
import java.nio.charset.StandardCharsets;
import java.sql.Connection;
import java.sql.SQLException;
import java.time.Duration;
import java.util.Arrays;
import java.util.List;
import java.util.Set;
import java.util.regex.Pattern;
import java.util.stream.Collectors;

class PublicFavoriteCheck {
    private static final String BASE = "http://127.0.0.1:18081/trofinder";
    private static final String TOGGLE = "/user/favorites/toggle";
    private static final String DEMO = "TroFinder-Demo-001!";
    private static final HttpClient HTTP = HttpClient.newBuilder().connectTimeout(Duration.ofSeconds(4)).build();
    private static final Pattern TOKEN = Pattern.compile("name=\"csrfToken\"\\s+value=\"([A-Za-z0-9_-]{43})\"");

    private record Session(String cookie, String token) { }

    public static void main(String[] args) throws Exception {
        if (args.length != 2 || !BASE.equals(args[0]) || !Set.of("deferred", "enabled").contains(args[1])) {
            throw new AssertionError("Use the disposable loopback fixture.");
        }
        boolean enabled = "enabled".equals(args[1]);
        try (var db = DBUtil.getConnection()) {
            require(db.getMetaData().getURL().startsWith("jdbc:mariadb://127.0.0.1:13306/trofinder"), "DB guard");
            int user = id(db, "SELECT id FROM users WHERE email = ?", "an@example.test");
            int otherUser = id(db, "SELECT id FROM users WHERE email = ?", "binh@example.test");
            int adminUser = id(db, "SELECT id FROM users WHERE email = ?", "admin@example.test");
            int newest = id(db, "SELECT id FROM rooms WHERE title LIKE ?", "QA007-12 %");
            int first = id(db, "SELECT id FROM rooms WHERE title LIKE ?", "QA007-01 %");
            int hidden = id(db, "SELECT id FROM rooms WHERE title = ?", "Phòng chờ duyệt");
            int rented = id(db, "SELECT id FROM rooms WHERE title = ?", "Phòng đã cho thuê");
            for (int room : List.of(newest, first, hidden, rented)) {
                execute(db, "INSERT INTO favorites (user_id, room_id) VALUES (?, ?)", user, room);
            }
            execute(db, "INSERT INTO favorites (user_id, room_id) VALUES (?, ?)", adminUser, newest);
            try {
                var signedIn = login("an@example.test", "/user/account");
                var other = login("binh@example.test", "/user/account");
                var admin = login("admin@example.test", "/admin/dashboard");
                String detail = "/room?id=" + first;
                for (String route : List.of("/", "/home", "/rooms?keyword=QA007", detail)) {
                    var guest = attributes(route, null, Set.of(), false);
                    require(guest.headers().firstValue("Set-Cookie").isEmpty()
                                    && !header(guest, "X-QA-Has-Session").equals("true"), "Guest session on " + route);
                    attributes(route, admin, Set.of(), false);
                }
                pass("F10A-01 Guest and Admin see empty sets, no Favorite token; Guest receives no session");

                attributes("/", signedIn, Set.of(newest), enabled);
                attributes("/home", signedIn, Set.of(newest), enabled);
                attributes("/rooms?keyword=QA007", signedIn, Set.of(newest), enabled);
                attributes("/rooms?keyword=QA007&page=2", signedIn, Set.of(first), enabled);
                attributes(detail, signedIn, Set.of(first), enabled);
                attributes(detail, other, Set.of(), enabled);
                attributes("/rooms?keyword=QA007&page=100", signedIn, Set.of(), false);
                require(header(get(detail, signedIn), "Cache-Control").equals("private, no-store"), "Detail cache");
                pass("F10A-02 Home, Search and Detail isolate by user and visible IDs; empty page has no token");
                pass("F10A-03 CSRF request attribute matches " + args[1] + " form readiness"
                        + (enabled ? "; public Favorite forms active" : "; HTML remains deferred"));

                attributes("/room?id=" + rented, signedIn, Set.of(rented), enabled);
                attributes("/rooms?keyword=" + enc("đã cho thuê"), signedIn, Set.of(), false);
                attributes("/rooms?keyword=" + enc("đã cho thuê") + "&includeRented=true", signedIn, Set.of(rented), enabled);
                status(get("/room?id=" + hidden, signedIn), 404);
                attributes("/rooms?keyword=" + enc("Phòng chờ duyệt"), signedIn, Set.of(), false);
                execute(db, "UPDATE users SET status='LOCKED' WHERE id=?", otherUser);
                try {
                    attributes(detail, other, Set.of(), false);
                    status(post(TOGGLE, other, "roomId=" + first), 302);
                } finally {
                    execute(db, "UPDATE users SET status='ACTIVE' WHERE id=?", otherUser);
                }
                pass("F10A-04 Favorite preserves RENTED visibility and excludes hidden rooms and locked sessions");

                status(post(TOGGLE, signedIn, "roomId=" + first + "&returnTo=detail"), 403);
                String search = searchContext(db);
                attributes("/rooms?" + search, signedIn, Set.of(first), enabled);
                var toggled = post(TOGGLE, signedIn, "roomId=" + first + "&returnTo=search&"
                        + search + "&csrfToken=" + enc(signedIn.token()));
                status(toggled, 303);
                require(header(toggled, "Location").equals("/trofinder/rooms?" + search), "Search PRG lost a filter");
                attributes("/rooms?" + search, signedIn, Set.of(), enabled);
                attributes(detail, signedIn, Set.of(), enabled);
                var restored = post(TOGGLE, signedIn, "roomId=" + first + "&returnTo=detail&csrfToken=" + enc(signedIn.token()));
                status(restored, 303);
                require(header(restored, "Location").equals("/trofinder" + detail), "Detail PRG");
                attributes(detail, signedIn, Set.of(first), enabled);
                pass("F10A-05 Favorite toggle preserves every Search filter, rejects missing CSRF and refreshes status after 303");
            } finally {
                execute(db, "DELETE FROM favorites WHERE user_id = ? AND room_id IN (?, ?, ?, ?)",
                        user, newest, first, hidden, rented);
                execute(db, "DELETE FROM favorites WHERE user_id = ? AND room_id = ?", adminUser, newest);
            }
        }
    }

    private static String searchContext(Connection db) throws SQLException {
        int area = id(db, "SELECT id FROM areas WHERE name = ?", "Khu QA007");
        int wifi = id(db, "SELECT id FROM amenities WHERE name = ?", "Wi-Fi");
        int parking = id(db, "SELECT id FROM amenities WHERE name = ?", "Chỗ để xe");
        return "keyword=QA007&areaId=" + area + "&minPrice=1600000&maxPrice=1900000&minArea=10&maxArea=40"
                + "&amenityId=" + wifi + "&amenityId=" + parking + "&sort=price_desc&page=2&includeRented=true";
    }

    private static HttpResponse<String> attributes(String route, Session session, Set<Integer> expectedIds,
                                                   boolean expectedToken) throws Exception {
        var response = get(route, session);
        status(response, 200);
        String rawIds = header(response, "X-QA-Favorite-Ids");
        Set<Integer> ids = rawIds.equals("none") ? Set.of() : Arrays.stream(rawIds.split(","))
                .map(Integer::valueOf).collect(Collectors.toSet());
        require(ids.equals(expectedIds), "Wrong Favorite set for " + route);
        require(header(response, "X-QA-Favorite-Csrf").equals(expectedToken ? "valid" : "absent"),
                "Wrong Favorite CSRF state for " + route);
        if (expectedToken) {
            require(response.body().contains(TOGGLE) && session != null && response.body().contains(session.token()),
                    "Missing public Favorite form or CSRF token on " + route);
        } else {
            require(!response.body().contains(TOGGLE) && (session == null || !response.body().contains(session.token())),
                    "Premature public form render or token exposed in markup");
        }
        if (session != null) {
            require(header(response, "Cache-Control").contains("no-store"), "Signed-in page lost no-store");
        }
        return response;
    }

    private static Session login(String email, String landing) throws Exception {
        var form = get("/login", null);
        status(form, 200);
        var login = post("/login", new Session(cookie(form), ""), "email=" + enc(email) + "&password=" + enc(DEMO)
                + "&csrfToken=" + token(form.body()));
        status(login, 303);
        require(header(login, "Location").equals("/trofinder" + landing), "Unexpected login landing");
        String cookie = cookie(login);
        return new Session(cookie, token(get(landing, new Session(cookie, "")).body()));
    }

    private static String token(String body) {
        var matcher = TOKEN.matcher(body);
        require(matcher.find(), "Login or workspace CSRF field missing");
        return matcher.group(1);
    }

    private static HttpResponse<String> get(String path, Session session) throws Exception {
        return send(request(path, session).GET().build());
    }

    private static HttpResponse<String> post(String path, Session session, String body) throws Exception {
        return send(request(path, session).header("Content-Type", "application/x-www-form-urlencoded")
                .POST(HttpRequest.BodyPublishers.ofString(body)).build());
    }

    private static HttpRequest.Builder request(String path, Session session) {
        var request = HttpRequest.newBuilder(URI.create(BASE + path)).timeout(Duration.ofSeconds(15));
        return session == null ? request : request.header("Cookie", session.cookie());
    }

    private static HttpResponse<String> send(HttpRequest request) throws Exception {
        return HTTP.send(request, HttpResponse.BodyHandlers.ofString(StandardCharsets.UTF_8));
    }

    private static String cookie(HttpResponse<?> response) {
        return header(response, "Set-Cookie").split(";", 2)[0];
    }

    private static String header(HttpResponse<?> response, String name) {
        return response.headers().firstValue(name).orElseThrow(() -> new AssertionError("Missing " + name));
    }

    private static String enc(String value) {
        return URLEncoder.encode(value, StandardCharsets.UTF_8);
    }

    private static int id(Connection db, String sql, String value) throws SQLException {
        try (var query = db.prepareStatement(sql)) {
            query.setString(1, value);
            try (var rows = query.executeQuery()) {
                require(rows.next(), "Missing fixture row");
                return rows.getInt(1);
            }
        }
    }

    private static void execute(Connection db, String sql, int... parameters) throws SQLException {
        try (var query = db.prepareStatement(sql)) {
            for (int i = 0; i < parameters.length; i++) {
                query.setInt(i + 1, parameters[i]);
            }
            query.executeUpdate();
        }
    }

    private static void status(HttpResponse<?> response, int expected) {
        require(response.statusCode() == expected, response.uri().getPath() + " expected " + expected
                + ", got " + response.statusCode());
    }

    private static void require(boolean accepted, String message) {
        if (!accepted) {
            throw new AssertionError(message);
        }
    }

    private static void pass(String message) {
        System.out.println("PASS " + message);
    }
}
