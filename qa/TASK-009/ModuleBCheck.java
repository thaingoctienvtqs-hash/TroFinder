import vn.trofinder.model.bo.auth.AuthBO;
import vn.trofinder.model.bo.user.FavoriteBO;
import vn.trofinder.model.bo.user.MyRoomBO;
import vn.trofinder.model.bo.user.RoomImageStore;
import vn.trofinder.model.dao.user.FavoriteDAO;
import vn.trofinder.util.DBUtil;

import javax.imageio.ImageIO;
import java.awt.image.BufferedImage;
import java.io.ByteArrayOutputStream;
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
import java.time.Duration;
import java.util.ArrayList;
import java.util.Arrays;
import java.util.List;
import java.util.Set;
import java.util.concurrent.CompletableFuture;
import java.util.regex.Pattern;

class ModuleBCheck {
    private static final String BASE = "http://127.0.0.1:18081/trofinder";
    private static final String DEMO = "TroFinder-Demo-001!";
    private static final String FIXTURE_PASSWORD = "Task009 synthetic new pass";
    private static final String ROOMS = "/user/rooms";
    private static final String CREATE = ROOMS + "/create";
    private static final String EDIT = ROOMS + "/edit";
    private static final String TOGGLE = "/user/favorites/toggle";
    private static final HttpClient HTTP = HttpClient.newBuilder().connectTimeout(Duration.ofSeconds(5)).build();
    private static final Pattern TOKEN = Pattern.compile("name=\"csrfToken\"\\s+value=\"([A-Za-z0-9_-]{43})\"");
    private static final String BOUNDARY = "TroFinderTask009Fixture";

    record Session(String cookie, String token) { }
    record Field(String name, String text) { }
    record Upload(String field, String name, String type, byte[] content) { }
    record Image(int id, String file) { }

    public static void main(String[] args) throws Exception {
        if (args.length != 3 || !BASE.equals(args[0])) {
            throw new AssertionError("Expected disposable Tomcat and its media/work paths");
        }
        var media = Path.of(args[1]).toRealPath();
        var work = Path.of(args[2]).toRealPath();
        try (var db = DBUtil.getConnection()) {
            check(db.getMetaData().getURL().startsWith("jdbc:mariadb://127.0.0.1:13306/trofinder")
                    && media.getFileName().toString().equals("media") && media.getParent().equals(work.getParent().getParent()),
                    "B09-01 Disposable MariaDB and private media root");
            var owner = login("an@example.test", DEMO, 303);
            var other = login("binh@example.test", DEMO, 303);
            var admin = login("admin@example.test", DEMO, 303);
            login("chi@example.test", DEMO, 400);
            profile(other);
            status(get(ROOMS, null), 302);
            status(get(ROOMS, admin), 403);
            var form = get(CREATE, owner);
            status(form, 200);
            check(form.body().contains("multipart/form-data"), "B09-03 Roles and technical create form");
            int area = scalar(db, "SELECT MIN(id) FROM areas");
            var amenities = ids(db, "SELECT id FROM amenities ORDER BY id");
            var jpeg = new Upload("images", "fixture.jpg", "image/jpeg", image("jpeg", 4, 3));
            var png = new Upload("images", "fixture.png", "image/png", image("png", 4, 3));
            var five = List.of(jpeg, png, jpeg, png, jpeg);
            var fullCreate = fields(owner, "B09 full create", area, amenities);
            fullCreate.addAll(fields("ownerId", "2147483647", "approvalStatus", "APPROVED"));
            status(multipart(CREATE, owner, fullCreate, five), 303);
            int fullCreateId = scalar(db, "SELECT id FROM rooms WHERE title=?", "B09 full create");
            check(images(db, fullCreateId).size() == 5
                            && scalar(db, "SELECT COUNT(*) FROM rooms WHERE id=? AND approval_status='PENDING'"
                            + " AND owner_id=(SELECT id FROM users WHERE email=?)", fullCreateId, "an@example.test") == 1,
                    "B09-17 Full create with five images ignores client-supplied ownership and approval");
            status(post(ROOMS + "/delete", owner, fields("id", "" + fullCreateId)), 303);
            var boundaryRoom = fields(owner, "B09 full form", area, amenities);
            status(multipart(CREATE, owner, boundaryRoom, List.of()), 303);
            int id = scalar(db, "SELECT id FROM rooms WHERE title = ?", "B09 full form");
            check(scalar(db, "SELECT COUNT(*) FROM rooms WHERE id=? AND approval_status='PENDING'"
                    + " AND availability='AVAILABLE' AND content_revision=1 AND owner_id=(SELECT id FROM users WHERE email=?)",
                    id, "an@example.test") == 1, "B09-04 Create ensures owner, PENDING, AVAILABLE, revision 1");
            var full = edit(boundaryRoom, id, 1);
            int parts = full.size() + five.size();
            status(multipart(EDIT, owner, full, five), 303);
            var images = images(db, id);
            check(parts < 50 && images.size() == 5
                            && scalar(db, "SELECT COUNT(*) FROM room_amenities WHERE room_id=?", id) == amenities.size()
                            && scalar(db, "SELECT content_revision FROM rooms WHERE id=?", id) == 2,
                    "B09-05 Full edit form on default Connector: " + parts + " parts, five images and all amenities");
            status(get(EDIT + "?id=" + id, owner), 200);
            status(get(EDIT + "?id=" + id, other), 403);
            status(multipart(EDIT, other, edit(boundaryRoom, id, 2), List.of()), 403);
            status(multipart(EDIT, owner, full, List.of()), 409);
            var userList = get(ROOMS, owner);
            check(userList.statusCode() == 200 && userList.body().contains("data-tf-managed-room=\"" + id + "\"")
                            && !get(ROOMS, other).body().contains("data-tf-managed-room=\"" + id + "\""),
                    "B09-06 Ownership, per-user listing and stale edit");

            mediaAndFavorite(db, media, id, images, owner, other, admin);
            statusesAndImages(db, media, id, images, area, amenities);
            rejectUploads(db, media, work, area, amenities, jpeg, png);
            tryRollback(db, media, area, amenities, jpeg, png);
            deleteRooms(db, media, id, images, other, admin, area, amenities, png);
        }
    }

    private static void profile(Session session) throws Exception {
        status(get("/user/profile", session), 200);
        var invalid = post("/user/profile", session, fields("fullName", "", "phone", "x"));
        status(invalid, 400);
        var wrong = post("/user/profile", session, fields("fullName", "B09 Profile", "phone", "0900000093",
                "currentPassword", "synthetic wrong", "newPassword", FIXTURE_PASSWORD, "confirmation", FIXTURE_PASSWORD));
        status(wrong, 400);
        check(wrong.body().contains("data-tf-field-error=\"currentPassword\"")
                && !wrong.body().contains(FIXTURE_PASSWORD), null);
        var changed = post("/user/profile", session, fields("fullName", "B09 <Profile>", "phone", "0900000093",
                "email", "ignored@example.test", "role", "ADMIN", "status", "LOCKED",
                "currentPassword", DEMO, "newPassword", FIXTURE_PASSWORD, "confirmation", FIXTURE_PASSWORD));
        redirect(changed, "/user/profile");
        var profile = get("/user/profile", session);
        check(profile.body().contains("B09 &lt;Profile&gt;") && profile.body().contains("binh@example.test")
                && profile.body().contains("0900000093"), null);
        login("binh@example.test", DEMO, 400);
        login("binh@example.test", FIXTURE_PASSWORD, 303);
        check(true, "B09-02 Profile validation, password change, escaped output and login with new password");
    }

    private static void mediaAndFavorite(Connection db, Path media, int id, List<Image> images,
                                          Session owner, Session other, Session admin) throws Exception {
        String route = "/media?id=" + images.get(0).id();
        status(get(route, null), 404);
        status(get(route, other), 404);
        byte[] bytes = Files.readAllBytes(media.resolve(images.get(0).file()));
        var stream = bytes(route, owner);
        String jpegType = stream.headers().firstValue("Content-Type").orElse("");
        String pngType = bytes("/media?id=" + images.get(1).id(), owner).headers()
                .firstValue("Content-Type").orElse("");
        if (!jpegType.equals("image/jpeg") || !pngType.equals("image/png")) {
            throw new AssertionError("Unexpected image MIME: " + jpegType + " / " + pngType);
        }
        check(stream.statusCode() == 200 && Arrays.equals(bytes, stream.body())
                        && stream.headers().firstValue("X-Content-Type-Options").orElse("").equals("nosniff")
                        && stream.headers().firstValue("Cache-Control").orElse("").equals("private, no-store"),
                "B09-07 Media verifies private access, byte content, MIME, nosniff and no-store");
        status(get(route, admin), 200);
        status(get("/media?id=0", null), 404);
        status(get("/media?id=2147483647", null), 404);
        Path imageFile = media.resolve(images.get(0).file());
        Path moved = Files.move(imageFile, media.resolve("b09-relocation.tmp"));
        try {
            status(get(route, admin), 404);
        } finally {
            Files.move(moved, imageFile);
        }
        Path relocated = Files.createDirectory(media.getParent().resolve("media-copy"));
        Files.copy(imageFile, relocated.resolve(imageFile.getFileName()));
        System.setProperty("trofinder.media.root", relocated.toString());
        try (var stored = new RoomImageStore().open(images.get(0).file())) {
            check(stored != null && Arrays.equals(bytes, stored.input().readAllBytes()), null);
        } finally {
            System.clearProperty("trofinder.media.root");
        }
        check(true, "B09-08 Missing file/metadata and portable copy of local image store");

        status(post(TOGGLE, other, fields("roomId", "" + id)), 404);
        execute(db, "UPDATE rooms SET approval_status='APPROVED', availability='RENTED' WHERE id=?", id);
        status(get(route, null), 200);
        redirect(post(TOGGLE, other, fields("roomId", "" + id, "returnTo", "detail")), "/room?id=" + id);
        int otherId = scalar(db, "SELECT id FROM users WHERE email=?", "binh@example.test");
        int adminId = scalar(db, "SELECT id FROM users WHERE email=?", "admin@example.test");
        check(new FavoriteBO().findSavedRoomIds(otherId, List.of(id, id, Integer.MAX_VALUE)).equals(Set.of(id))
                        && new FavoriteBO().findSavedRoomIds(adminId, List.of(id)).isEmpty()
                        && new FavoriteBO().findSavedRoomIds(otherId, List.of()).isEmpty(),
                "B09-09 Saved batch API, approved RENTED and viewer role");
        var favoriteDao = new FavoriteDAO();
        long beforeQuery = sessionSelects(db);
        favoriteDao.findSavedRoomIds(db, otherId, List.of(id));
        long afterOne = sessionSelects(db);
        favoriteDao.findSavedRoomIds(db, otherId, List.of(id, id + 1, id + 2));
        check(afterOne - beforeQuery == 1 && sessionSelects(db) - afterOne == 1,
                "B09-18 Favorite DAO Com_select: one room = 1, three rooms = 1");
        var before = get("/user/favorites", other);
        check(before.statusCode() == 200 && before.body().contains("B09 full form"), null);
        execute(db, "UPDATE users SET status='LOCKED' WHERE email=?", "an@example.test");
        status(get(route, null), 404);
        status(get(route, owner), 404);
        status(get(route, admin), 200);
        var hidden = get("/user/favorites", other);
        check(hidden.statusCode() == 200 && hidden.body().contains("data-tf-hidden-favorite=\"" + id + "\"")
                        && !hidden.body().contains("B09 full form")
                        && !hidden.body().contains("/room?id=" + id)
                        && !hidden.body().contains(images.get(0).file()), null);
        status(request(TOGGLE, other).header("Content-Type", "application/x-www-form-urlencoded")
                .POST(HttpRequest.BodyPublishers.ofString("roomId=" + id)).build(), 403);
        status(get(TOGGLE, other), 405);
        redirect(post(TOGGLE, other, fields("roomId", "" + id, "returnTo", "//example.test")), "/user/favorites");
        status(post(TOGGLE, other, fields("roomId", "" + id)), 404);
        execute(db, "UPDATE users SET status='ACTIVE' WHERE email=?", "an@example.test");
        redirect(post(TOGGLE, other, fields("roomId", "" + id, "returnTo", "search", "keyword", "phòng & sân",
                "sort", "price_desc", "page", "2", "includeRented", "true")),
                "/rooms?keyword=" + enc("phòng & sân") + "&sort=price_desc&page=2&includeRented=true");
        redirect(post(TOGGLE, other, fields("roomId", "" + id, "returnTo", "search", "sort", "invalid")), "/user/favorites");
        redirect(post(TOGGLE, other, fields("roomId", "" + id, "returnTo", "home")), "/home");
        check(true, "B09-10 Favorite add/remove, hidden item, lock visibility, CSRF and fixed redirects");
    }

    private static long sessionSelects(Connection db) throws Exception {
        try (var statement = db.createStatement(); var rows = statement.executeQuery("SHOW SESSION STATUS LIKE 'Com_select'")) {
            if (!rows.next()) {
                throw new AssertionError("Missing MariaDB Com_select");
            }
            return rows.getLong(2);
        }
    }

    private static void statusesAndImages(Connection db, Path media, int id, List<Image> images,
                                            int area, List<Integer> amenities) throws Exception {
        var owner = login("an@example.test", DEMO, 303);
        var fresh = fields(owner, "B09 revision updated", area, amenities);
        status(post(ROOMS + "/availability", owner, fields("id", "" + id, "availability", "AVAILABLE")), 303);
        check(scalar(db, "SELECT COUNT(*) FROM rooms WHERE id=? AND availability='AVAILABLE'"
                + " AND approval_status='APPROVED' AND content_revision=2", id) == 1,
                "B09-11 Availability independent of approval and revision");
        var repeated = new ArrayList<>(fresh);
        repeated.removeIf(f -> f.name().equals("address"));
        repeated.add(new Field("address", "Số 12 Đường QA009 (+84) 900.000 092"));
        var invalid = multipart(EDIT, owner, edit(repeated, id, 2), List.of());
        check(invalid.statusCode() == 400 && invalid.body().contains("data-tf-field-error=\"address\"")
                        && invalid.body().contains("name=\"contentRevision\" value=\"2\""), null);
        var badCatalog = fields(owner, "B09 invalid area", Integer.MAX_VALUE, amenities);
        var rejected = multipart(CREATE, owner, badCatalog, List.of());
        check(rejected.statusCode() == 400 && rejected.body().contains("data-tf-field-error=\"areaId\""), null);
        var contactOnly = fields(owner, "B09 contact change", area, amenities);
        contactOnly.removeIf(f -> f.name().equals("address"));
        contactOnly.add(new Field("address", "Số 12/3 Đường QA009, 0900 000 094"));
        status(multipart(CREATE, owner, contactOnly, List.of()), 303);
        int contactRoom = scalar(db, "SELECT id FROM rooms WHERE title=?", "B09 contact change");
        var changedPhone = edit(contactOnly, contactRoom, 1);
        changedPhone.removeIf(f -> f.name().equals("contactPhone"));
        changedPhone.add(new Field("contactPhone", "0084 900 000 094"));
        var duplicateContact = multipart(EDIT, owner, changedPhone, List.of());
        check(duplicateContact.statusCode() == 400 && duplicateContact.body()
                .contains("data-tf-field-error=\"address\"")
                && scalar(db, "SELECT content_revision FROM rooms WHERE id=?", contactRoom) == 1, null);
        status(post(ROOMS + "/delete", owner, fields("id", "" + contactRoom)), 303);
        var first = HTTP.sendAsync(multipartRequest(EDIT, owner, edit(fresh, id, 2), List.of()),
                HttpResponse.BodyHandlers.discarding());
        var second = HTTP.sendAsync(multipartRequest(EDIT, owner,
                        edit(fields(owner, "B09 other concurrent edit", area, amenities), id, 2), List.of()),
                HttpResponse.BodyHandlers.discarding());
        CompletableFuture.allOf(first, second).join();
        check(Set.of(first.join().statusCode(), second.join().statusCode()).equals(Set.of(303, 409))
                        && scalar(db, "SELECT COUNT(*) FROM rooms WHERE id=? AND approval_status='PENDING'"
                        + " AND reject_reason IS NULL AND content_revision=3", id) == 1,
                "B09-12 Contact privacy, catalog checking, concurrent stale edit and APPROVED to PENDING");

        String imageId = String.valueOf(images.get(2).id());
        redirect(post(ROOMS + "/images/cover", owner, fields("id", "" + id, "imageId", imageId,
                "contentRevision", "3")), EDIT + "?id=" + id);
        status(post(ROOMS + "/images/delete", owner, fields("id", "" + id, "imageId", imageId,
                "contentRevision", "3")), 409);
        check(scalar(db, "SELECT COUNT(*) FROM room_images WHERE room_id=? AND is_cover=1 AND id=?", id, images.get(2).id())
                        == 1, null);
        redirect(post(ROOMS + "/images/delete", owner, fields("id", "" + id, "imageId", imageId,
                "contentRevision", "4")), EDIT + "?id=" + id);
        check(!Files.exists(media.resolve(images.get(2).file()))
                        && scalar(db, "SELECT id FROM room_images WHERE room_id=? ORDER BY is_cover DESC,sort_order,id LIMIT 1", id)
                        == images.get(0).id() && scalar(db, "SELECT content_revision FROM rooms WHERE id=?", id) == 5,
                "B09-13 Cover uniqueness and fallback, stale image action, revision and post-commit file cleanup");
    }

    private static void rejectUploads(Connection db, Path media, Path work, int area,
                                      List<Integer> amenities, Upload jpeg, Upload png) throws Exception {
        var user = login("an@example.test", DEMO, 303);
        var valid = fields(user, "B09 rejected fixture", area, amenities);
        var pngWrongExtension = new Upload("images", "fixture.jpg", "image/jpeg", png.content());
        status(multipart(CREATE, user, fields(user, "B09 sniffed PNG", area, amenities),
                List.of(pngWrongExtension)), 303);
        int sniffed = scalar(db, "SELECT id FROM rooms WHERE title=?", "B09 sniffed PNG");
        check(images(db, sniffed).get(0).file().endsWith(".png"), null);
        status(post(ROOMS + "/delete", user, fields("id", "" + sniffed)), 303);
        long files = storedCount(media);
        int rooms = scalar(db, "SELECT COUNT(*) FROM rooms");
        byte[] blank = "fixture text".getBytes(StandardCharsets.UTF_8);
        var invalid = new Upload("images", "fixture.png", "image/png", blank);
        status(multipart(CREATE, user, valid, List.of(jpeg, invalid)), 400);
        status(multipart(CREATE, user, valid, List.of(new Upload("images", "broken.jpg", "image/jpeg",
                Arrays.copyOf(jpeg.content(), 15)))), 400);
        status(multipart(CREATE, user, valid, List.of(new Upload("images", "wide.png", "image/png",
                image("png", 6001, 1)))), 400);
        status(multipart(CREATE, user, valid, List.of(png, png, png, png, png, png)), 400);
        status(multipart(CREATE, user, valid, List.of(new Upload("images", "large.png", "image/png",
                new byte[5 * 1024 * 1024 + 1]))), 413);
        var sized = new Upload("images", "sized.png", "image/png", new byte[4_800_000]);
        status(multipart(CREATE, user, valid, List.of(sized, sized, sized, sized, sized, sized)), 413);
        check(storedCount(media) == files && scalar(db, "SELECT COUNT(*) FROM rooms") == rooms
                        && storedCount(media.resolve(".staging")) == 0,
                "B09-14 JPEG/PNG sniffing, invalid/oversize rejection and partial-stage rollback without rows or files");

        var noToken = valid.stream().filter(f -> !f.name().equals("csrfToken")).toList();
        status(multipart(CREATE, user, noToken, List.of(jpeg)), 403);
        var wrong = new ArrayList<>(noToken);
        wrong.add(new Field("csrfToken", "z".repeat(43)));
        status(multipart(CREATE, user, wrong, List.of(jpeg)), 403);
        var duplicate = new ArrayList<>(valid);
        duplicate.add(new Field("csrfToken", user.token()));
        status(multipart(CREATE, user, duplicate, List.of(jpeg)), 403);
        var fileToken = new Upload("csrfToken", "fixture.txt", "text/plain", user.token().getBytes(StandardCharsets.US_ASCII));
        status(multipart(CREATE, user, noToken, List.of(fileToken, jpeg)), 403);
        status(multipart(CREATE + "?csrfToken=" + user.token(), user, noToken, List.of(jpeg)), 403);
        status(multipart("/user/profile", user, valid, List.of(jpeg)), 403);
        status(send(request(CREATE, user).header("Content-Type", "multipart/form-data; boundary=" + BOUNDARY)
                .header("X-CSRF-Token", user.token()).POST(HttpRequest.BodyPublishers.ofByteArray(multipartBody(noToken,
                        List.of(jpeg)))).build()), 403);
        status(send(request(CREATE, user).header("Content-Type", "multipart/form-data")
                .POST(HttpRequest.BodyPublishers.ofString("missing boundary")).build()), 400);
        waitForPartCleanup(work);
        check(scalar(db, "SELECT COUNT(*) FROM rooms") == rooms && storedCount(media) == files,
                "B09-15 Multipart CSRF body-only, exact allowlist, malformed body and temporary part cleanup");
    }

    private static void deleteRooms(Connection db, Path media, int id, List<Image> images, Session other,
                                    Session admin, int area, List<Integer> amenities, Upload png) throws Exception {
        var owner = login("an@example.test", DEMO, 303);
        status(post(ROOMS + "/delete", other, fields("id", "" + id)), 403);
        status(post(ROOMS + "/delete", admin, fields("id", "" + id)), 403);
        status(post(ROOMS + "/delete", owner, fields("id", "" + id)), 303);
        check(scalar(db, "SELECT COUNT(*) FROM room_images WHERE room_id=?", id) == 0
                        && scalar(db, "SELECT COUNT(*) FROM room_amenities WHERE room_id=?", id) == 0
                        && scalar(db, "SELECT COUNT(*) FROM favorites WHERE room_id=?", id) == 0
                        && images.stream().noneMatch(image -> Files.exists(media.resolve(image.file()))), null);
        status(multipart(CREATE, owner, fields(owner, "B09 Admin deletion", area, amenities), List.of(png)), 303);
        int adminRoom = scalar(db, "SELECT id FROM rooms WHERE title=?", "B09 Admin deletion");
        var image = images(db, adminRoom).get(0);
        var actor = new AuthBO().login("admin@example.test", DEMO).orElseThrow();
        new MyRoomBO().delete(actor, adminRoom);
        check(!Files.exists(media.resolve(image.file())) && scalar(db, "SELECT COUNT(*) FROM rooms WHERE id=?", adminRoom) == 0,
                "B09-16 Owner deletion, FK cascades and shared Admin deletion API");
    }

    private static void tryRollback(Connection db, Path media, int area, List<Integer> amenities,
                                    Upload jpeg, Upload png) throws Exception {
        var user = login("an@example.test", DEMO, 303);
        long fileCount = storedCount(media);
        int imageCount = scalar(db, "SELECT COUNT(*) FROM room_images");
        status(multipart(CREATE, user, fields(user, "B09 forced rollback", area, amenities), List.of(jpeg, png)), 500);
        check(scalar(db, "SELECT COUNT(*) FROM rooms WHERE title=?", "B09 forced rollback") == 0
                        && scalar(db, "SELECT COUNT(*) FROM room_images") == imageCount
                        && storedCount(media) == fileCount && storedCount(media.resolve(".staging")) == 0,
                "B09-19 MariaDB fixture rejects second image insert; rollback removes published and staged files");
    }

    private static List<Field> fields(Session user, String title, int area, List<Integer> amenities) {
        var result = new ArrayList<>(fields("csrfToken", user.token(), "title", title, "description",
                "Mô tả phòng tổng hợp", "areaId", "" + area, "price", "1700000", "areaM2", "22.5",
                "address", "Số 12/3 Đường QA009", "contactPhone", "0900000092"));
        for (int amenity : amenities) {
            result.add(new Field("amenityId", String.valueOf(amenity)));
        }
        return result;
    }

    private static List<Field> edit(List<Field> base, int id, int revision) {
        var result = new ArrayList<>(base);
        result.addAll(fields("id", "" + id, "contentRevision", "" + revision));
        return result;
    }

    private static List<Field> fields(String... entries) {
        var result = new ArrayList<Field>();
        for (int index = 0; index < entries.length; index += 2) {
            result.add(new Field(entries[index], entries[index + 1]));
        }
        return result;
    }

    private static Session login(String email, String password, int expected) throws Exception {
        var form = get("/login", null);
        var browser = new Session(cookie(form), token(form.body()));
        var auth = post("/login", browser, fields("email", email, "password", password));
        status(auth, expected);
        if (expected != 303) {
            return null;
        }
        var signed = new Session(cookie(auth), "");
        return new Session(signed.cookie(), token(get(auth.headers().firstValue("Location").orElseThrow()
                .substring("/trofinder".length()), signed).body()));
    }

    private static String token(String body) {
        var match = TOKEN.matcher(body);
        if (!match.find()) {
            throw new AssertionError("CSRF marker missing");
        }
        return match.group(1);
    }

    private static String cookie(HttpResponse<?> reply) {
        return reply.headers().firstValue("Set-Cookie").orElseThrow().split(";", 2)[0];
    }

    private static HttpResponse<String> post(String path, Session user, List<Field> values) throws Exception {
        var params = new ArrayList<Field>(values);
        params.add(new Field("csrfToken", user.token()));
        String form = params.stream().map(p -> enc(p.name()) + "=" + enc(p.text()))
                .collect(java.util.stream.Collectors.joining("&"));
        return send(request(path, user).header("Content-Type", "application/x-www-form-urlencoded")
                .POST(HttpRequest.BodyPublishers.ofString(form)).build());
    }

    private static HttpResponse<String> get(String path, Session user) throws Exception {
        return send(request(path, user).GET().build());
    }

    private static HttpResponse<byte[]> bytes(String path, Session user) throws Exception {
        return HTTP.send(request(path, user).GET().build(), HttpResponse.BodyHandlers.ofByteArray());
    }

    private static HttpResponse<String> multipart(String path, Session browser, List<Field> values, List<Upload> images)
            throws Exception {
        return send(multipartRequest(path, browser, values, images));
    }

    private static HttpRequest multipartRequest(String path, Session browser, List<Field> values, List<Upload> images)
            throws IOException {
        return request(path, browser).header("Content-Type", "multipart/form-data; boundary=" + BOUNDARY)
                .POST(HttpRequest.BodyPublishers.ofByteArray(multipartBody(values, images))).build();
    }

    private static byte[] multipartBody(List<Field> values, List<Upload> images) throws IOException {
        var body = new ByteArrayOutputStream();
        for (var field : values) {
            write(body, "--" + BOUNDARY + "\r\nContent-Disposition: form-data; name=\"" + field.name()
                    + "\"\r\n\r\n" + field.text() + "\r\n");
        }
        for (var upload : images) {
            write(body, "--" + BOUNDARY + "\r\nContent-Disposition: form-data; name=\"" + upload.field()
                    + "\"; filename=\"" + upload.name() + "\"\r\nContent-Type: " + upload.type() + "\r\n\r\n");
            body.writeBytes(upload.content());
            write(body, "\r\n");
        }
        write(body, "--" + BOUNDARY + "--\r\n");
        return body.toByteArray();
    }

    private static void write(ByteArrayOutputStream body, String text) {
        body.writeBytes(text.getBytes(StandardCharsets.UTF_8));
    }

    private static byte[] image(String format, int width, int height) throws IOException {
        var image = new BufferedImage(width, height, BufferedImage.TYPE_INT_RGB);
        var out = new ByteArrayOutputStream();
        if (!ImageIO.write(image, format, out)) {
            throw new AssertionError("Missing ImageIO writer for QA fixture");
        }
        return out.toByteArray();
    }

    private static HttpRequest.Builder request(String route, Session browser) {
        var request = HttpRequest.newBuilder(URI.create(BASE + route)).timeout(Duration.ofSeconds(30));
        return browser == null ? request : request.header("Cookie", browser.cookie());
    }

    private static HttpResponse<String> send(HttpRequest request) throws Exception {
        return HTTP.send(request, HttpResponse.BodyHandlers.ofString(StandardCharsets.UTF_8));
    }

    private static String enc(String text) {
        return URLEncoder.encode(text, StandardCharsets.UTF_8);
    }

    private static void status(HttpRequest request, int expected) throws Exception {
        status(send(request), expected);
    }

    private static void status(HttpResponse<?> reply, int expected) {
        if (reply.statusCode() != expected) {
            throw new AssertionError(reply.uri().getPath() + " expected HTTP " + expected + ", got " + reply.statusCode());
        }
    }

    private static void redirect(HttpResponse<?> reply, String route) {
        status(reply, 303);
        if (!reply.headers().firstValue("Location").orElse("").equals("/trofinder" + route)) {
            throw new AssertionError("Unexpected PRG Location");
        }
    }

    private static List<Image> images(Connection db, int id) throws Exception {
        try (var query = statement(db, "SELECT id,file_name FROM room_images WHERE room_id=? ORDER BY sort_order,id", id);
             var rows = query.executeQuery()) {
            var images = new ArrayList<Image>();
            while (rows.next()) {
                images.add(new Image(rows.getInt(1), rows.getString(2)));
            }
            return images;
        }
    }

    private static int scalar(Connection db, String sql, Object... args) throws Exception {
        return ids(db, sql, args).get(0);
    }

    private static List<Integer> ids(Connection db, String sql, Object... args) throws Exception {
        try (var query = statement(db, sql, args); var rows = query.executeQuery()) {
            var ids = new ArrayList<Integer>();
            while (rows.next()) {
                ids.add(rows.getInt(1));
            }
            return ids;
        }
    }

    private static void execute(Connection db, String sql, Object... args) throws Exception {
        try (var query = statement(db, sql, args)) {
            query.executeUpdate();
        }
    }

    private static java.sql.PreparedStatement statement(Connection db, String sql, Object... args) throws Exception {
        var query = db.prepareStatement(sql);
        for (int index = 0; index < args.length; index++) {
            query.setObject(index + 1, args[index]);
        }
        return query;
    }

    private static long storedCount(Path folder) throws IOException {
        try (var contents = Files.list(folder)) {
            return contents.filter(Files::isRegularFile).count();
        }
    }

    private static void waitForPartCleanup(Path work) throws Exception {
        for (int attempt = 0; attempt < 20; attempt++) {
            try (var files = Files.walk(work)) {
                if (files.noneMatch(path -> path.getFileName().toString().startsWith("upload_"))) {
                    return;
                }
            }
            Thread.sleep(100);
        }
        throw new AssertionError("Multipart temporary files remain in Tomcat work directory");
    }

    private static void check(boolean value, String message) {
        if (!value) {
            throw new AssertionError(message == null ? "Unexpected fixture result" : message);
        }
        if (message != null) {
            System.out.println("PASS " + message);
        }
    }
}
