package vn.trofinder.controller.user;

import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import vn.trofinder.model.bean.UserBean;
import vn.trofinder.model.bo.user.MyRoomBO;
import vn.trofinder.model.bo.user.RoomImageStore;
import vn.trofinder.util.WebUtil;

import java.io.IOException;
import java.sql.SQLException;
import java.util.logging.Logger;

@WebServlet("/media")
public final class MediaServlet extends HttpServlet {
    private static final Logger LOG = Logger.getLogger(MediaServlet.class.getName());
    private final MyRoomBO rooms = new MyRoomBO();

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response) throws IOException {
        response.setHeader("Cache-Control", "private, no-store");
        response.setHeader("X-Content-Type-Options", "nosniff");
        String[] values = request.getParameterValues("id");
        int imageId;
        try {
            if (values == null || values.length != 1 || !values[0].matches("[0-9]{1,10}")) {
                throw new NumberFormatException();
            }
            imageId = Integer.parseInt(values[0]);
            if (imageId < 1) {
                throw new NumberFormatException();
            }
        } catch (NumberFormatException error) {
            response.sendError(HttpServletResponse.SC_NOT_FOUND);
            return;
        }

        RoomImageStore.LocalImage image;
        try {
            image = rooms.openImage((UserBean) request.getAttribute(WebUtil.LOGGED_USER), imageId,
                    getServletContext().getRealPath("/"));
        } catch (SQLException error) {
            WebUtil.databaseError(response, error);
            return;
        } catch (IOException | SecurityException error) {
            LOG.warning(() -> "Local media unavailable for image " + imageId + " (" + error.getClass().getSimpleName() + ")");
            image = null;
        }
        if (image == null) {
            response.sendError(HttpServletResponse.SC_NOT_FOUND);
            return;
        }
        try (var local = image) {
            response.setCharacterEncoding(null);
            response.setContentType(local.contentType());
            local.input().transferTo(response.getOutputStream());
        }
    }
}
