package vn.trofinder.model.bo.auth;

import vn.trofinder.model.bean.UserBean;
import vn.trofinder.model.dao.auth.AuthDAO;
import vn.trofinder.util.PasswordUtil;

import java.sql.SQLException;
import java.util.Arrays;
import java.util.LinkedHashMap;
import java.util.Locale;
import java.util.Map;
import java.util.Optional;
import java.util.regex.Pattern;

public final class AuthBO {
    private static final Pattern EMAIL = Pattern.compile(
            "[a-z0-9_+%-]+(?:\\.[a-z0-9_+%-]+)*@(?:[a-z0-9](?:[a-z0-9-]{0,61}[a-z0-9])?\\.)+[a-z]{2,63}");
    private static final Pattern PHONE = Pattern.compile("[+]?[0-9]{8,15}");
    private static final int MIN_PASSWORD_LENGTH = 12;
    private static final int MAX_PASSWORD_LENGTH = 128;
    private static final String DUMMY_HASH = PasswordUtil.hash(new char[0]);

    private final AuthDAO dao = new AuthDAO();

    public Map<String, String> register(String fullName, String email, String password,
                                        String confirmation, String phone) throws SQLException {
        Map<String, String> errors = new LinkedHashMap<>();
        fullName = clean(fullName);
        email = clean(email).toLowerCase(Locale.ROOT);
        phone = clean(phone);

        if (fullName.isEmpty() || fullName.length() > 100) {
            errors.put("fullName", "Họ tên phải có từ 1 đến 100 ký tự.");
        }
        if (!validEmail(email)) {
            errors.put("email", "Email không hợp lệ.");
        }
        if (password == null || password.isBlank()
                || password.length() < MIN_PASSWORD_LENGTH || password.length() > MAX_PASSWORD_LENGTH) {
            errors.put("password", "Mật khẩu phải có từ 12 đến 128 ký tự.");
        } else if (!password.equals(confirmation)) {
            errors.put("confirmation", "Mật khẩu xác nhận không khớp.");
        }
        if (!phone.isEmpty() && !PHONE.matcher(phone).matches()) {
            errors.put("phone", "Số điện thoại phải có từ 8 đến 15 chữ số.");
        }

        if (errors.isEmpty()) {
            char[] secret = password.toCharArray();
            try {
                if (!dao.insertUser(fullName, email, PasswordUtil.hash(secret), phone.isEmpty() ? null : phone)) {
                    errors.put("email", "Email đã được đăng ký.");
                }
            } finally {
                Arrays.fill(secret, '\0');
            }
        }
        return errors;
    }

    public Optional<UserBean> login(String email, String password) throws SQLException {
        email = clean(email).toLowerCase(Locale.ROOT);
        if (!validEmail(email) || password == null || password.isEmpty() || password.length() > MAX_PASSWORD_LENGTH) {
            return Optional.empty();
        }
        Optional<AuthDAO.Credentials> credentials = dao.findByEmail(email);
        char[] secret = password.toCharArray();
        try {
            String hash = credentials.map(AuthDAO.Credentials::passwordHash).orElse(DUMMY_HASH);
            if (!PasswordUtil.verify(secret, hash)) {
                return Optional.empty();
            }
            return credentials.map(AuthDAO.Credentials::user).filter(user -> user.getStatus() == UserBean.Status.ACTIVE);
        } finally {
            Arrays.fill(secret, '\0');
        }
    }

    public Optional<UserBean> findActiveUser(int id) throws SQLException {
        return dao.findById(id).filter(user -> user.getStatus() == UserBean.Status.ACTIVE);
    }

    private static boolean validEmail(String email) {
        int separator = email.indexOf('@');
        return email.length() <= 254 && separator > 0 && separator <= 64 && EMAIL.matcher(email).matches();
    }

    private static String clean(String value) {
        return value == null ? "" : value.strip();
    }
}
