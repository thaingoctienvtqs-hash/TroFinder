import vn.trofinder.model.bean.RoomBean;
import vn.trofinder.model.bo.auth.AuthBO;
import vn.trofinder.model.bo.user.MyRoomBO;
import vn.trofinder.model.bo.user.UserRoomException;
import vn.trofinder.util.DBUtil;

import javax.imageio.ImageIO;
import java.awt.image.BufferedImage;
import java.io.IOException;
import java.net.URI;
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
import java.util.ArrayList;
import java.util.HashSet;
import java.util.List;
import java.util.Set;
import java.util.UUID;
import java.util.concurrent.Callable;
import java.util.concurrent.CompletableFuture;
import java.util.regex.Pattern;

class AdminCheck {
    private static final String BASE = "http://127.0.0.1:18081/trofinder";
    private static final String DEMO = "TroFinder-Demo-001!";
    private static final String USERS = "/admin/users";
    private static final String ROOMS = "/admin/rooms";
    private static final String AREAS = "/admin/catalog/areas";
    private static final String AMENITIES = "/admin/catalog/amenities";
    private static final String OWNER = "an@example.test";
    private static final String ADMIN = "admin@example.test";
    private static final String SECOND = "qa012-admin@example.test";
    private static final String FAN = "qa012-member-2@example.test";
    private static final HttpClient HTTP = HttpClient.newBuilder().connectTimeout(Duration.ofSeconds(4)).build();
    private static final Pattern TOKEN = Pattern.compile("name=\"csrfToken\"\\s+value=\"([A-Za-z0-9_-]{43})\"");
    private record Session(String cookie, String csrf) { }
    private record Photo(int id, String filename, byte[] content) { }

    public static void main(String[] args) throws Exception {
        if (args.length != 2 || !BASE.equals(args[0])) {
            throw new AssertionError("Use the disposable Tomcat runner");
        }
        Path media = Path.of(args[1]).toRealPath();
        try (Connection db = DBUtil.getConnection()) {
            require(db.getMetaData().getURL().startsWith("jdbc:mariadb://127.0.0.1:13306/trofinder")
                    && media.getFileName().toString().equals("media")
                    && Files.isDirectory(media.getParent().resolve("tomcat")), "Disposable environment guard");

            var admin = login(ADMIN, "/admin/dashboard");
            var second = login(SECOND, "/admin/dashboard");
            var owner = login(OWNER, "/user/account");
            var fan = login(FAN, "/user/account");
            int area = id(db, "SELECT id FROM areas WHERE name = ?", "QA012 Area in use");
            int amenity = id(db, "SELECT id FROM amenities WHERE name = ?", "QA012 Amenity in use");
            var pending = photo(db, media, roomId(db, 1), UUID.randomUUID() + ".png");
            var visible = photo(db, media, roomId(db, 8), UUID.randomUUID() + ".png");
            authorization(db, admin, owner);
            dashboard(db, admin);
            users(db, admin, owner, fan, visible);
            moderation(db, admin, second, pending, area, amenity);
            deletion(db, admin, media, visible);
            catalog(db, admin, second, area, amenity);
        }
    }

    private static void authorization(Connection db, Session admin, Session user) throws Exception {
        for (String route : List.of("/admin/dashboard", USERS, ROOMS, AREAS, AMENITIES)) {
            redirect(get(route, null), 302, "/login");
            status(get(route, user), 403);
            var reply = get(route, admin);
            status(reply, 200);
            require(reply.body().contains("data-tf-role=\"ADMIN\"")
                    && reply.body().contains("aria-current=\"page\""), "Admin layout markers");
        }
        int target = id(db, "SELECT id FROM users WHERE email=?", OWNER);
        status(post(USERS + "/lock", user, "id=" + target + "&csrfToken=" + user.csrf()), 403);
        status(post(USERS + "/lock", admin, "id=" + target), 403);
        status(post(USERS + "/lock", admin, "id=" + target + "&csrfToken=" + "a".repeat(43)), 403);
        status(post(USERS + "/lock", admin, "id=" + target + "&csrfToken=" + admin.csrf()
                + "&csrfToken=" + admin.csrf()), 403);
        status(post(USERS + "/lock?csrfToken=" + admin.csrf(), admin, "id=" + target), 403);
        status(get(USERS + "/lock?id=" + target, admin), 405);
        require(number(db, "SELECT COUNT(*) FROM users WHERE id=? AND status='ACTIVE'", target) == 1, "Denied POST did not write");
        pass("C01-01 Guest redirect, USER denied, Admin allowed; missing/wrong/duplicate/query CSRF and GET rejected");
    }

    private static void dashboard(Connection db, Session admin) throws Exception {
        String body = get("/admin/dashboard", admin).body();
        String[][] kpis = {
                {"userCount", "SELECT COUNT(*) FROM users WHERE role='USER'"},
                {"activeUserCount", "SELECT COUNT(*) FROM users WHERE role='USER' AND status='ACTIVE'"},
                {"lockedUserCount", "SELECT COUNT(*) FROM users WHERE role='USER' AND status='LOCKED'"},
                {"pendingRoomCount", "SELECT COUNT(*) FROM rooms WHERE approval_status='PENDING'"},
                {"approvedRoomCount", "SELECT COUNT(*) FROM rooms WHERE approval_status='APPROVED'"},
                {"areaCount", "SELECT COUNT(*) FROM areas"}, {"amenityCount", "SELECT COUNT(*) FROM amenities"}
        };
        for (String[] kpi : kpis) {
            require(body.contains("data-tf-stat=\"" + kpi[0] + "\">" + number(db, kpi[1]) + "</dd>"), "KPI " + kpi[0]);
        }
        var areas = values(db, """
                SELECT CONCAT(a.name, ':', (SELECT COUNT(*) FROM rooms WHERE area_id=a.id))
                FROM areas a ORDER BY a.name, a.id
                """);
        require(series(body, "area").equals(areas) && areas.stream().anyMatch(x -> x.endsWith(":0")), "Area counts/order");
        var months = values(db, """
                SELECT CONCAT(DATE_FORMAT(DATE_SUB(CURRENT_DATE, INTERVAL n MONTH),'%Y-%m'), ':',
                              (SELECT COUNT(*) FROM rooms WHERE DATE_FORMAT(created_at,'%Y-%m') =
                               DATE_FORMAT(DATE_SUB(CURRENT_DATE, INTERVAL n MONTH),'%Y-%m')))
                FROM (SELECT 5 AS n UNION ALL SELECT 4 UNION ALL SELECT 3 UNION ALL SELECT 2
                       UNION ALL SELECT 1 UNION ALL SELECT 0) offsets ORDER BY n DESC
                """);
        require(series(body, "month").equals(months) && months.size() == 6
                && months.stream().anyMatch(x -> x.endsWith(":0")), "Month counts/order/zero-fill");
        var pending = values(db, "SELECT id FROM rooms WHERE approval_status='PENDING' ORDER BY created_at DESC,id DESC LIMIT 5");
        require(pending.size() == 5 && markers(body, "data-tf-pending-room").equals(pending), "Latest pending list");
        pass("C06-01 Seven KPIs, ordered areas, six months with zero-fill and five pending IDs match independent SQL");
    }

    private static void users(Connection db, Session admin, Session owner, Session fan, Photo visible) throws Exception {
        String search = USERS + "?keyword=QA012+Member&status=ACTIVE";
        var first = markers(get(search, admin).body(), "data-tf-admin-user");
        var next = markers(get(search + "&page=2", admin).body(), "data-tf-admin-user");
        require(first.size() == 10 && next.size() == 1 && !first.contains(next.get(0)), "User pagination");
        String literal = get(USERS + "?status=LOCKED&keyword=" + enc("%_!"), admin).body();
        require(markers(literal, "data-tf-admin-user").size() == 1 && literal.contains("&lt;QA&gt;")
                && !literal.contains("password_hash") && !literal.contains("pbkdf2"), "Literal lookup and safe row projection");
        status(get(USERS + "?status=ACTIVE&status=LOCKED", admin), 400);
        status(get(USERS + "?page=0", admin), 400);
        status(get(USERS + "?keyword=a&keyword=b", admin), 400);
        status(get(USERS + "?status=BAD", admin), 400);
        for (String protectedAdmin : List.of(ADMIN, SECOND)) {
            status(action(USERS + "/lock", admin, "id", id(db, "SELECT id FROM users WHERE email=?", protectedAdmin)), 403);
        }
        status(action(USERS + "/lock", admin, "id", Integer.MAX_VALUE), 404);
        pass("C02-01 User search, literal wildcard escape, filter, pagination, validation and ADMIN lock protection");
        int ownerId = id(db, "SELECT id FROM users WHERE email=?", OWNER);
        int room = roomId(db, 8);
        String detail = "/room?id=" + room;
        String image = "/media?id=" + visible.id();
        status(get(detail, null), 200);
        media(image, null, visible);
        require(get("/user/favorites", fan).body().contains("QA012 Room 8"), "Visible favorite before lock");
        redirect(action(USERS + "/lock", admin, "id", ownerId), 303, USERS);
        var flash = get(USERS, admin);
        require(flash.body().contains("Đã khóa tài khoản.") && !get(USERS, admin).body().contains("Đã khóa tài khoản."),
                "Admin flash shown once");
        redirect(get("/user/account", owner), 302, "/login");
        require(!markers(get("/rooms?keyword=QA012+Room+8", null).body(), "data-tf-room-id").contains("" + room), "Search lock visibility");
        status(get(detail, null), 404);
        status(get(image, null), 404);
        media(image, admin, visible);
        String hidden = get("/user/favorites", fan).body();
        require(!hidden.contains("QA012 Room 8") && hidden.contains("data-tf-hidden-favorite=\"" + room + "\""), "Favorite lock visibility");
        redirect(action(USERS + "/unlock", admin, "id", ownerId), 303, USERS);
        redirect(get("/user/account", owner), 302, "/login");
        login(OWNER, "/user/account");
        status(get(detail, null), 200);
        media(image, null, visible);
        pass("C02-02 Lock hides Search/Detail/Media/Favorite, revokes session; unlock permits new login only");
    }

    private static void moderation(Connection db, Session admin, Session second, Photo pending, int area, int amenity)
            throws Exception {
        int approved = roomId(db, 1);
        int rejected = roomId(db, 2);
        String preview = get(ROOMS, admin).body();
        require(preview.contains("QA012 Amenity in use") && preview.contains("&lt;QA&gt;")
                && preview.contains("data-tf-admin-image=\"" + pending.id() + "\"") && !preview.contains(pending.filename()),
                "Pending preview, amenities, escape, public image ID only");
        status(get("/room?id=" + approved, null), 404);
        status(get("/media?id=" + pending.id(), null), 404);
        media("/media?id=" + pending.id(), admin, pending);
        status(action(ROOMS + "/reject", admin, "id", rejected, "contentRevision", 1, "reason", "  "), 400);
        status(action(ROOMS + "/reject", admin, "id", rejected, "contentRevision", 1, "reason", "x".repeat(501)), 400);
        status(action(ROOMS + "/approve", admin, "id", approved, "contentRevision", 2), 409);
        redirect(action(ROOMS + "/approve", admin, "id", approved, "contentRevision", 1), 303, ROOMS);
        redirect(action(ROOMS + "/reject", admin, "id", rejected, "contentRevision", 1, "reason", "  Bổ sung <QA>  "), 303, ROOMS);
        status(action(ROOMS + "/approve", admin, "id", rejected, "contentRevision", 1), 409);
        status(get("/room?id=" + rejected, null), 404);
        status(get("/room?id=" + approved, null), 200);
        require(markers(get("/rooms?keyword=QA012+Room+1", null).body(), "data-tf-room-id").isEmpty()
                && markers(get("/rooms?keyword=QA012+Room+1&includeRented=true", null).body(), "data-tf-room-id")
                .contains("" + approved), "Approved rented room preserves Search opt-in");
        require(number(db, "SELECT COUNT(*) FROM rooms WHERE id=? AND content_revision=1 AND availability='RENTED'"
                + " AND approval_status='APPROVED' AND reject_reason IS NULL", approved) == 1
                && values(db, "SELECT reject_reason FROM rooms WHERE id=?", rejected).equals(List.of("Bổ sung <QA>")),
                "Approval does not change revision/availability and rejection trims reason");
        String rejectView = get(ROOMS + "?status=REJECTED", admin).body();
        require(rejectView.contains("Bổ sung &lt;QA&gt;") && !rejectView.contains("Bổ sung <QA>"), "Escaped reason");
        status(get(ROOMS + "?status=PENDING&status=APPROVED", admin), 400);
        status(get(ROOMS + "?status=ALL&page=0", admin), 400);
        var roomPage1 = markers(get(ROOMS + "?status=ALL", admin).body(), "data-tf-admin-room");
        var roomPage2 = markers(get(ROOMS + "?status=ALL&page=2", admin).body(), "data-tf-admin-room");
        require(roomPage1.size() == 10 && !roomPage2.isEmpty()
                && roomPage1.stream().noneMatch(roomPage2::contains), "Room list pagination");
        pass("C03-01 Moderation validation, preview and visibility, stale/state conflicts, unchanged availability and revision");

        int contested = roomId(db, 3);
        var both = race(() -> action(ROOMS + "/approve", admin, "id", contested, "contentRevision", 1).statusCode(),
                () -> action(ROOMS + "/reject", second, "id", contested, "contentRevision", 1, "reason", "QA").statusCode());
        require(new HashSet<>(both).equals(Set.of(303, 409)), "Two admins can only moderate once");
        var actor = new AuthBO().login(OWNER, DEMO).orElseThrow();
        var userRooms = new MyRoomBO();
        int stale = roomId(db, 4);
        var content = update(stale, area, "QA012 edited after review");
        userRooms.edit(actor, stale, 1, content, new int[]{amenity}, List.of());
        status(action(ROOMS + "/approve", admin, "id", stale, "contentRevision", 1), 409);
        int racing = roomId(db, 5);
        var editRace = race(() -> {
            userRooms.edit(actor, racing, 1, update(racing, area, "QA012 racing edit"), new int[]{amenity}, List.of());
            return 303;
        }, () -> action(ROOMS + "/approve", second, "id", racing, "contentRevision", 1).statusCode());
        require(editRace.get(0) == 303 && Set.of(303, 409).contains(editRace.get(1))
                        && number(db, "SELECT COUNT(*) FROM rooms WHERE id=? AND approval_status='PENDING' AND content_revision=2", racing) == 1,
                "Edit/review ordering leaves new revision PENDING");
        pass("C03-02 Two-admin race, stale form after User edit and simultaneous edit/approve on MariaDB");
    }

    private static void deletion(Connection db, Session admin, Path media, Photo visible) throws Exception {
        int room = roomId(db, 8);
        String outsideName = UUID.randomUUID() + ".png";
        Path outside = media.getParent().resolve(outsideName);
        Files.write(outside, visible.content());
        execute(db, "INSERT INTO room_images (room_id,file_name) VALUES (?,?)", room, "../" + outsideName);
        require(number(db, "SELECT COUNT(*) FROM favorites WHERE room_id=?", room) == 1
                && number(db, "SELECT COUNT(*) FROM room_amenities WHERE room_id=?", room) == 1, "Cascade fixtures");
        redirect(action(ROOMS + "/delete", admin, "id", room), 303, ROOMS);
        require(number(db, "SELECT COUNT(*) FROM rooms WHERE id=?", room) == 0
                && number(db, "SELECT COUNT(*) FROM room_images WHERE room_id=?", room) == 0
                && number(db, "SELECT COUNT(*) FROM room_amenities WHERE room_id=?", room) == 0
                && number(db, "SELECT COUNT(*) FROM favorites WHERE room_id=?", room) == 0
                && Files.notExists(media.resolve(visible.filename()))
                && java.util.Arrays.equals(visible.content(), Files.readAllBytes(outside)), "Delete cascades and cleans only valid stored image");
        status(action(ROOMS + "/delete", admin, "id", room), 404);
        int target = roomId(db, 6);
        int area = id(db, "SELECT area_id FROM rooms WHERE id=?", target);
        var actor = new AuthBO().login(OWNER, DEMO).orElseThrow();
        var race = race(() -> {
            try {
                new MyRoomBO().edit(actor, target, 1, update(target, area, "QA012 edit while deleting"), new int[0], List.of());
                return 303;
            } catch (UserRoomException error) {
                return error.getStatus();
            }
        }, () -> action(ROOMS + "/delete", admin, "id", target).statusCode());
        require(Set.of(303, 404).contains(race.get(0)) && race.get(1) == 303
                && number(db, "SELECT COUNT(*) FROM rooms WHERE id=?", target) == 0, "Edit/delete race leaves room removed");
        pass("C04-01 Admin delete reuses B, cascades, removes stored photo and preserves out-of-store sentinel; edit/delete race");
    }

    private static void catalog(Connection db, Session admin, Session second, int area, int amenity) throws Exception {
        for (String route : List.of(AREAS, AMENITIES)) {
            String table = route.equals(AREAS) ? "areas" : "amenities";
            String original = "QA012 Created " + table;
            String edited = "QA012 Updated " + table;
            require(action(route + "/create", admin, "name", "  ").body().contains("data-tf-field-error=\"name\""), "Name error in view");
            status(action(route + "/create", admin, "name", "x".repeat(101)), 400);
            redirect(action(route + "/create", admin, "name", original), 303, route);
            int created = id(db, "SELECT id FROM " + table + " WHERE name=?", original);
            status(action(route + "/create", admin, "name", original.toLowerCase(java.util.Locale.ROOT)), 409);
            redirect(action(route + "/update", admin, "id", created, "name", edited), 303, route);
            redirect(action(route + "/update", admin, "id", created, "name", edited), 303, route);
            var owner = login(OWNER, "/user/account");
            require(get("/rooms", null).body().contains(edited) && get("/user/rooms/create", owner).body().contains(edited),
                    "Shared catalog changed Search and B form");
            if (route.equals(AREAS)) {
                require(get("/home", null).body().contains(edited), "Home area chips refreshed");
            }
            redirect(action(route + "/delete", admin, "id", created), 303, route);
            status(action(route + "/delete", admin, "id", created), 404);
            var inUse = action(route + "/delete", admin, "id", route.equals(AREAS) ? area : amenity);
            status(inUse, 409);
            require(inUse.body().contains("data-tf-field-error=\"id\""), "RESTRICT error in view");
        }
        pass("C05-01 Catalog CRUD for both types, literal name validation, actual UNIQUE/RESTRICT and A/B catalog propagation");

        var duplicate = race(() -> action(AMENITIES + "/create", admin, "name", "QA012 Race duplicate").statusCode(),
                () -> action(AMENITIES + "/create", second, "name", "qa012 race duplicate").statusCode());
        require(new HashSet<>(duplicate).equals(Set.of(303, 409))
                && number(db, "SELECT COUNT(*) FROM amenities WHERE name=?", "QA012 Race duplicate") == 1, "Concurrent UNIQUE");
        int candidate = id(db, "SELECT id FROM amenities WHERE name=?", "QA012 Race duplicate");
        var actor = new AuthBO().login(OWNER, DEMO).orElseThrow();
        var assigned = race(() -> {
            try {
                new MyRoomBO().create(actor, update(0, area, "QA012 catalog assignment"), new int[]{candidate}, List.of());
                return 303;
            } catch (UserRoomException error) {
                return error.getStatus();
            }
        }, () -> action(AMENITIES + "/delete", admin, "id", candidate).statusCode());
        require(assigned.equals(List.of(303, 409)) || assigned.equals(List.of(400, 303)), "Catalog assignment/delete serializes");
        require(number(db, "SELECT COUNT(*) FROM room_amenities ra LEFT JOIN amenities a ON a.id=ra.amenity_id WHERE a.id IS NULL") == 0,
                "No orphan links");
        pass("C05-02 Parallel case-insensitive duplicate create and assignment/delete race preserve FK integrity");
    }

    private static RoomBean update(int id, int area, String title) {
        var room = new RoomBean();
        room.setId(id);
        room.setAreaId(area);
        room.setTitle(title);
        room.setAddress("Số 31/5 Đường QA");
        room.setDescription("Fixture tổng hợp");
        room.setAreaM2(new java.math.BigDecimal("24.5"));
        room.setPrice(1750000);
        room.setContactPhone("0900000112");
        return room;
    }

    private static Photo photo(Connection db, Path media, int room, String name) throws Exception {
        Path path = media.resolve(name);
        require(ImageIO.write(new BufferedImage(4, 3, BufferedImage.TYPE_INT_RGB), "png", path.toFile()), "PNG writer");
        execute(db, "INSERT INTO room_images (room_id,file_name) VALUES (?,?)", room, name);
        return new Photo(id(db, "SELECT id FROM room_images WHERE file_name=?", name), name, Files.readAllBytes(path));
    }

    private static void media(String route, Session user, Photo expected) throws Exception {
        var reply = HTTP.send(request(route, user).GET().build(), HttpResponse.BodyHandlers.ofByteArray());
        status(reply, 200);
        require(reply.headers().firstValue("Content-Type").orElse("").equals("image/png")
                && java.util.Arrays.equals(reply.body(), expected.content()), "Actual MediaServlet bytes");
    }

    private static List<Integer> race(Callable<Integer> first, Callable<Integer> second) throws Exception {
        var ready = new java.util.concurrent.CountDownLatch(2);
        var a = concurrent(ready, first);
        var b = concurrent(ready, second);
        return List.of(a.get(30, java.util.concurrent.TimeUnit.SECONDS), b.get(30, java.util.concurrent.TimeUnit.SECONDS));
    }

    private static CompletableFuture<Integer> concurrent(java.util.concurrent.CountDownLatch ready, Callable<Integer> task) {
        return CompletableFuture.supplyAsync(() -> {
            try {
                ready.countDown();
                if (!ready.await(5, java.util.concurrent.TimeUnit.SECONDS)) {
                    throw new AssertionError("Both competitors must be scheduled");
                }
                return task.call();
            } catch (Exception error) {
                throw new java.util.concurrent.CompletionException(error);
            }
        });
    }

    private static List<String> markers(String html, String attribute) {
        var matcher = Pattern.compile(attribute + "=\"([0-9]+)\"").matcher(html);
        var result = new ArrayList<String>();
        while (matcher.find()) {
            result.add(matcher.group(1));
        }
        return result;
    }

    private static List<String> series(String html, String key) {
        var matcher = Pattern.compile("data-tf-stat-" + key + "=\"([^\"]+)\" data-tf-stat-count=\"([0-9]+)\"").matcher(html);
        var result = new ArrayList<String>();
        while (matcher.find()) {
            result.add(matcher.group(1) + ":" + matcher.group(2));
        }
        return result;
    }

    private static int roomId(Connection db, int suffix) throws SQLException {
        return id(db, "SELECT id FROM rooms WHERE title=?", "QA012 Room " + suffix);
    }

    private static int id(Connection db, String sql, Object arg) throws SQLException {
        return Math.toIntExact(number(db, sql, arg));
    }

    private static long number(Connection db, String sql, Object... args) throws SQLException {
        return Long.parseLong(values(db, sql, args).get(0));
    }

    private static List<String> values(Connection db, String sql, Object... args) throws SQLException {
        try (var query = db.prepareStatement(sql)) {
            for (int i = 0; i < args.length; i++) {
                query.setObject(i + 1, args[i]);
            }
            try (var rows = query.executeQuery()) {
                var result = new ArrayList<String>();
                while (rows.next()) {
                    result.add(rows.getString(1));
                }
                return result;
            }
        }
    }

    private static void execute(Connection db, String sql, Object... args) throws SQLException {
        try (var query = db.prepareStatement(sql)) {
            for (int i = 0; i < args.length; i++) {
                query.setObject(i + 1, args[i]);
            }
            query.executeUpdate();
        }
    }

    private static Session login(String email, String landing) throws Exception {
        var form = get("/login", null);
        status(form, 200);
        var logged = post("/login", new Session(cookie(form), token(form.body())),
                "email=" + enc(email) + "&password=" + enc(DEMO) + "&csrfToken=" + token(form.body()));
        redirect(logged, 303, landing);
        var browser = new Session(cookie(logged), "");
        return new Session(browser.cookie(), token(get(landing, browser).body()));
    }

    private static String cookie(HttpResponse<?> reply) {
        return reply.headers().firstValue("Set-Cookie").orElseThrow().split(";", 2)[0];
    }

    private static String token(String html) {
        var match = TOKEN.matcher(html);
        require(match.find(), "CSRF field missing");
        return match.group(1);
    }

    private static HttpResponse<String> action(String route, Session admin, Object... fields) throws Exception {
        var parts = new ArrayList<String>();
        parts.add("csrfToken=" + enc(admin.csrf()));
        for (int i = 0; i < fields.length; i += 2) {
            parts.add(enc(fields[i].toString()) + "=" + enc(fields[i + 1].toString()));
        }
        return post(route, admin, String.join("&", parts));
    }

    private static HttpResponse<String> get(String route, Session user) throws Exception {
        return send(request(route, user).GET().build());
    }

    private static HttpResponse<String> post(String route, Session user, String body) throws Exception {
        return send(request(route, user).header("Content-Type", "application/x-www-form-urlencoded")
                .POST(HttpRequest.BodyPublishers.ofString(body)).build());
    }

    private static HttpRequest.Builder request(String route, Session session) {
        var request = HttpRequest.newBuilder(URI.create(BASE + route)).timeout(Duration.ofSeconds(18));
        return session == null ? request : request.header("Cookie", session.cookie());
    }

    private static HttpResponse<String> send(HttpRequest request) throws Exception {
        return HTTP.send(request, HttpResponse.BodyHandlers.ofString(StandardCharsets.UTF_8));
    }

    private static String enc(String data) {
        return URLEncoder.encode(data, StandardCharsets.UTF_8);
    }

    private static void status(HttpResponse<?> response, int expected) {
        require(response.statusCode() == expected, response.uri().getPath() + " expected "
                + expected + ", got " + response.statusCode());
    }

    private static void redirect(HttpResponse<?> response, int expected, String path) {
        status(response, expected);
        require(response.headers().firstValue("Location").orElse("").endsWith("/trofinder" + path), "Redirect location");
    }

    private static void require(boolean condition, String description) {
        if (!condition) {
            throw new AssertionError(description);
        }
    }

    private static void pass(String message) {
        System.out.println("PASS " + message);
    }
}
