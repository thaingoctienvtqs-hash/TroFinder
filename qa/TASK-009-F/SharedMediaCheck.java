import vn.trofinder.util.DBUtil;

import javax.imageio.ImageIO;
import java.awt.image.BufferedImage;
import java.net.URI;
import java.net.URLEncoder;
import java.net.http.HttpClient;
import java.net.http.HttpRequest;
import java.net.http.HttpResponse;
import java.nio.charset.StandardCharsets;
import java.nio.file.Files;
import java.nio.file.Path;
import java.sql.Connection;
import java.sql.Statement;
import java.time.Duration;
import java.util.Arrays;
import java.util.UUID;
import java.util.regex.Pattern;

class SharedMediaCheck {
    private static final String BASE = "http://127.0.0.1:18081/trofinder";
    private static final String PUBLIC_SEED_PASSWORD = "TroFinder-Demo-001!";
    private static final Pattern TOKEN = Pattern.compile("name=\"csrfToken\"\\s+value=\"([A-Za-z0-9_-]{43})\"");
    private static final HttpClient HTTP = HttpClient.newBuilder().connectTimeout(Duration.ofSeconds(5)).build();

    record Fixture(int id, Path path, String contentType) { }

    public static void main(String[] args) throws Exception {
        if (args.length != 4 || !BASE.equals(args[0])) {
            throw new AssertionError("Expected disposable Tomcat and its test media/deployment directories");
        }
        Path media = Path.of(args[1]).toRealPath();
        Path deployed = Path.of(args[2]).toRealPath();
        boolean inside = switch (args[3]) {
            case "outside" -> false;
            case "webroot" -> true;
            default -> throw new AssertionError("Unknown smoke test mode");
        };
        boolean underWebroot = media.startsWith(deployed);
        try (Connection db = DBUtil.getConnection()) {
            check(db.getMetaData().getURL().startsWith("jdbc:mariadb://127.0.0.1:13306/trofinder")
                            && inside == underWebroot && deployed.getParent().getFileName().toString().equals("qa-deploy"),
                    "S09-01 Disposable MariaDB/Tomcat and custom expanded deployment path");
            var publicJpeg = fixture(db, media, "Phòng gần trường", "jpeg", true);
            var privatePng = fixture(db, media, "Phòng chờ duyệt", "png", true);
            var missing = fixture(db, media, "Phòng gần trường", "png", false);
            String owner = login("binh@example.test");
            String other = login("an@example.test");
            String admin = login("admin@example.test");
            if (inside) {
                status(get("/media?id=" + publicJpeg.id(), null), 404);
                status(get("/media?id=" + privatePng.id(), owner), 404);
                status(get("/media?id=" + privatePng.id(), admin), 404);
                check(Files.isRegularFile(publicJpeg.path()) && Files.isRegularFile(privatePng.path()),
                        "S09-06 Misconfigured media under the actual custom webroot is refused; fixtures preserved");
                return;
            }
            assertImage(publicJpeg, null);
            assertImage(privatePng, owner);
            assertImage(privatePng, admin);
            check(true, "S09-02 JPEG/PNG exact MIME, body, private no-store and nosniff");
            status(get("/media?id=" + privatePng.id(), null), 404);
            status(get("/media?id=" + privatePng.id(), other), 404);
            check(true, "S09-03 Private photo permissions for Guest, owner, Admin and another User");
            status(get("/media?id=" + missing.id(), null), 404);
            status(get("/media?id=2147483647", admin), 404);
            check(true, "S09-04 Missing file and missing metadata return 404");
            check(!underWebroot && !deployed.startsWith(media),
                    "S09-05 Authorized images are served from a separate filesystem directory");
        }
    }

    private static Fixture fixture(Connection db, Path media, String title, String format, boolean write)
            throws Exception {
        String fileName = UUID.randomUUID() + (format.equals("jpeg") ? ".jpg" : ".png");
        Path path = media.resolve(fileName);
        if (write) {
            var image = new BufferedImage(4, 3, BufferedImage.TYPE_INT_RGB);
            if (!ImageIO.write(image, format, path.toFile())) {
                throw new AssertionError("Missing fixture image writer");
            }
        }
        try (var insert = db.prepareStatement("""
                INSERT INTO room_images (room_id, file_name)
                SELECT id, ? FROM rooms WHERE title = ?
                """, Statement.RETURN_GENERATED_KEYS)) {
            insert.setString(1, fileName);
            insert.setString(2, title);
            if (insert.executeUpdate() != 1) {
                throw new AssertionError("Expected one seed room for the fixture");
            }
            try (var ids = insert.getGeneratedKeys()) {
                if (!ids.next()) {
                    throw new AssertionError("Image fixture ID missing");
                }
                return new Fixture(ids.getInt(1), path, "image/" + format);
            }
        }
    }

    private static void assertImage(Fixture photo, String cookie) throws Exception {
        var response = get("/media?id=" + photo.id(), cookie);
        status(response, 200);
        if (!Arrays.equals(response.body(), Files.readAllBytes(photo.path()))
                || !response.headers().firstValue("Content-Type").orElse("").equals(photo.contentType())
                || !response.headers().firstValue("Cache-Control").orElse("").equals("private, no-store")
                || !response.headers().firstValue("X-Content-Type-Options").orElse("").equals("nosniff")) {
            throw new AssertionError("Wrong binary image response");
        }
    }

    private static String login(String email) throws Exception {
        var form = get("/login", null);
        var matcher = TOKEN.matcher(new String(form.body(), StandardCharsets.UTF_8));
        if (!matcher.find()) {
            throw new AssertionError("Login token marker missing");
        }
        var response = HTTP.send(request("/login", cookie(form))
                .header("Content-Type", "application/x-www-form-urlencoded")
                .POST(HttpRequest.BodyPublishers.ofString("email=" + encode(email)
                        + "&password=" + encode(PUBLIC_SEED_PASSWORD) + "&csrfToken=" + matcher.group(1))).build(),
                HttpResponse.BodyHandlers.discarding());
        status(response, 303);
        return cookie(response);
    }

    private static String encode(String value) {
        return URLEncoder.encode(value, StandardCharsets.UTF_8);
    }

    private static String cookie(HttpResponse<?> reply) {
        return reply.headers().firstValue("Set-Cookie").orElseThrow().split(";", 2)[0];
    }

    private static HttpResponse<byte[]> get(String path, String cookie) throws Exception {
        return HTTP.send(request(path, cookie).GET().build(), HttpResponse.BodyHandlers.ofByteArray());
    }

    private static HttpRequest.Builder request(String path, String cookie) {
        var request = HttpRequest.newBuilder(URI.create(BASE + path)).timeout(Duration.ofSeconds(12));
        return cookie == null ? request : request.header("Cookie", cookie);
    }

    private static void status(HttpResponse<?> reply, int expected) {
        if (reply.statusCode() != expected) {
            throw new AssertionError(reply.uri().getPath() + " expected " + expected + ", got " + reply.statusCode());
        }
    }

    private static void check(boolean result, String description) {
        if (!result) {
            throw new AssertionError(description);
        }
        System.out.println("PASS " + description);
    }
}
