import vn.trofinder.model.bean.RoomBean;
import vn.trofinder.model.bean.RoomCardBean;
import vn.trofinder.model.bo.publicroom.PublicRoomBO;
import vn.trofinder.model.dao.publicroom.PublicRoomDAO;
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
import java.util.ArrayList;
import java.util.HashSet;
import java.util.List;
import java.util.Map;
import java.util.TreeMap;
import java.util.regex.Pattern;

class PublicRoomCheck {
    private static final String BASE = "http://127.0.0.1:18081/trofinder";
    private static final String PUBLIC_DEMO_PASSWORD = "TroFinder-Demo-001!";
    private static final Pattern ROOM_ID = Pattern.compile("data-tf-room-id=\"([0-9]+)\"");
    private static final Pattern RESULT_TOTAL = Pattern.compile("data-tf-result-total=\"([0-9]+)\"");
    private static final Pattern TOKEN = Pattern.compile("name=\"csrfToken\"\\s+value=\"([A-Za-z0-9_-]{43})\"");
    private static final Pattern NEXT_PAGE = Pattern.compile("href=\"(/trofinder/rooms\\?page=2[^\"]*)\"");
    private static final HttpClient HTTP = HttpClient.newBuilder().connectTimeout(Duration.ofSeconds(4)).build();

    public static void main(String[] args) throws Exception {
        if (args.length != 1 || !BASE.equals(args[0])) {
            throw new IllegalArgumentException("Use the disposable loopback Tomcat.");
        }
        try (Connection db = DBUtil.getConnection()) {
            check(db.getMetaData().getURL().startsWith("jdbc:mariadb://127.0.0.1:13306/trofinder")
                            && db.getMetaData().getDatabaseProductVersion().contains("MariaDB"),
                    "A07-01 MariaDB loopback guard");
            int first = id(db, "rooms", "title", "QA007-01 Phòng dấu %_! và 'cửa sổ' (+84) 900 000 041");
            int second = id(db, "rooms", "title", "QA007-02 Phòng dấu XY! 12x");
            int noImage = id(db, "rooms", "title", "QA007-03 Phòng kiểm thử");
            int newest = id(db, "rooms", "title", "QA007-12 Phòng kiểm thử");
            int rented = id(db, "rooms", "title", "Phòng đã cho thuê");
            int pending = id(db, "rooms", "title", "Phòng chờ duyệt");
            int rejected = id(db, "rooms", "title", "Phòng chờ bổ sung");
            int locked = id(db, "rooms", "title", "Phòng của tài khoản khóa");
            int area = id(db, "areas", "name", "Khu QA007");
            int wifi = id(db, "amenities", "name", "Wi-Fi");
            int parking = id(db, "amenities", "name", "Chỗ để xe");
            int fallback = id(db, "room_images", "file_name", "qa007-fallback-tie1.jpg");
            int cover = id(db, "room_images", "file_name", "qa007-cover.jpg");
            checkShared(db, first, second, noImage, rented, pending, rejected, locked, fallback, cover);
            checkHome(newest, area, rented, pending, rejected, locked);
            checkSearch(first, second, newest, rented, area, wifi, parking);
            checkDetail(first, second, noImage, rented, pending, rejected, locked);
            checkSearchPrivacy(first, noImage);
            checkSearchInputs(db);
            auditSeed(db);
        }
    }

    private static void checkShared(Connection db, int first, int second, int noImage, int rented,
                                    int pending, int rejected, int locked, int fallback, int cover) throws Exception {
        var bo = new PublicRoomBO();
        check(bo.findPublicCardsByIds(List.of()).isEmpty(), "A07-02 Empty card API");
        var cards = bo.findPublicCardsByIds(List.of(second, pending, locked, first, rejected, rented, noImage,
                Integer.MAX_VALUE, first));
        check(cards.stream().map(RoomCardBean::getId).toList().equals(List.of(second, first, rented, noImage)),
                "A07-03 Card API order, distinct input, public visibility and RENTED");
        check(cards.get(0).getCoverImageId() == cover && cards.get(0).getImageCount() == 2
                        && cards.get(1).getCoverImageId() == fallback && cards.get(1).getImageCount() == 3
                        && cards.get(3).getCoverImageId() == null && cards.get(3).getImageCount() == 0
                        && cards.get(1).getAmenities().size() == 2,
                "A07-04 Cover wins, fallback breaks ties by ID, no-image metadata and amenities");
        check(readCardsQueries(db, List.of(first)) == 3
                        && readCardsQueries(db, List.of(first, second, rented, noImage)) == 3,
                "A07-05 MariaDB Com_select: one room = 3, four rooms = 3 on the shared DAO path");
        var detail = bo.findPublicDetail(first, null).orElseThrow();
        check(detail.room().getContactPhone() == null && detail.room().getOwnerId() == 0
                        && detail.images().size() == 3 && detail.images().get(0).getId() == fallback
                        && detail.images().stream().allMatch(image -> image.getFileName() == null)
                        && detail.amenities().size() == 2 && detail.areaName().equals("Khu QA007")
                        && detail.ownerName().equals("Nguyễn An")
                        && bo.findPublicById(first).orElseThrow().getContactPhone() == null
                        && bo.findPublicById(pending).isEmpty(),
                "A07-06 Safe Bean projection, album order, public area, owner, amenities");
    }

    private static void checkHome(int newest, int area, int... hidden) throws Exception {
        var index = get("/", null);
        var home = get("/home", null);
        var ids = roomIds(home.body());
        check(index.statusCode() == 200 && home.statusCode() == 200
                        && index.headers().firstValue("Set-Cookie").isEmpty()
                        && home.headers().firstValue("Set-Cookie").isEmpty()
                        && home.body().contains("data-tf-page=\"home\"")
                        && ids.equals(roomIds(index.body())),
                "A07-07 Both Home routes serve Guest without a session");
        check(ids.size() == 6 && ids.get(0) == newest && new HashSet<>(ids).size() == 6
                        && home.body().contains("/rooms?areaId=" + area) && home.body().contains("Khu QA007")
                        && java.util.Arrays.stream(hidden).noneMatch(ids::contains),
                "A07-08 Latest six available rooms, deterministic order and real area chips");
    }

    private static void checkSearch(int first, int second, int newest, int rented, int area, int wifi, int parking)
            throws Exception {
        var defaults = get("/rooms", null);
        check(defaults.statusCode() == 200 && defaults.headers().firstValue("Set-Cookie").isEmpty()
                        && roomIds(defaults.body()).size() == 9 && total(defaults.body()) == 14
                        && roomIds(defaults.body()).get(0) == newest && !roomIds(defaults.body()).contains(rented),
                "A07-09 Guest default search, nine per page and AVAILABLE count");
        check(ids("/rooms?keyword=" + enc("cửa sổ")).equals(List.of(first)),
                "A07-10 Vietnamese keyword");
        check(ids("/rooms?keyword=" + enc("Số 123/45 Đường QA007")).equals(List.of(first)),
                "A07-11 Search address with a house number");
        check(ids("/rooms?keyword=" + enc("%")).equals(List.of(first))
                        && ids("/rooms?keyword=" + enc("_")).equals(List.of(first))
                        && ids("/rooms?keyword=" + enc("%_!")).equals(List.of(first))
                        && ids("/rooms?keyword=" + enc("!")).equals(List.of(second, first)),
                "A07-12 Literal %, _ and escape character");
        check(ids("/rooms?keyword=" + enc("'cửa sổ'")).equals(List.of(first))
                        && ids("/rooms?keyword=" + enc("'không có fixture'")).isEmpty(),
                "A07-13 Bound apostrophe remains search data");
        check(total(get("/rooms?areaId=" + area, null).body()) == 11
                        && total(get("/rooms?amenityId=" + wifi, null).body()) == 12
                        && total(get("/rooms?keyword=QA007&minPrice=1705000", null).body()) == 10
                        && total(get("/rooms?keyword=QA007&maxArea=20", null).body()) == 3,
                "A07-14 Separate area, amenity, price and area-size filters");
        String combined = "/rooms?keyword=QA007&areaId=" + area + "&amenityId=" + wifi
                + "&amenityId=" + parking + "&amenityId=" + wifi + "&sort=price_asc";
        var page1 = get(combined, null);
        var nextLink = NEXT_PAGE.matcher(page1.body());
        check(page1.statusCode() == 200 && nextLink.find(), "A07-15 Search emits next page link");
        String next = nextLink.group(1).substring("/trofinder".length()).replace("&amp;", "&");
        var page2 = get(next, null);
        var ids1 = roomIds(page1.body());
        var ids2 = roomIds(page2.body());
        check(page2.statusCode() == 200 && total(page1.body()) == 10 && total(page2.body()) == 10
                        && ids1.size() == 9 && ids2.size() == 1
                        && ids1.stream().noneMatch(ids2::contains)
                        && next.contains("amenityId=" + wifi) && next.contains("amenityId=" + parking),
                "A07-16 All amenities, dedup, filter links, stable count/list and last page");
        check(ids1.subList(0, 2).equals(List.of(second, first))
                        && ids("/rooms?keyword=QA007&minArea=28.5&maxArea=28.5&sort=price_desc").equals(List.of(second, first))
                        && ids("/rooms?keyword=QA007&minPrice=1700000&maxPrice=1700000&sort=area_desc")
                        .equals(List.of(second, first))
                        && ids("/rooms?keyword=QA007&sort=price_desc").get(0) == newest,
                "A07-17 Whitelist sorts and ID DESC tie-break");
        var empty = get("/rooms?keyword=" + enc("không tồn tại QA007"), null);
        var outside = get(combined + "&page=2147483647", null);
        check(empty.statusCode() == 200 && total(empty.body()) == 0 && roomIds(empty.body()).isEmpty()
                        && outside.statusCode() == 200 && total(outside.body()) == 10 && roomIds(outside.body()).isEmpty(),
                "A07-18 Empty and out-of-range pages without offset overflow");
        check(ids("/rooms?keyword=" + enc("đã cho thuê")).isEmpty()
                        && ids("/rooms?keyword=" + enc("đã cho thuê") + "&includeRented=true").equals(List.of(rented)),
                "A07-19 RENTED opt-in");
        for (String query : List.of("areaId=0", "amenityId=0", "minPrice=-1", "minPrice=2&maxPrice=1",
                "maxPrice=2147483648", "maxArea=1e2", "minArea=20&maxArea=10", "maxArea=99999",
                "page=0", "page=2147483648", "page=1&page=2", "sort=other", "includeRented=yes",
                "keyword=" + "x".repeat(256))) {
            checkStatus(get("/rooms?" + query, null), 400);
        }
        check(true, "A07-20 Fourteen invalid search inputs return 400");
    }

    private static void checkDetail(int first, int invalidPhone, int noImage, int rented, int pending, int rejected,
                                    int locked) throws Exception {
        for (String query : List.of("", "?id=0", "?id=xyz", "?id=2147483648", "?id=1&id=2")) {
            checkStatus(get("/room" + query, null), 400);
        }
        var publicIds = new HashSet<>(ids("/rooms?includeRented=true"));
        publicIds.addAll(ids("/rooms?includeRented=true&page=2"));
        var hiddenIds = List.of(Integer.MAX_VALUE, pending, rejected, locked);
        for (int id : hiddenIds) {
            checkStatus(get("/room?id=" + id, null), 404);
        }
        check(publicIds.size() == 15 && publicIds.contains(rented)
                        && hiddenIds.stream().noneMatch(publicIds::contains),
                "A07-21 Across both pages, RENTED is visible and hidden IDs are absent");
        check(get("/room?id=" + rented, null).body().contains("Đã cho thuê")
                        && get("/room?id=" + noImage, null).body().contains("Chưa có ảnh."),
                "A07-22 Detail 400/404, RENTED and no-image state");
        String route = "/room?id=" + first;
        var guest = get(route, null);
        var admin = get(route, login("admin@example.test", "/admin/dashboard"));
        var user = get(route, login("an@example.test", "/user/account"));
        check(guest.statusCode() == 200 && admin.statusCode() == 200 && user.statusCode() == 200
                        && guest.headers().firstValue("Set-Cookie").isEmpty()
                        && List.of(guest, admin, user).stream().allMatch(reply ->
                        reply.headers().firstValue("Cache-Control").orElse("").contains("no-store")),
                "A07-23 Guest/User/Admin detail and no shared cache");
        check(List.of(guest, admin).stream().map(HttpResponse::body).allMatch(body ->
                        body.contains("data-tf-contact-phone=\"masked\"") && body.contains("090****")
                                && noContactOrStorageLeak(body) && noFavoriteFormLeak(body)
                                && body.contains("/media?id=")),
                "A07-24 Masked Guest/Admin responses, real media src, and stored phone variants absent");
        check(user.body().contains("data-tf-contact-phone=\"full\"") && user.body().contains("href=\"tel:0900000041\"")
                        && user.body().contains("/user/favorites/toggle") && user.body().contains("/media?id="),
                "A07-25 Active User gets full valid phone, media, and favorite toggle");
        var invalid = get("/room?id=" + invalidPhone, null);
        var cards = get("/rooms?keyword=QA007-01", null);
        check(invalid.statusCode() == 200 && cards.statusCode() == 200
                        && noContactOrStorageLeak(cards.body()) && noFavoriteFormLeak(cards.body())
                        && cards.body().contains("/media?id=")
                        && noContactOrStorageLeak(invalid.body()) && noFavoriteFormLeak(invalid.body())
                        && invalid.body().contains("/media?id=")
                        && !invalid.body().contains("data-tf-contact-phone")
                        && !invalid.body().contains("12x"),
                "A07-26 Contact and storage data protected; Media rendered and Favorite forms restricted to Active User");
    }

    private static boolean noContactOrStorageLeak(String xml) {
        return List.of("0900000041", "0900.000-041", "0900 000 041", "900 000 041", "0084-900-000-041",
                        "qa007-fallback", "href=\"tel:").stream()
                .noneMatch(xml::contains);
    }

    private static boolean noFavoriteFormLeak(String body) {
        return !body.contains("/user/favorites/toggle");
    }

    private static void checkSearchPrivacy(int legacyRoom, int longHouseNumberRoom) throws Exception {
        for (String keyword : List.of("0900000041", "+84", "900 000 041", "000 041",
                "QA007-0900", "12x")) {
            var reply = get("/rooms?keyword=" + enc(keyword), null);
            checkStatus(reply, 200);
            if (total(reply.body()) != 0 || !roomIds(reply.body()).isEmpty()) {
                throw new AssertionError("Legacy contact matched the public count or list");
            }
        }
        check(ids("/rooms?keyword=" + enc("QA007-01")).equals(List.of(legacyRoom))
                        && ids("/rooms?keyword=" + enc("1234/5678")).equals(List.of(longHouseNumberRoom)),
                "A07-27 Legacy phone variants and fragments excluded before count/list; house numbers still match");
    }

    private static void checkSearchInputs(Connection db) throws Exception {
        var before = checksums(db);
        for (String keyword : List.of("QA007'/*", "QA007; )", "'cửa sổ' /* QA007 */")) {
            var result = get("/rooms?includeRented=true&keyword=" + enc(keyword), null);
            checkStatus(result, 200);
            if (total(result.body()) != 0 || !roomIds(result.body()).isEmpty()) {
                throw new AssertionError("Malformed keyword changed filter semantics");
            }
        }
        for (String parameter : List.of("sort", "areaId", "minPrice", "maxPrice", "minArea", "maxArea",
                "amenityId", "page")) {
            checkStatus(get("/rooms?" + parameter + "=" + enc("1'/*"), null), 400);
        }
        for (String keyword : List.of("Phòng chờ duyệt", "Phòng chờ bổ sung", "Phòng của tài khoản khóa")) {
            if (!ids("/rooms?includeRented=true&keyword=" + enc(keyword)).isEmpty()) {
                throw new AssertionError("Keyword query exposed a hidden room");
            }
        }
        check(before.equals(checksums(db)),
                "A07-28 SQL punctuation handled as data or rejected; visibility and seven table checksums unchanged");
    }

    private static Map<String, Long> checksums(Connection db) throws SQLException {
        var result = new TreeMap<String, Long>();
        try (var query = db.createStatement(); var rows = query.executeQuery("""
                CHECKSUM TABLE users, areas, amenities, rooms, room_images, room_amenities, favorites EXTENDED
                """)) {
            while (rows.next()) {
                String table = rows.getString(1);
                long checksum = rows.getLong(2);
                if (rows.wasNull()) {
                    throw new SQLException("Missing test table checksum");
                }
                result.put(table, checksum);
            }
        }
        if (result.size() != 7) {
            throw new SQLException("Expected checksums for the seven TroFinder tables");
        }
        return result;
    }

    private static void auditSeed(Connection db) throws SQLException {
        try (var statement = db.createStatement(); var rows = statement.executeQuery("""
                SELECT COUNT(*), SUM(title REGEXP '[0-9]' OR address REGEXP '[0-9]')
                FROM rooms WHERE title NOT LIKE 'QA007-%'
                """)) {
            check(rows.next() && rows.getInt(1) == 6 && rows.getInt(2) == 0,
                    "A07-29 All six seed room titles/addresses contain no digits");
        }
    }

    private static long readCardsQueries(Connection db, List<Integer> ids) throws SQLException {
        var dao = new PublicRoomDAO();
        long before = selectCount(db);
        var foundIds = dao.findByIds(db, ids).stream().map(row -> row.room().getId()).toList();
        dao.findImages(db, foundIds);
        dao.findAmenities(db, foundIds);
        return selectCount(db) - before;
    }

    private static long selectCount(Connection db) throws SQLException {
        try (var query = db.createStatement(); var row = query.executeQuery("SHOW SESSION STATUS LIKE 'Com_select'")) {
            if (!row.next()) {
                throw new SQLException("Missing Com_select");
            }
            return row.getLong(2);
        }
    }

    private static int id(Connection db, String table, String column, String value) throws SQLException {
        try (var query = db.prepareStatement("SELECT id FROM " + table + " WHERE " + column + " = ?")) {
            query.setString(1, value);
            try (var rows = query.executeQuery()) {
                if (!rows.next()) {
                    throw new SQLException("Missing fixture in " + table);
                }
                return rows.getInt(1);
            }
        }
    }

    private static List<Integer> ids(String path) throws Exception {
        var reply = get(path, null);
        checkStatus(reply, 200);
        return roomIds(reply.body());
    }

    private static List<Integer> roomIds(String body) {
        var match = ROOM_ID.matcher(body);
        var ids = new ArrayList<Integer>();
        while (match.find()) {
            ids.add(Integer.parseInt(match.group(1)));
        }
        return ids;
    }

    private static long total(String body) {
        var marker = RESULT_TOTAL.matcher(body);
        if (!marker.find()) {
            throw new AssertionError("Missing result total marker");
        }
        return Long.parseLong(marker.group(1));
    }

    private static HttpResponse<String> get(String route, String cookie) throws Exception {
        return send(request(route, cookie).GET().build());
    }

    private static String login(String email, String landing) throws Exception {
        var form = get("/login", null);
        var token = TOKEN.matcher(form.body());
        if (!token.find()) {
            throw new AssertionError("Missing login token");
        }
        var request = request("/login", cookie(form)).header("Content-Type", "application/x-www-form-urlencoded")
                .POST(HttpRequest.BodyPublishers.ofString("email=" + enc(email) + "&password=" + enc(PUBLIC_DEMO_PASSWORD)
                        + "&csrfToken=" + token.group(1)));
        var reply = send(request.build());
        checkStatus(reply, 303);
        if (!reply.headers().firstValue("Location").orElse("").endsWith(landing)) {
            throw new AssertionError("Wrong login landing");
        }
        return cookie(reply);
    }

    private static HttpResponse<String> send(HttpRequest request) throws Exception {
        return HTTP.send(request, HttpResponse.BodyHandlers.ofString(StandardCharsets.UTF_8));
    }

    private static HttpRequest.Builder request(String route, String cookie) {
        var builder = HttpRequest.newBuilder(URI.create(BASE + route)).timeout(Duration.ofSeconds(15));
        return cookie == null ? builder : builder.header("Cookie", cookie);
    }

    private static String cookie(HttpResponse<String> reply) {
        return reply.headers().firstValue("Set-Cookie").orElseThrow().split(";", 2)[0];
    }

    private static String enc(String text) {
        return URLEncoder.encode(text, StandardCharsets.UTF_8);
    }

    private static void checkStatus(HttpResponse<String> reply, int expected) {
        if (reply.statusCode() != expected) {
            throw new AssertionError("Expected HTTP " + expected + ", got " + reply.statusCode()
                    + " at " + reply.uri().getPath());
        }
    }

    private static void check(boolean condition, String message) {
        if (!condition) {
            throw new AssertionError(message);
        }
        System.out.println("PASS " + message);
    }
}
