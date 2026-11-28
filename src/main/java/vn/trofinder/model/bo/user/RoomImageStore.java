package vn.trofinder.model.bo.user;

import java.io.IOException;
import java.io.InputStream;
import java.nio.file.Files;
import java.nio.file.InvalidPathException;
import java.nio.file.LinkOption;
import java.nio.file.Path;
import java.nio.file.StandardOpenOption;
import java.util.UUID;
import java.util.regex.Pattern;
import java.util.logging.Logger;
import javax.imageio.ImageIO;
import javax.imageio.stream.FileImageInputStream;

public final class RoomImageStore {
    private static final Logger LOG = Logger.getLogger(RoomImageStore.class.getName());
    private static final Pattern NAME = Pattern.compile(
            "[0-9a-f]{8}(?:-[0-9a-f]{4}){3}-[0-9a-f]{12}\\.(jpg|png)");
    public static final long MAX_IMAGE_BYTES = 5L * 1024 * 1024;
    public static final long MAX_REQUEST_BYTES = 26L * 1024 * 1024;
    public static final int MAX_IMAGES = 5;
    private static final int MAX_EDGE = 6000;
    private static final long MAX_PIXELS = 16_000_000;

    public record RoomUpload(InputStream input, long size) { }
    record StagedImage(Path temporary, String name) { }

    public record LocalImage(InputStream input, String contentType) implements AutoCloseable {
        @Override
        public void close() throws IOException {
            input.close();
        }
    }

    private Path mediaRoot() throws IOException {
        String value = System.getProperty("trofinder.media.root");
        if (value == null || value.isBlank()) {
            value = System.getenv("TROFINDER_MEDIA_ROOT");
        }
        if (value == null || value.isBlank()) {
            throw new IOException("TroFinder media root is not configured.");
        }
        try {
            Path root = Path.of(value);
            if (!root.isAbsolute()) {
                throw new IOException("TroFinder media root must be an absolute path.");
            }
            Path canonical = root.toRealPath();
            String base = System.getProperty("catalina.base");
            if (base != null) {
                Path webapps = Path.of(base).resolve("webapps").toFile().getCanonicalFile().toPath();
                if (canonical.startsWith(webapps) || webapps.startsWith(canonical)) {
                    throw new IOException("TroFinder media root must be separate from Tomcat webapps.");
                }
            }
            if (!Files.isDirectory(canonical)) {
                throw new IOException("TroFinder media root is unavailable.");
            }
            return canonical;
        } catch (InvalidPathException error) {
            throw new IOException("TroFinder media root is invalid.");
        }
    }

    public LocalImage open(String name) throws IOException {
        if (!NAME.matcher(name).matches()) {
            return null;
        }
        Path file = mediaRoot().resolve(name);
        if (!Files.isRegularFile(file, LinkOption.NOFOLLOW_LINKS)) {
            return null;
        }
        return new LocalImage(Files.newInputStream(file, LinkOption.NOFOLLOW_LINKS),
                name.endsWith(".png") ? "image/png" : "image/jpeg");
    }

    public void requireOutside(String webRoot) throws IOException {
        if (webRoot != null) {
            Path deployed = Path.of(webRoot).toFile().getCanonicalFile().toPath();
            Path root = mediaRoot();
            if (root.startsWith(deployed) || deployed.startsWith(root)) {
                throw new IOException("TroFinder media root must be separate from the deployed web application.");
            }
        }
    }

    StagedImage stage(RoomUpload upload) throws IOException, UserRoomException {
        if (upload.size() > MAX_IMAGE_BYTES) {
            throw new UserRoomException(413);
        }
        Path root = mediaRoot();
        Path staging = root.resolve(".staging");
        Files.createDirectories(staging);
        if (!staging.toRealPath().equals(staging)) {
            throw new IOException("TroFinder staging directory must be local to the media root.");
        }
        Path temporary = Files.createTempFile(staging, "upload-", ".tmp");
        boolean valid = false;
        try {
            byte[] bytes = upload.input().readNBytes((int) MAX_IMAGE_BYTES + 1);
            if (bytes.length > MAX_IMAGE_BYTES) {
                throw new UserRoomException(413);
            }
            Files.write(temporary, bytes, StandardOpenOption.TRUNCATE_EXISTING, StandardOpenOption.WRITE);
            String extension = verifyFormat(temporary);
            valid = true;
            return new StagedImage(temporary, UUID.randomUUID() + "." + extension);
        } finally {
            if (!valid) {
                discard(temporary);
            }
        }
    }

    private String verifyFormat(Path path) throws IOException, UserRoomException {
        try (var input = new FileImageInputStream(path.toFile())) {
            var readers = ImageIO.getImageReaders(input);
            if (!readers.hasNext()) {
                throw invalidImage();
            }
            var reader = readers.next();
            try {
                String extension = switch (reader.getFormatName().toLowerCase(java.util.Locale.ROOT)) {
                    case "jpeg" -> "jpg";
                    case "png" -> "png";
                    default -> throw invalidImage();
                };
                boolean[] warning = {false};
                reader.addIIOReadWarningListener((source, message) -> warning[0] = true);
                reader.setInput(input, true, true);
                int width = reader.getWidth(0);
                int height = reader.getHeight(0);
                if (width < 1 || height < 1 || width > MAX_EDGE || height > MAX_EDGE
                        || (long) width * height > MAX_PIXELS) {
                    throw new UserRoomException("images", "Ảnh vượt giới hạn kích thước pixel.");
                }
                var decoded = reader.read(0);
                if (decoded == null || warning[0]) {
                    throw invalidImage();
                }
                decoded.flush();
                return extension;
            } catch (IOException | IllegalArgumentException error) {
                throw invalidImage();
            } finally {
                reader.dispose();
            }
        }
    }

    private static UserRoomException invalidImage() {
        return new UserRoomException("images", "Chỉ chấp nhận ảnh JPEG hoặc PNG đọc được.");
    }

    void publish(StagedImage image) throws IOException {
        Files.move(image.temporary(), image.temporary().getParent().getParent().resolve(image.name()));
    }

    void discard(Path path) {
        try {
            Files.deleteIfExists(path);
        } catch (IOException | SecurityException error) {
            LOG.warning("A staged room image could not be removed.");
        }
    }

    void cleanup(int roomId, Iterable<String> names) {
        for (String name : names) {
            try {
                if (NAME.matcher(name).matches()) {
                    Files.deleteIfExists(mediaRoot().resolve(name));
                } else {
                    LOG.warning(() -> "Media cleanup skipped unrecognized storage name for room " + roomId);
                }
            } catch (IOException | SecurityException error) {
                LOG.warning(() -> "Media cleanup requires reconciliation for room " + roomId
                        + " (" + error.getClass().getSimpleName() + ")");
            }
        }
    }
}
