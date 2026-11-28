package vn.trofinder.model.bo.publicroom;

import org.junit.jupiter.api.Test;

import static org.junit.jupiter.api.Assertions.assertEquals;
import static org.junit.jupiter.api.Assertions.assertNull;

class ContactPhoneTest {
    @Test
    void masksStoredNumberAndCommonVietnameseVariantsOnly() {
        var phone = new ContactPhone("0900 000 041");

        assertEquals("090****", phone.display(false));
        assertEquals("0900000041", phone.display(true));
        assertEquals("090****, 090****, 090****, 090****; mã 09000000419",
                phone.redact("0900 000 041, +84 900-000-041, 0900.000.041, 0084 (900) 000 041; mã 09000000419"));
        assertEquals("849****", new ContactPhone("+84 900 000 041").redact("0900-000-041"));
    }

    @Test
    void rejectsInvalidPhoneAndDoesNotExposeItsLiteralValue() {
        var phone = new ContactPhone("demo-number");

        assertNull(phone.display(false));
        assertNull(phone.display(true));
        assertEquals("Liên hệ ****", phone.redact("Liên hệ demo-number"));
    }
}
