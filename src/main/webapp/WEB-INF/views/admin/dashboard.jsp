<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" session="false" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<c:set var="adminTitle" value="Tổng quan quản trị"/>
<%@ include file="layout-start.jspf" %>
<section class="tf-card tf-stack-sm" aria-labelledby="stats-heading">
    <h3 id="stats-heading">Số liệu hiện tại</h3>
    <dl class="tf-kv-grid">
        <div><dt>Người dùng</dt><dd data-tf-stat="userCount">${stats.userCount}</dd></div>
        <div><dt>Đang hoạt động</dt><dd data-tf-stat="activeUserCount">${stats.activeUserCount}</dd></div>
        <div><dt>Đã khóa</dt><dd data-tf-stat="lockedUserCount">${stats.lockedUserCount}</dd></div>
        <div><dt>Tin chờ duyệt</dt><dd data-tf-stat="pendingRoomCount">${stats.pendingRoomCount}</dd></div>
        <div><dt>Tin đã duyệt</dt><dd data-tf-stat="approvedRoomCount">${stats.approvedRoomCount}</dd></div>
        <div><dt>Khu vực</dt><dd data-tf-stat="areaCount">${stats.areaCount}</dd></div>
        <div><dt>Tiện nghi</dt><dd data-tf-stat="amenityCount">${stats.amenityCount}</dd></div>
    </dl>
</section>
<section class="tf-card tf-stack-sm" aria-labelledby="areas-heading">
    <h3 id="areas-heading">Tin theo khu vực</h3>
    <c:set var="areaMax" value="1"/>
    <c:forEach var="entry" items="${stats.roomsByArea}">
        <c:if test="${entry.value > areaMax}"><c:set var="areaMax" value="${entry.value}"/></c:if>
    </c:forEach>
    <c:if test="${empty stats.roomsByArea}"><p>Chưa có khu vực.</p></c:if>
    <ul>
        <c:forEach var="entry" items="${stats.roomsByArea}">
            <li data-tf-stat-area="<c:out value='${entry.key}'/>" data-tf-stat-count="${entry.value}">
                <c:out value="${entry.key}"/> · ${entry.value}
                <meter aria-hidden="true" min="0" max="${areaMax}" value="${entry.value}"></meter>
            </li>
        </c:forEach>
    </ul>
</section>
<section class="tf-card tf-stack-sm" aria-labelledby="months-heading">
    <h3 id="months-heading">Tin đăng trong 6 tháng gần nhất</h3>
    <c:set var="monthMax" value="1"/>
    <c:forEach var="entry" items="${stats.roomsByMonth}">
        <c:if test="${entry.value > monthMax}"><c:set var="monthMax" value="${entry.value}"/></c:if>
    </c:forEach>
    <ul>
        <c:forEach var="entry" items="${stats.roomsByMonth}">
            <li data-tf-stat-month="<c:out value='${entry.key}'/>" data-tf-stat-count="${entry.value}">
                <c:out value="${entry.key}"/> · ${entry.value}
                <meter aria-hidden="true" min="0" max="${monthMax}" value="${entry.value}"></meter>
            </li>
        </c:forEach>
    </ul>
</section>
<section class="tf-card tf-stack-sm" aria-labelledby="pending-heading">
    <h3 id="pending-heading">Tin chờ duyệt mới nhất</h3>
    <c:url var="pendingUrl" value="/admin/rooms"><c:param name="status" value="PENDING"/></c:url>
    <a href="<c:out value='${pendingUrl}'/>">Xem danh sách chờ duyệt</a>
    <c:if test="${empty pendingRooms}"><p>Chưa có tin chờ duyệt.</p></c:if>
    <ul>
        <c:forEach var="room" items="${pendingRooms}">
            <li data-tf-pending-room="${room.id}">
                <a href="<c:out value='${pendingUrl}'/>#room-${room.id}"><c:out value="${room.title}"/></a>
                · <c:out value="${room.ownerName}"/> · <c:out value="${room.areaName}"/>
            </li>
        </c:forEach>
    </ul>
</section>
<%@ include file="layout-end.jspf" %>
