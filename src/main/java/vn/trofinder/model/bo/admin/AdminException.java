package vn.trofinder.model.bo.admin;

public final class AdminException extends Exception {
    private final int status;
    private final String field;

    public AdminException(int status) {
        this(status, null, null);
    }

    public AdminException(int status, String field, String message) {
        super(message);
        this.status = status;
        this.field = field;
    }

    public int getStatus() { return status; }
    public String getField() { return field; }
}
