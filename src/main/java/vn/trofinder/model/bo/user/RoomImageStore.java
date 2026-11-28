package vn.trofinder.model.bo.user;

import java.io.IOException;
import java.io.InputStream;
import java.nio.file.FileAlreadyExistsException;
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
    private static volatile Deployment webDeployment;

    public record RoomUpload(InputStream input, long size) { }
    record StagedImage(Path temporary, String name) { }

    private record Deployment(String realPath) { }

    /** Called at context startup so servlet and BO calls use the same deployed root. */
    public static void registerWebDeployment(String realPath) {
        webDeployment = new Deployment(realPath);
    }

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
            if (!Files.isDirectory(canonical)) {
                throw new IOException("TroFinder media root is unavailable.");
            }
            checkDeployment(root.normalize(), canonical);
            return canonical;
        } catch (InvalidPathException error) {
            throw new IOException("TroFinder media root is invalid.");
        }
    }

    private void checkDeployment(Path configured, Path media) throws IOException {
        Deployment deployment = webDeployment;
        String webRoot = deployment == null ? System.getProperty("trofinder.web.root") : deployment.realPath();
        if (deployment == null && (webRoot == null || webRoot.isBlank())) {
            throw new IOException("A standalone JVM must specify trofinder.web.root.");
        }
        if (webRoot != null) {
            Path deployed = Path.of(webRoot);
            if (!deployed.isAbsolute() || !Files.isDirectory(deployed)) {
                throw new IOException("TroFinder web root must name an existing absolute directory.");
            }
            requireSeparate(configured, media, deployed);
        }
        requireSeparate(configured, media, Path.of("src", "main", "webapp"));
        requireSeparate(configured, media, Path.of("target", "trofinder"));
        for (String property : new String[]{"catalina.base", "catalina.home"}) {
            String container = System.getProperty(property);
            if (container != null && !container.isBlank()) {
                requireSeparate(configured, media, Path.of(container, "webapps"));
                requireSeparate(configured, media, Path.of(container, "wtpwebapps"));
            }
        }
        if (inWtp(configured) || inWtp(media)) {
            throw new IOException("TroFinder media root must be outside Eclipse WTP deployments.");
        }
    }

    private static boolean inWtp(Path path) {
        for (Path component : path) {
            if (component.toString().equalsIgnoreCase("wtpwebapps")) {
                return true;
            }
        }
        return false;
    }

    private static void requireSeparate(Path configured, Path media, Path web) throws IOException {
        Path absolute = web.toAbsolutePath().normalize();
        Path canonical = Files.exists(web) ? web.toRealPath() : absolute;
        if (configured.startsWith(absolute) || absolute.startsWith(configured)
                || media.startsWith(canonical) || canonical.startsWith(media)) {
            throw new IOException("TroFinder media root must be separate from the deployed web application.");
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

    StagedImage stage(RoomUpload upload) throws IOException, UserRoomException {
        if (upload.size() > MAX_IMAGE_BYTES) {
            throw new UserRoomException(413);
        }
        Path root = mediaRoot();
        Path staging = stagingDirectory(root, true);
        Path temporary = Files.createTempFile(staging, "upload-", ".tmp");
        boolean valid = false;
        try {
            byte[] bytes = upload.input().readNBytes((int) MAX_IMAGE_BYTES + 1);
            if (bytes.length > MAX_IMAGE_BYTES) {
                throw new UserRoomException(413);
            }
            Files.write(stagedPath(mediaRoot(), temporary), bytes, StandardOpenOption.TRUNCATE_EXISTING,
                    StandardOpenOption.WRITE, LinkOption.NOFOLLOW_LINKS);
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
        Path root = mediaRoot();
        Path source = stagedPath(root, image.temporary());
        if (!NAME.matcher(image.name()).matches() || !Files.isRegularFile(source, LinkOption.NOFOLLOW_LINKS)) {
            throw new IOException("Invalid staged room image.");
        }
        Files.move(source, root.resolve(image.name()));
    }

    void discard(Path path) {
        try {
            Files.deleteIfExists(stagedPath(mediaRoot(), path));
        } catch (IOException | SecurityException error) {
            LOG.warning("A staged room image could not be removed.");
        }
    }

    private static Path stagingDirectory(Path root, boolean create) throws IOException {
        Path staging = root.resolve(".staging");
        if (create) {
            try {
                Files.createDirectory(staging);
            } catch (FileAlreadyExistsException existing) {
                // The existing entry is validated below before it can be used.
            }
        }
        if (!Files.isDirectory(staging, LinkOption.NOFOLLOW_LINKS) || !staging.toRealPath().equals(staging)) {
            throw new IOException("TroFinder staging directory must be local to the media root.");
        }
        return staging;
    }

    private static Path stagedPath(Path root, Path path) throws IOException {
        if (!stagingDirectory(root, false).equals(path.getParent())
                || !path.getFileName().toString().startsWith("upload-")) {
            throw new IOException("Invalid temporary room image path.");
        }
        return path;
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
