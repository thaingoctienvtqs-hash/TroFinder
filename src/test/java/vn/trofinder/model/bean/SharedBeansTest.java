package vn.trofinder.model.bean;

import org.junit.jupiter.api.Test;

import java.beans.Introspector;
import java.util.ArrayList;
import java.util.Arrays;
import java.util.List;

import static org.junit.jupiter.api.Assertions.*;

class SharedBeansTest {
    @Test
    void sharedBeansExposePropertiesForJspAndControllers() throws Exception {
        assertProperty(RoomBean.class, "areaM2", "getAreaM2", "setAreaM2");
        assertProperty(RoomBean.class, "contentRevision", "getContentRevision", "setContentRevision");
        assertProperty(RoomImageBean.class, "cover", "isCover", "setCover");
        assertProperty(RoomFilterBean.class, "includeRented", "isIncludeRented", "setIncludeRented");
        assertProperty(AmenityBean.class, "name", "getName", "setName");
        assertProperty(AreaBean.class, "id", "getId", "setId");

        RoomFilterBean filter = new RoomFilterBean();
        assertEquals("newest", filter.getSort());
        assertEquals(1, filter.getPage());
        assertArrayEquals(new int[0], filter.getAmenityIds());
        assertFalse(filter.isIncludeRented());
    }

    @Test
    void pageResultPreservesTotalsAndKeepsAStableList() {
        RoomBean room = new RoomBean();
        List<RoomBean> source = new ArrayList<>();
        source.add(room);
        PageResult<RoomBean> result = new PageResult<>(source, 2, 9, 12);
        source.clear();

        assertEquals(List.of(room), result.getItems());
        assertEquals(2, result.getPageNo());
        assertEquals(9, result.getPageSize());
        assertEquals(12, result.getTotal());
        assertThrows(UnsupportedOperationException.class, () -> result.getItems().clear());
        assertThrows(IllegalArgumentException.class, () -> new PageResult<>(List.of(), 0, 9, 12));
    }

    private static void assertProperty(Class<?> type, String property, String getter, String setter) throws Exception {
        var descriptor = Arrays.stream(Introspector.getBeanInfo(type).getPropertyDescriptors())
                .filter(candidate -> property.equals(candidate.getName()))
                .findFirst().orElseThrow();
        assertEquals(getter, descriptor.getReadMethod().getName());
        assertEquals(setter, descriptor.getWriteMethod().getName());
    }
}
