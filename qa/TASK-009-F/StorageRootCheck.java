import vn.trofinder.model.bean.RoomBean;
import vn.trofinder.model.bean.UserBean;
import vn.trofinder.model.bo.auth.AuthBO;
import vn.trofinder.model.bo.user.MyRoomBO;
import vn.trofinder.model.bo.user.RoomImageStore;
import vn.trofinder.util.DBUtil;

import javax.imageio.ImageIO;
import java.awt.image.BufferedImage;
import java.io.ByteArrayInputStream;
import java.io.ByteArrayOutputStream;
import java.io.IOException;
import java.math.BigDecimal;
import java.nio.file.Files;
import java.nio.file.Path;
import java.sql.Connection;
import java.util.Arrays;
import java.util.List;
import java.util.UUID;

class StorageRootCheck {
    public static void main(String[] args) throws Exception {
        if (args.length != 2) {
            throw new AssertionError("Expected the disposable media and deployed webroot paths");
        }
        Path media = Path.of(args[0]).toRealPath();
        Path deployed = Path.of(args[1]).toRealPath();
        Path sandbox = deployed.getParent().getParent().getParent();
        try (Connection db = DBUtil.getConnection()) {
            if (!db.getMetaData().getURL().startsWith("jdbc:mariadb://127.0.0.1:13306/trofinder")
                    || !media.getParent().equals(sandbox) || media.startsWith(deployed)) {
                throw new AssertionError("Expected the disposable DB and layout");
            }
            var actor = new AuthBO().login("an@example.test", "TroFinder-Demo-001!").orElseThrow();
            int area = number(db, "SELECT MIN(id) FROM areas");
            var rooms = new MyRoomBO();
            byte[] png = image();
            Path inside = Files.createDirectory(deployed.resolve("qa-invalid-media"));
            Path wtp = Files.createDirectories(sandbox.resolve("qa-wtp/wtpwebapps/trofinder/media"));
            System.setProperty("trofinder.web.root", deployed.toString());
            try {
                System.setProperty("trofinder.media.root", media.toString());
                int id = importRoom(rooms, actor, room("QAF valid direct import", area), png);
                String name;
                try (var query = db.prepareStatement("SELECT file_name FROM room_images WHERE room_id = ?")) {
                    query.setInt(1, id);
                    try (var rows = query.executeQuery()) {
                        if (!rows.next()) {
                            throw new AssertionError("Direct import did not persist image metadata");
                        }
                        name = rows.getString(1);
                    }
                }
                try (var saved = new RoomImageStore().open(name)) {
                    if (saved == null || !Arrays.equals(png, saved.input().readAllBytes())) {
                        throw new AssertionError("Direct import did not publish a readable PNG");
                    }
                }
                rooms.delete(actor, id);
                check(Files.notExists(media.resolve(name)), "F09-01 Direct create/open/delete work with a safe external root");

                for (Path badRoot : List.of(deployed, inside, deployed.getParent(), wtp)) {
                    System.setProperty("trofinder.media.root", badRoot.toString());
                    expectRejected(rooms, actor, area, png);
                    if (Files.exists(badRoot.resolve(".staging"))) {
                        throw new AssertionError("An unsafe root gained a staging directory");
                    }
                }
                System.setProperty("trofinder.media.root", media.toString());
                System.clearProperty("trofinder.web.root");
                expectRejected(rooms, actor, area, png);
                System.setProperty("trofinder.web.root", deployed.toString());
                check(number(db, "SELECT COUNT(*) FROM rooms WHERE title = 'QAF rejected direct import'") == 0,
                        "F09-02 Direct create rejects webroot, descendants, deployment parent, WTP and missing standalone webroot");

                System.setProperty("trofinder.media.root", inside.toString());
                for (boolean deleteRoom : List.of(true, false)) {
                    Path sentinel = Files.write(inside.resolve(UUID.randomUUID() + ".png"), png);
                    int room = rooms.create(actor, room("QAF cleanup fixture", area), new int[0], List.of());
                    try (var insert = db.prepareStatement("INSERT INTO room_images (room_id, file_name) VALUES (?, ?)")) {
                        insert.setInt(1, room);
                        insert.setString(2, sentinel.getFileName().toString());
                        insert.executeUpdate();
                    }
                    int image = number(db, "SELECT id FROM room_images WHERE room_id = ?", room);
                    if (deleteRoom) {
                        rooms.delete(actor, room);
                    } else {
                        rooms.changeImage(actor, room, 1, image, false);
                    }
                    if (number(db, "SELECT COUNT(*) FROM room_images WHERE id = ?", image) != 0
                            || !Arrays.equals(png, Files.readAllBytes(sentinel))) {
                        throw new AssertionError("Cleanup crossed into deployed webroot or changed DB commit semantics");
                    }
                }
                check(true, "F09-03 Room and image deletion commit while unsafe filesystem cleanup preserves sentinels");
            } finally {
                System.clearProperty("trofinder.media.root");
                System.clearProperty("trofinder.web.root");
            }
        }
    }

    private static byte[] image() throws IOException {
        var out = new ByteArrayOutputStream();
        if (!ImageIO.write(new BufferedImage(4, 3, BufferedImage.TYPE_INT_RGB), "png", out)) {
            throw new AssertionError("PNG writer unavailable");
        }
        return out.toByteArray();
    }

    private static RoomBean room(String title, int area) {
        var room = new RoomBean();
        room.setTitle(title);
        room.setDescription("Fixture tổng hợp.");
        room.setAddress("Số 31/5 đường QA");
        room.setContactPhone("0900000096");
        room.setAreaId(area);
        room.setAreaM2(new BigDecimal("20.5"));
        room.setPrice(1600000);
        return room;
    }

    private static int importRoom(MyRoomBO rooms, UserBean actor, RoomBean room, byte[] png) throws Exception {
        try (var input = new ByteArrayInputStream(png)) {
            return rooms.create(actor, room, new int[0], List.of(new RoomImageStore.RoomUpload(input, png.length)));
        }
    }

    private static void expectRejected(MyRoomBO rooms, UserBean actor, int area, byte[] png) throws Exception {
        try {
            importRoom(rooms, actor, room("QAF rejected direct import", area), png);
        } catch (IOException expected) {
            return;
        }
        throw new AssertionError("Direct import accepted an unsafe filesystem configuration");
    }

    private static int number(Connection db, String sql, int... args) throws Exception {
        try (var query = db.prepareStatement(sql)) {
            for (int i = 0; i < args.length; i++) {
                query.setInt(i + 1, args[i]);
            }
            try (var rows = query.executeQuery()) {
                if (!rows.next()) {
                    throw new AssertionError("Fixture row unavailable");
                }
                return rows.getInt(1);
            }
        }
    }

    private static void check(boolean result, String description) {
        if (!result) {
            throw new AssertionError(description);
        }
        System.out.println("PASS " + description);
    }
}
