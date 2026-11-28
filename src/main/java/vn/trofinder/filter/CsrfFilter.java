package vn.trofinder.filter;

import jakarta.servlet.Filter;
import jakarta.servlet.FilterChain;
import jakarta.servlet.ServletException;
import jakarta.servlet.ServletRequest;
import jakarta.servlet.ServletResponse;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.Part;
import vn.trofinder.util.CsrfUtil;

import java.io.IOException;
import java.nio.charset.StandardCharsets;
import java.util.Collection;
import java.util.List;
import java.util.Locale;
import java.util.logging.Logger;

public final class CsrfFilter implements Filter {
    private static final Logger LOG = Logger.getLogger(CsrfFilter.class.getName());
    private static final String MULTIPART = CsrfFilter.class.getName() + ".parts";

    public record VerifiedParts(List<Part> parts) { }

    public static VerifiedParts verifiedParts(HttpServletRequest request) {
        return (VerifiedParts) request.getAttribute(MULTIPART);
    }

    @Override
    public void doFilter(ServletRequest req, ServletResponse res, FilterChain chain)
            throws IOException, ServletException {
        HttpServletRequest request = (HttpServletRequest) req;
        HttpServletResponse response = (HttpServletResponse) res;
        String type = request.getContentType();
        String mediaType = type == null ? "" : type.split(";", 2)[0].strip().toLowerCase(Locale.ROOT);
        if ("multipart/form-data".equals(mediaType)) {
            multipart(request, response, chain);
            return;
        }
        switch (request.getMethod()) {
            case "GET", "HEAD", "OPTIONS", "TRACE" -> chain.doFilter(request, response);
            default -> {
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

    private void multipart(HttpServletRequest request, HttpServletResponse response, FilterChain chain)
            throws IOException, ServletException {
        String path = request.getServletPath();
        if (!"POST".equals(request.getMethod()) || request.getQueryString() != null
                || (!"/user/rooms/create".equals(path) && !"/user/rooms/edit".equals(path))) {
            response.sendError(403);
            return;
        }
        Collection<Part> parts;
        try {
            parts = request.getParts();
        } catch (IllegalStateException tooLarge) {
            response.sendError(413);
            return;
        } catch (IOException | ServletException malformed) {
            response.sendError(400);
            return;
        }
        try {
            var tokens = parts.stream().filter(part -> CsrfUtil.TOKEN.equals(part.getName())).toList();
            if (tokens.size() != 1 || !validPart(request, tokens.get(0))) {
                response.sendError(403);
                return;
            }
            request.setAttribute(MULTIPART, new VerifiedParts(List.copyOf(parts)));
            chain.doFilter(request, response);
        } finally {
            request.removeAttribute(MULTIPART);
            for (Part part : parts) {
                try {
                    part.delete();
                } catch (IOException | RuntimeException error) {
                    LOG.warning("A temporary multipart part could not be removed.");
                }
            }
        }
    }

    private boolean validPart(HttpServletRequest request, Part part) throws IOException {
        if (part.getSubmittedFileName() != null || part.getSize() != 43) {
            return false;
        }
        try (var input = part.getInputStream()) {
            byte[] bytes = input.readNBytes(44);
            String token = new String(bytes, StandardCharsets.US_ASCII);
            return token.matches("[A-Za-z0-9_-]{43}") && CsrfUtil.isValid(request.getSession(false), token);
        }
    }
}
