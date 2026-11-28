package vn.trofinder.model.bo.user;

import vn.trofinder.model.bean.UserBean;
import vn.trofinder.model.bo.auth.AuthBO;
import vn.trofinder.model.dao.user.ProfileDAO;
import vn.trofinder.util.DBUtil;
import vn.trofinder.util.PasswordUtil;

import java.sql.SQLException;
import java.util.Arrays;
import java.util.LinkedHashMap;
import java.util.Map;

public final class ProfileBO {
    private final ProfileDAO dao = new ProfileDAO();

    public UserBean update(UserBean actor, String fullName, String phone, String currentPassword,
                           String newPassword, String confirmation) throws SQLException, UserRoomException {
        if (actor == null || actor.getRole() != UserBean.Role.USER || actor.getStatus() != UserBean.Status.ACTIVE) {
            throw new UserRoomException(403);
        }
        String name = fullName.strip();
        String number = phone.strip();
        Map<String, String> errors = new LinkedHashMap<>();
        if (name.isEmpty() || name.length() > 100) {
            errors.put("fullName", "Họ tên phải có từ 1 đến 100 ký tự.");
        }
        if (!number.isEmpty() && !number.matches("[+]?[0-9]{8,15}")) {
            errors.put("phone", "Số điện thoại phải có từ 8 đến 15 chữ số.");
        }
        boolean changePassword = !currentPassword.isEmpty() || !newPassword.isEmpty() || !confirmation.isEmpty();
        if (changePassword) {
            if (currentPassword.isEmpty() || currentPassword.length() > 128) {
                errors.put("currentPassword", "Nhập mật khẩu hiện tại.");
            }
            if (newPassword.isBlank() || newPassword.length() < 12 || newPassword.length() > 128) {
                errors.put("newPassword", "Mật khẩu mới phải có từ 12 đến 128 ký tự.");
            } else if (!newPassword.equals(confirmation)) {
                errors.put("confirmation", "Mật khẩu xác nhận không khớp.");
            }
        }
        if (!errors.isEmpty()) {
            throw new UserRoomException(errors);
        }
        try (var db = DBUtil.getConnection()) {
            db.setAutoCommit(false);
            String hash = dao.lockPasswordHash(db, actor.getId());
            if (hash == null) {
                throw new UserRoomException(403);
            }
            String newHash = changePassword ? changeHash(hash, currentPassword, newPassword) : null;
            dao.update(db, actor.getId(), name, number.isEmpty() ? null : number, newHash);
            db.commit();
        }
        return new AuthBO().findActiveUser(actor.getId()).orElseThrow(() -> new UserRoomException(403));
    }

    private static String changeHash(String hash, String currentPassword, String newPassword) throws UserRoomException {
        char[] current = currentPassword.toCharArray();
        char[] next = newPassword.toCharArray();
        try {
            if (!PasswordUtil.verify(current, hash)) {
                throw new UserRoomException("currentPassword", "Mật khẩu hiện tại không đúng.");
            }
            return PasswordUtil.hash(next);
        } finally {
            Arrays.fill(current, '\0');
            Arrays.fill(next, '\0');
        }
    }
}
