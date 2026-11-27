package vn.trofinder.model.bean;

import java.math.BigDecimal;

public final class RoomFilterBean {
    private String keyword;
    private Integer areaId;
    private Integer minPrice;
    private Integer maxPrice;
    private BigDecimal minArea;
    private BigDecimal maxArea;
    private int[] amenityIds = new int[0];
    private String sort = "newest";
    private int page = 1;
    private boolean includeRented;

    public String getKeyword() {
        return keyword;
    }

    public void setKeyword(String keyword) {
        this.keyword = keyword;
    }

    public Integer getAreaId() {
        return areaId;
    }

    public void setAreaId(Integer areaId) {
        this.areaId = areaId;
    }

    public Integer getMinPrice() {
        return minPrice;
    }

    public void setMinPrice(Integer minPrice) {
        this.minPrice = minPrice;
    }

    public Integer getMaxPrice() {
        return maxPrice;
    }

    public void setMaxPrice(Integer maxPrice) {
        this.maxPrice = maxPrice;
    }

    public BigDecimal getMinArea() {
        return minArea;
    }

    public void setMinArea(BigDecimal minArea) {
        this.minArea = minArea;
    }

    public BigDecimal getMaxArea() {
        return maxArea;
    }

    public void setMaxArea(BigDecimal maxArea) {
        this.maxArea = maxArea;
    }

    public int[] getAmenityIds() {
        return amenityIds;
    }

    public void setAmenityIds(int[] amenityIds) {
        this.amenityIds = amenityIds;
    }

    public String getSort() {
        return sort;
    }

    public void setSort(String sort) {
        this.sort = sort;
    }

    public int getPage() {
        return page;
    }

    public void setPage(int page) {
        this.page = page;
    }

    public boolean isIncludeRented() {
        return includeRented;
    }

    public void setIncludeRented(boolean includeRented) {
        this.includeRented = includeRented;
    }
}
