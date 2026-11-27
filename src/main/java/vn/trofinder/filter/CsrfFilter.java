package vn.trofinder.filter;

import jakarta.servlet.Filter;
import jakarta.servlet.FilterChain;
import jakarta.servlet.ServletException;
import jakarta.servlet.ServletRequest;
import jakarta.servlet.ServletResponse;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import vn.trofinder.util.CsrfUtil;

import java.io.IOException;
import java.util.Locale;

public final class CsrfFilter implements Filter {
    @Override
    public void doFilter(ServletRequest req, ServletResponse res, FilterChain chain)
            throws IOException, ServletException {
        HttpServletRequest request = (HttpServletRequest) req;
        HttpServletResponse response = (HttpServletResponse) res;
        switch (request.getMethod()) {
            case "GET", "HEAD", "OPTIONS", "TRACE" -> chain.doFilter(request, response);
            default -> {
                String type = request.getContentType();
                String mediaType = type == null ? "" : type.split(";", 2)[0].strip().toLowerCase(Locale.ROOT);
                // Multipart stays disabled until an upload route has a bounded parser and body-token validation.
                if (!"application/x-www-form-urlencoded".equals(mediaType) || request.getQueryString() != null) {
                    response.sendError(HttpServletResponse.SC_FORBIDDEN);
                    return;
                }
                String[] tokens = request.getParameterValues(CsrfUtil.TOKEN);
                if (tokens == null || tokens.length != 1
                        || !CsrfUtil.isValid(request.getSession(false), tokens[0])) {
                    response.sendError(HttpServletResponse.SC_FORBIDDEN);
                    return;
                }
                chain.doFilter(request, response);
            }
        }
    }
}
