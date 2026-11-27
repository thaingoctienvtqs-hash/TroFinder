package vn.trofinder.model.bo.auth;

import org.junit.jupiter.api.Test;

import java.sql.SQLException;
import java.util.Set;

import static org.junit.jupiter.api.Assertions.*;

class AuthBOTest {
    private final AuthBO auth = new AuthBO();

    @Test
    void reportsFormErrorsBeforeAccessingTheDatabase() throws SQLException {
        var errors = auth.register(" ", "invalid-email", "short", "short", "not a phone");
        assertEquals(Set.of("fullName", "email", "password", "phone"), errors.keySet());
    }

    @Test
    void validatesConfirmationAndDisallowsBlankPasswords() throws SQLException {
        assertTrue(auth.register("Nguyễn Văn A", "user@example.test",
                "some demo password", "different", "").containsKey("confirmation"));
        assertTrue(auth.register("Nguyễn Văn A", "user@example.test",
                "            ", "            ", "").containsKey("password"));
    }
}
