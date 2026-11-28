package vn.trofinder.controller.user;

import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.MultipartConfig;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.Part;
import vn.trofinder.filter.CsrfFilter;
import vn.trofinder.model.bean.RoomBean;
import vn.trofinder.model.bo.catalog.CatalogBO;
import vn.trofinder.model.bo.user.MyRoomBO;
import vn.trofinder.model.bo.user.RoomImageStore;
import vn.trofinder.model.bo.user.RoomImageStore.RoomUpload;
import vn.trofinder.model.bo.user.UserRoomException;
import vn.trofinder.util.WebUtil;

import java.io.IOException;
import java.math.BigDecimal;
import java.nio.charset.StandardCharsets;
import java.sql.SQLException;
import java.util.ArrayList;
import java.util.LinkedHashMap;
import java.util.List;
import java.util.Map;
import java.util.logging.Logger;

@WebServlet({"/user/rooms", "/user/rooms/create", "/user/rooms/edit", "/user/rooms/availability",
        "/user/rooms/delete", "/user/rooms/images/delete", "/user/rooms/images/cover"})
@MultipartConfig(maxFileSize = RoomImageStore.MAX_IMAGE_BYTES, maxRequestSize = RoomImageStore.MAX_REQUEST_BYTES)
public final class MyRoomServlet extends HttpServlet {
    private static final Logger LOG = Logger.getLogger(MyRoomServlet.class.getName());
    private static final String LIST = "/user/rooms";
    private static final String CREATE = "/user/rooms/create";
    private static final String EDIT = "/user/rooms/edit";
    private final MyRoomBO rooms = new MyRoomBO();
    private final CatalogBO catalog = new CatalogBO();

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response) throws IOException, ServletException {
        try {
            switch (request.getServletPath()) {
                case LIST -> {
                    request.setAttribute("rooms", rooms.list(UserView.actor(request)));
                    UserView.forward(request, response, "my-rooms", "my-rooms");
                }
                case CREATE -> renderForm(request, response, 0, null, List.of(), Map.of());
                case EDIT -> renderForm(request, response, UserView.positive(UserView.parameter(request, "id")),
                        null, List.of(), Map.of());
                default -> response.sendError(405);
            }
        } catch (IllegalArgumentException error) {
            response.sendError(400);
        } catch (UserRoomException error) {
            response.sendError(error.getStatus());
        } catch (SQLException error) {
            WebUtil.databaseError(response, error);
        }
    }

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response) throws IOException, ServletException {
        String path = request.getServletPath();
        try {
            switch (path) {
                case CREATE, EDIT -> submit(request, response, path.equals(EDIT));
                case "/user/rooms/delete" -> {
                    rooms.delete(UserView.actor(request), id(request));
                    UserView.success(request, response, LIST, "Đã xóa tin.");
                }
                case "/user/rooms/availability" -> {
                    rooms.changeAvailability(UserView.actor(request), id(request),
                            RoomBean.Availability.valueOf(UserView.parameter(request, "availability")));
                    UserView.success(request, response, LIST, "Đã cập nhật tình trạng.");
                }
                case "/user/rooms/images/delete", "/user/rooms/images/cover" -> {
                    int roomId = id(request);
                    rooms.changeImage(UserView.actor(request), roomId,
                            UserView.positive(UserView.parameter(request, "contentRevision")),
                            UserView.positive(UserView.parameter(request, "imageId")), path.endsWith("/cover"));
                    UserView.success(request, response, EDIT + "?id=" + roomId, "Đã cập nhật ảnh.");
                }
                default -> response.sendError(405);
            }
        } catch (IllegalArgumentException error) {
            response.sendError(400);
        } catch (UserRoomException error) {
            response.sendError(error.getStatus());
        } catch (SQLException error) {
            WebUtil.databaseError(response, error);
        }
    }

    private void submit(HttpServletRequest request, HttpServletResponse response, boolean edit)
            throws IOException, ServletException, SQLException, UserRoomException {
        var verified = CsrfFilter.verifiedParts(request);
        if (verified == null) {
            response.sendError(400);
            return;
        }
        Map<String, List<String>> fields = new LinkedHashMap<>();
        List<Part> images = new ArrayList<>();
        for (Part part : verified.parts()) {
            if ("images".equals(part.getName())) {
                if (part.getSubmittedFileName() == null) {
                    throw new UserRoomException(400);
                }
                if (part.getSize() > 0 || !part.getSubmittedFileName().isEmpty()) {
                    images.add(part);
                }
            } else if (part.getSubmittedFileName() == null && part.getSize() <= 65535) {
                try (var input = part.getInputStream()) {
                    fields.computeIfAbsent(part.getName(), ignored -> new ArrayList<>())
                            .add(new String(input.readAllBytes(), StandardCharsets.UTF_8));
                }
            } else {
                throw new UserRoomException(400);
            }
        }
        int id = edit ? UserView.positive(single(fields, "id")) : 0;
        int revision = edit ? UserView.positive(single(fields, "contentRevision")) : 0;
        int[] selected = fields.getOrDefault("amenityId", List.of()).stream().mapToInt(UserView::positive)
                .distinct().toArray();
        RoomBean room = new RoomBean();
        room.setId(id);
        room.setContentRevision(revision);
        room.setTitle(single(fields, "title"));
        room.setDescription(single(fields, "description"));
        room.setAddress(single(fields, "address"));
        room.setContactPhone(single(fields, "contactPhone"));
        room.setPrice(optionalPositive(single(fields, "price")));
        room.setAreaId(optionalPositive(single(fields, "areaId")));
        String area = single(fields, "areaM2");
        if (area.matches("[0-9]{1,4}(\\.[0-9])?")) {
            room.setAreaM2(new BigDecimal(area));
        }
        var uploads = new ArrayList<RoomUpload>();
        try {
            if (images.size() > RoomImageStore.MAX_IMAGES) {
                throw new UserRoomException("images", "Mỗi phòng có tối đa 5 ảnh.");
            }
            if (!images.isEmpty()) {
                new RoomImageStore().requireOutside(getServletContext().getRealPath("/"));
            }
            for (Part image : images) {
                uploads.add(new RoomUpload(image.getInputStream(), image.getSize()));
            }
            if (edit) {
                rooms.edit(UserView.actor(request), id, revision, room, selected, uploads);
            } else {
                rooms.create(UserView.actor(request), room, selected, uploads);
            }
            UserView.success(request, response, LIST, edit ? "Đã lưu thay đổi." : "Đã gửi tin chờ duyệt.");
        } catch (UserRoomException error) {
            if (error.getStatus() != 400 || error.getFieldErrors().isEmpty()) {
                throw error;
            }
            response.setStatus(400);
            renderForm(request, response, id, room, java.util.Arrays.stream(selected).boxed().toList(),
                    error.getFieldErrors());
        } catch (IOException storageError) {
            if (response.isCommitted()) {
                throw storageError;
            }
            LOG.warning(() -> "Room upload storage operation failed (" + storageError.getClass().getSimpleName() + ")");
            response.sendError(500);
        } finally {
            for (var upload : uploads) {
                try {
                    upload.input().close();
                } catch (IOException closeError) {
                    LOG.warning("An upload stream could not be closed.");
                }
            }
        }
    }

    private void renderForm(HttpServletRequest request, HttpServletResponse response, int id, RoomBean submitted,
                            List<Integer> selected, Map<String, String> errors)
            throws IOException, ServletException, SQLException, UserRoomException {
        var data = id > 0 ? rooms.editData(UserView.actor(request), id) : null;
        RoomBean room = submitted != null ? submitted : data == null ? new RoomBean() : data.room();
        request.setAttribute("room", room);
        request.setAttribute("images", data == null ? List.of() : data.images());
        request.setAttribute("selectedAmenityIds", submitted != null || data == null ? selected : data.amenityIds());
        request.setAttribute("areas", catalog.findAllAreas());
        request.setAttribute("amenities", catalog.findAllAmenities());
        request.setAttribute("fieldErrors", errors);
        UserView.forward(request, response, "my-rooms", "room-form");
    }

    private static int id(HttpServletRequest request) {
        return UserView.positive(UserView.parameter(request, "id"));
    }

    private static String single(Map<String, List<String>> fields, String name) {
        var values = fields.get(name);
        if (values == null) {
            return "";
        }
        if (values.size() != 1) {
            throw new IllegalArgumentException(name);
        }
        return values.get(0);
    }

    private static int optionalPositive(String value) {
        try {
            return UserView.positive(value);
        } catch (IllegalArgumentException error) {
            return 0;
        }
    }
}
