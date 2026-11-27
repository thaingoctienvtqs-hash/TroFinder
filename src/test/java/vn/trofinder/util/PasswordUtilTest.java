package vn.trofinder.util;

import org.junit.jupiter.api.Test;

import static org.junit.jupiter.api.Assertions.*;

class PasswordUtilTest {
    @Test
    void hashesWithDifferentSaltsAndVerifiesUnicodePasswords() {
        char[] password = "Mật khẩu thử nghiệm 🌿".toCharArray();
        String first = PasswordUtil.hash(password);
        String second = PasswordUtil.hash(password);

        assertNotEquals(first, second);
        assertTrue(PasswordUtil.verify(password, first));
        assertTrue(PasswordUtil.verify(password, second));
        assertFalse(PasswordUtil.verify("wrong password".toCharArray(), first));
    }

    @Test
    void rejectsMalformedAndUnexpectedFormats() {
        assertFalse(PasswordUtil.verify(new char[0], null));
        assertFalse(PasswordUtil.verify(new char[0], "legacy-format"));
        assertFalse(PasswordUtil.verify(new char[0], "pbkdf2-sha256$600000$!$!"));
        assertFalse(PasswordUtil.verify(new char[0], "pbkdf2-sha256$2147483647$AA==$AA=="));
    }
}
