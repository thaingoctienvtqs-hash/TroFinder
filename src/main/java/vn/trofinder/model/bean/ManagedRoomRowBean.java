package vn.trofinder.model.bean;

import java.math.BigDecimal;
import java.time.LocalDateTime;

/** Fields for authenticated owner and administration views. */
public final class ManagedRoomRowBean {
    private int id;
    private int ownerId;
    private String ownerName;
    private int areaId;
    private String areaName;
    private String title;
    private String address;
    private String description;
    private int price;
    private BigDecimal areaM2;
    private RoomBean.ApprovalStatus approvalStatus;
    private String rejectReason;
    private RoomBean.Availability availability;
    private int contentRevision;
    private Integer coverImageId;
    private LocalDateTime updatedAt;

    public int getId() {
        return id;
    }

    public void setId(int id) {
        this.id = id;
    }

    public int getOwnerId() {
        return ownerId;
    }

    public void setOwnerId(int ownerId) {
        this.ownerId = ownerId;
    }

    public String getOwnerName() {
        return ownerName;
    }

    public void setOwnerName(String ownerName) {
        this.ownerName = ownerName;
    }

    public int getAreaId() {
        return areaId;
    }

    public void setAreaId(int areaId) {
        this.areaId = areaId;
    }

    public String getAreaName() {
        return areaName;
    }

    public void setAreaName(String areaName) {
        this.areaName = areaName;
    }

    public String getTitle() {
        return title;
    }

    public void setTitle(String title) {
        this.title = title;
    }

    public String getAddress() {
        return address;
    }

    public void setAddress(String address) {
        this.address = address;
    }

    public String getDescription() {
        return description;
    }

    public void setDescription(String description) {
        this.description = description;
    }

    public int getPrice() {
        return price;
    }

    public void setPrice(int price) {
        this.price = price;
    }

    public BigDecimal getAreaM2() {
        return areaM2;
    }

    public void setAreaM2(BigDecimal areaM2) {
        this.areaM2 = areaM2;
    }

    public RoomBean.ApprovalStatus getApprovalStatus() {
        return approvalStatus;
    }

    public void setApprovalStatus(RoomBean.ApprovalStatus approvalStatus) {
        this.approvalStatus = approvalStatus;
    }

    public String getRejectReason() {
        return rejectReason;
    }

    public void setRejectReason(String rejectReason) {
        this.rejectReason = rejectReason;
    }

    public RoomBean.Availability getAvailability() {
        return availability;
    }

    public void setAvailability(RoomBean.Availability availability) {
        this.availability = availability;
    }

    public int getContentRevision() {
        return contentRevision;
    }

    public void setContentRevision(int contentRevision) {
        this.contentRevision = contentRevision;
    }

    public Integer getCoverImageId() {
        return coverImageId;
    }

    public void setCoverImageId(Integer coverImageId) {
        this.coverImageId = coverImageId;
    }

    public LocalDateTime getUpdatedAt() {
        return updatedAt;
    }

    public void setUpdatedAt(LocalDateTime updatedAt) {
        this.updatedAt = updatedAt;
    }
}
