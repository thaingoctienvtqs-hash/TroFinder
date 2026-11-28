package vn.trofinder.model.bean;

import java.util.Collections;
import java.util.LinkedHashMap;
import java.util.Map;

public final class AdminStatsBean {
    private final long userCount;
    private final long activeUserCount;
    private final long lockedUserCount;
    private final long pendingRoomCount;
    private final long approvedRoomCount;
    private final long areaCount;
    private final long amenityCount;
    private final Map<String, Long> roomsByArea;
    private final Map<String, Long> roomsByMonth;

    public AdminStatsBean(long userCount, long activeUserCount, long lockedUserCount, long pendingRoomCount,
                          long approvedRoomCount, long areaCount, long amenityCount,
                          Map<String, Long> roomsByArea, Map<String, Long> roomsByMonth) {
        this.userCount = userCount;
        this.activeUserCount = activeUserCount;
        this.lockedUserCount = lockedUserCount;
        this.pendingRoomCount = pendingRoomCount;
        this.approvedRoomCount = approvedRoomCount;
        this.areaCount = areaCount;
        this.amenityCount = amenityCount;
        this.roomsByArea = Collections.unmodifiableMap(new LinkedHashMap<>(roomsByArea));
        this.roomsByMonth = Collections.unmodifiableMap(new LinkedHashMap<>(roomsByMonth));
    }

    public long getUserCount() { return userCount; }
    public long getActiveUserCount() { return activeUserCount; }
    public long getLockedUserCount() { return lockedUserCount; }
    public long getPendingRoomCount() { return pendingRoomCount; }
    public long getApprovedRoomCount() { return approvedRoomCount; }
    public long getAreaCount() { return areaCount; }
    public long getAmenityCount() { return amenityCount; }
    public Map<String, Long> getRoomsByArea() { return roomsByArea; }
    public Map<String, Long> getRoomsByMonth() { return roomsByMonth; }
}
