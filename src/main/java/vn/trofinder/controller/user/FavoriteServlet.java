package vn.trofinder.controller.user;

import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import vn.trofinder.controller.publicroom.PublicRoomQuery;
import vn.trofinder.model.bo.user.FavoriteBO;
import vn.trofinder.model.bo.user.UserRoomException;
import vn.trofinder.util.WebUtil;

import java.io.IOException;
import java.net.URLEncoder;
import java.nio.charset.StandardCharsets;
import java.sql.SQLException;
import java.util.StringJoiner;

@WebServlet({"/user/favorites", "/user/favorites/toggle"})
public final class FavoriteServlet extends HttpServlet {
    private static final String FAVORITES = "/user/favorites";
    private final FavoriteBO favorites = new FavoriteBO();

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response) throws IOException, ServletException {
        if (!FAVORITES.equals(request.getServletPath())) {
            response.sendError(405);
            return;
        }
        try {
            var data = favorites.list(UserView.actor(request));
            request.setAttribute("rooms", data.rooms());
            request.setAttribute("hiddenFavoriteRoomIds", data.hiddenRoomIds());
            UserView.forward(request, response, "favorites", "favorites");
        } catch (UserRoomException error) {
            response.sendError(error.getStatus());
        } catch (SQLException error) {
            WebUtil.databaseError(response, error);
        }
    }

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response) throws IOException {
        if (FAVORITES.equals(request.getServletPath())) {
            response.sendError(405);
            return;
        }
        try {
            int id = UserView.positive(UserView.parameter(request, "roomId"));
            favorites.toggle(UserView.actor(request), id);
            WebUtil.seeOther(request, response, returnPath(request, id));
        } catch (IllegalArgumentException error) {
            response.sendError(400);
        } catch (UserRoomException error) {
            response.sendError(error.getStatus());
        } catch (SQLException error) {
            WebUtil.databaseError(response, error);
        }
    }

    private String returnPath(HttpServletRequest request, int id) {
        try {
            return switch (UserView.parameter(request, "returnTo")) {
                case "home" -> "/home";
                case "detail" -> "/room?id=" + id;
                case "search" -> searchPath(request);
                default -> FAVORITES;
            };
        } catch (IllegalArgumentException error) {
            return FAVORITES;
        }
    }

    private String searchPath(HttpServletRequest request) {
        var filter = PublicRoomQuery.readFilters(request);
        var query = new StringJoiner("&", "/rooms?", "");
        add(query, "keyword", filter.getKeyword());
        add(query, "areaId", filter.getAreaId());
        add(query, "minPrice", filter.getMinPrice());
        add(query, "maxPrice", filter.getMaxPrice());
        add(query, "minArea", filter.getMinArea());
        add(query, "maxArea", filter.getMaxArea());
        for (int amenity : filter.getAmenityIds()) {
            add(query, "amenityId", amenity);
        }
        add(query, "sort", filter.getSort());
        add(query, "page", filter.getPage());
        if (filter.isIncludeRented()) {
            add(query, "includeRented", true);
        }
        return query.toString();
    }

    private static void add(StringJoiner query, String field, Object value) {
        if (value != null && !value.toString().isEmpty()) {
            query.add(field + "=" + URLEncoder.encode(value.toString(), StandardCharsets.UTF_8));
        }
    }
}
