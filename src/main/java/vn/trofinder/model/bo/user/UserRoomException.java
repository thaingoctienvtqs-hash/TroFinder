package vn.trofinder.model.bo.user;

import java.util.Map;

/** Safe errors that can be rendered by a controller. */
public final class UserRoomException extends Exception {
    private final int status;
    private final Map<String, String> fieldErrors;

    public UserRoomException(int status) {
        this(status, Map.of());
    }

    public UserRoomException(String field, String message) {
        this(400, Map.of(field, message));
    }

    public UserRoomException(Map<String, String> fieldErrors) {
        this(400, fieldErrors);
    }

    private UserRoomException(int status, Map<String, String> fieldErrors) {
        this.status = status;
        this.fieldErrors = Map.copyOf(fieldErrors);
    }

    public int getStatus() {
        return status;
    }

    public Map<String, String> getFieldErrors() {
        return fieldErrors;
    }
}
