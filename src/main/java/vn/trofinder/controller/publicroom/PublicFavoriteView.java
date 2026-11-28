package vn.trofinder.controller.publicroom;

import jakarta.servlet.http.HttpServletRequest;
import vn.trofinder.model.bean.UserBean;
import vn.trofinder.model.bo.user.FavoriteBO;
import vn.trofinder.util.CsrfUtil;
import vn.trofinder.util.WebUtil;

import java.sql.SQLException;
import java.util.List;
import java.util.Set;

final class PublicFavoriteView {
    private static final FavoriteBO FAVORITES = new FavoriteBO();

    private PublicFavoriteView() { }

    static void prepare(HttpServletRequest request, List<Integer> roomIds) throws SQLException {
        var actor = (UserBean) request.getAttribute(WebUtil.LOGGED_USER);
        if (roomIds.isEmpty() || actor == null || actor.getRole() != UserBean.Role.USER
                || actor.getStatus() != UserBean.Status.ACTIVE) {
            request.setAttribute("favoriteRoomIds", Set.of());
            return;
        }
        request.setAttribute("favoriteRoomIds", FAVORITES.findSavedRoomIds(actor.getId(), roomIds));

        // Enable this context parameter in the same change that adds the public forms.
        if (Boolean.parseBoolean(request.getServletContext().getInitParameter("publicFavoriteForms"))) {
            var session = request.getSession(false);
            if (session != null) {
                request.setAttribute(CsrfUtil.TOKEN, CsrfUtil.ensureToken(session));
            }
        }
    }
}
