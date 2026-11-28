package vn.trofinder.model.bean;

import java.math.BigDecimal;
import java.time.LocalDateTime;
import java.util.List;

/** Public listing projection. Contact numbers and storage paths are deliberately absent. */
public final class RoomCardBean {
    private final int id;
    private final String title;
    private final int price;
    private final BigDecimal areaM2;
    private final String areaName;
    private final String address;
    private final String descriptionPreview;
    private final RoomBean.Availability availability;
    private final LocalDateTime createdAt;
    private final LocalDateTime updatedAt;
    private final Integer coverImageId;
    private final int imageCount;
    private final List<AmenityBean> amenities;

    public RoomCardBean(int id, String title, int price, BigDecimal areaM2, String areaName,
                        String address, String descriptionPreview, RoomBean.Availability availability,
                        LocalDateTime createdAt, LocalDateTime updatedAt, Integer coverImageId,
                        int imageCount, List<AmenityBean> amenities) {
        this.id = id;
        this.title = title;
        this.price = price;
        this.areaM2 = areaM2;
        this.areaName = areaName;
        this.address = address;
        this.descriptionPreview = descriptionPreview;
        this.availability = availability;
        this.createdAt = createdAt;
        this.updatedAt = updatedAt;
        this.coverImageId = coverImageId;
        this.imageCount = imageCount;
        this.amenities = List.copyOf(amenities);
    }

    public int getId() {
        return id;
    }

    public String getTitle() {
        return title;
    }

    public int getPrice() {
        return price;
    }

    public BigDecimal getAreaM2() {
        return areaM2;
    }

    public String getAreaName() {
        return areaName;
    }

    public String getAddress() {
        return address;
    }

    public String getDescriptionPreview() {
        return descriptionPreview;
    }

    public RoomBean.Availability getAvailability() {
        return availability;
    }

    public LocalDateTime getCreatedAt() {
        return createdAt;
    }

    public LocalDateTime getUpdatedAt() {
        return updatedAt;
    }

    public Integer getCoverImageId() {
        return coverImageId;
    }

    public int getImageCount() {
        return imageCount;
    }

    public List<AmenityBean> getAmenities() {
        return amenities;
    }
}
