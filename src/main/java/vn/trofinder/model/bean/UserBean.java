package vn.trofinder.model.bean;

import java.io.Serializable;
import java.time.LocalDateTime;

public final class UserBean implements Serializable {
    private static final long serialVersionUID = 1L;

    public enum Role { USER, ADMIN }
    public enum Status { ACTIVE, LOCKED }

    private final int id;
    private final String fullName;
    private final String email;
    private final String phone;
    private final Role role;
    private final Status status;
    private final LocalDateTime createdAt;

    public UserBean(int id, String fullName, String email, String phone, Role role,
                    Status status, LocalDateTime createdAt) {
        this.id = id;
        this.fullName = fullName;
        this.email = email;
        this.phone = phone;
        this.role = role;
        this.status = status;
        this.createdAt = createdAt;
    }

    public int getId() { return id; }
    public String getFullName() { return fullName; }
    public String getEmail() { return email; }
    public String getPhone() { return phone; }
    public Role getRole() { return role; }
    public Status getStatus() { return status; }
    public LocalDateTime getCreatedAt() { return createdAt; }
}
