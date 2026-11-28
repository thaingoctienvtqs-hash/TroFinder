package vn.trofinder.controller.publicroom;

import jakarta.servlet.http.HttpServletRequest;
import vn.trofinder.model.bean.RoomFilterBean;

import java.math.BigDecimal;
import java.util.Arrays;
import java.util.Set;

public final class PublicRoomQuery {
    private static final Set<String> SORTS = Set.of("newest", "price_asc", "price_desc", "area_desc");

    private PublicRoomQuery() {
    }

    public static RoomFilterBean readFilters(HttpServletRequest request) {
        var filter = new RoomFilterBean();
        String keyword = single(request, "keyword");
        if (keyword != null && keyword.length() > 255) {
            throw new IllegalArgumentException("keyword");
        }
        filter.setKeyword(keyword == null ? null : keyword.strip());
        String areaId = single(request, "areaId");
        filter.setAreaId(areaId == null || areaId.isEmpty() ? null : positiveId(areaId));
        filter.setMinPrice(price(single(request, "minPrice")));
        filter.setMaxPrice(price(single(request, "maxPrice")));
        filter.setMinArea(area(single(request, "minArea")));
        filter.setMaxArea(area(single(request, "maxArea")));
        validateRange(filter.getMinPrice(), filter.getMaxPrice());
        validateRange(filter.getMinArea(), filter.getMaxArea());
        String[] amenities = request.getParameterValues("amenityId");
        if (amenities != null) {
            filter.setAmenityIds(Arrays.stream(amenities).mapToInt(PublicRoomQuery::positiveId).distinct().toArray());
        }

        String sort = single(request, "sort");
        if (sort != null) {
            if (!SORTS.contains(sort)) {
                throw new IllegalArgumentException("sort");
            }
            filter.setSort(sort);
        }
        String page = single(request, "page");
        if (page != null) {
            filter.setPage(positiveId(page));
        }
        String includeRented = single(request, "includeRented");
        if (includeRented != null && !includeRented.equals("true") && !includeRented.equals("false")) {
            throw new IllegalArgumentException("includeRented");
        }
        filter.setIncludeRented("true".equals(includeRented));
        return filter;
    }

    static int roomId(HttpServletRequest request) {
        return positiveId(single(request, "id"));
    }

    private static String single(HttpServletRequest request, String name) {
        String[] values = request.getParameterValues(name);
        if (values == null) {
            return null;
        }
        if (values.length != 1) {
            throw new IllegalArgumentException(name);
        }
        return values[0].strip();
    }

    private static int positiveId(String value) {
        if (value == null || !value.matches("[0-9]{1,10}")) {
            throw new IllegalArgumentException("id");
        }
        int id = Integer.parseInt(value);
        if (id <= 0) {
            throw new IllegalArgumentException("id");
        }
        return id;
    }

    private static Integer price(String value) {
        if (value == null || value.isEmpty()) {
            return null;
        }
        if (!value.matches("[0-9]{1,10}")) {
            throw new IllegalArgumentException("price");
        }
        return Integer.valueOf(value);
    }

    private static BigDecimal area(String value) {
        if (value == null || value.isEmpty()) {
            return null;
        }
        if (!value.matches("[0-9]{1,4}(\\.[0-9])?")) {
            throw new IllegalArgumentException("area");
        }
        return new BigDecimal(value);
    }

    private static <T extends Comparable<T>> void validateRange(T min, T max) {
        if (min != null && max != null && min.compareTo(max) > 0) {
            throw new IllegalArgumentException("range");
        }
    }
}
