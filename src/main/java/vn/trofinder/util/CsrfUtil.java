package vn.trofinder.util;

import jakarta.servlet.http.HttpSession;

import java.nio.charset.StandardCharsets;
import java.security.MessageDigest;
import java.security.SecureRandom;
import java.util.Base64;

public final class CsrfUtil {
    public static final String TOKEN = "csrfToken";
    private static final SecureRandom RANDOM = new SecureRandom();

    private CsrfUtil() { }

    public static String ensureToken(HttpSession session) {
        synchronized (session) {
            String token = (String) session.getAttribute(TOKEN);
            if (token == null) {
                byte[] random = new byte[32];
                RANDOM.nextBytes(random);
                token = Base64.getUrlEncoder().withoutPadding().encodeToString(random);
                session.setAttribute(TOKEN, token);
            }
            return token;
        }
    }

    public static boolean isValid(HttpSession session, String candidate) {
        if (session == null || candidate == null || candidate.length() != 43) {
            return false;
        }
        String expected = (String) session.getAttribute(TOKEN);
        return expected != null && MessageDigest.isEqual(expected.getBytes(StandardCharsets.UTF_8),
                candidate.getBytes(StandardCharsets.UTF_8));
    }
}
