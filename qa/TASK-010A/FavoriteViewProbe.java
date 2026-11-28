package vn.trofinder.qa;

import jakarta.servlet.DispatcherType;
import jakarta.servlet.Filter;
import jakarta.servlet.FilterChain;
import jakarta.servlet.ServletException;
import jakarta.servlet.ServletRequest;
import jakarta.servlet.ServletResponse;
import jakarta.servlet.annotation.WebFilter;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import vn.trofinder.util.CsrfUtil;

import java.io.IOException;
import java.util.Set;
import java.util.stream.Collectors;

// Installed only in the disposable test WAR copy. Never expose the token value.
@WebFilter(urlPatterns = {"/WEB-INF/views/public/home.jsp", "/WEB-INF/views/public/rooms.jsp",
        "/WEB-INF/views/public/room-detail.jsp"}, dispatcherTypes = DispatcherType.FORWARD)
public final class FavoriteViewProbe implements Filter {
    @Override
    public void doFilter(ServletRequest request, ServletResponse response, FilterChain chain)
            throws IOException, ServletException {
        var http = (HttpServletRequest) request;
        var reply = (HttpServletResponse) response;
        var session = http.getSession(false);
        Object favoriteIds = request.getAttribute("favoriteRoomIds");
        if (favoriteIds instanceof Set<?> ids && ids.stream().allMatch(Integer.class::isInstance)) {
            reply.setHeader("X-QA-Favorite-Ids", ids.isEmpty() ? "none"
                    : ids.stream().map(Object::toString).sorted().collect(Collectors.joining(",")));
        } else {
            reply.setHeader("X-QA-Favorite-Ids", "invalid");
        }
        var token = request.getAttribute(CsrfUtil.TOKEN);
        reply.setHeader("X-QA-Favorite-Csrf", token == null ? "absent"
                : CsrfUtil.isValid(session, (String) token) ? "valid" : "invalid");
        reply.setHeader("X-QA-Has-Session", Boolean.toString(session != null));
        chain.doFilter(request, response);
    }
}
