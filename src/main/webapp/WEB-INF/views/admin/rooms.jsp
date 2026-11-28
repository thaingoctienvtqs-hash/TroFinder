<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" session="false" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<c:set var="adminTitle" value="Duyệt và quản lý tin phòng"/>
<%@ include file="layout-start.jspf" %>
<form method="get" action="<c:url value='/admin/rooms'/>" class="tf-card tf-cluster">
    <label>Trạng thái duyệt
        <select class="tf-select" name="status">
            <option value="PENDING" ${status == 'PENDING' ? 'selected' : ''}>Chờ duyệt</option>
            <option value="APPROVED" ${status == 'APPROVED' ? 'selected' : ''}>Đã duyệt</option>
            <option value="REJECTED" ${status == 'REJECTED' ? 'selected' : ''}>Đã từ chối</option>
            <option value="ALL" ${status == 'ALL' ? 'selected' : ''}>Tất cả</option>
        </select>
    </label>
    <button class="tf-btn tf-btn--primary" type="submit">Lọc</button>
</form>
<c:if test="${empty rooms}"><p>Không có tin phòng phù hợp.</p></c:if>
<c:forEach var="room" items="${rooms}">
    <article id="room-${room.id}" class="tf-card tf-stack-sm" data-tf-admin-room="${room.id}">
        <h3><c:out value="${room.title}"/></h3>
        <p><c:out value="${room.ownerName}"/> · <c:out value="${room.areaName}"/> · ${room.price} đ/tháng · ${room.areaM2} m²</p>
        <p><c:out value="${room.approvalStatus}"/> · <c:out value="${room.availability}"/> · Phiên bản ${room.contentRevision}</p>
        <c:if test="${not empty room.rejectReason}"><p>Lý do từ chối · <c:out value="${room.rejectReason}"/></p></c:if>
        <details>
            <summary>Xem trước tin phòng</summary>
            <p><c:out value="${room.address}"/></p>
            <p><c:out value="${room.description}"/></p>
            <c:choose>
                <c:when test="${empty roomAmenities[room.id]}"><p>Chưa có tiện nghi.</p></c:when>
                <c:otherwise><ul><c:forEach var="amenity" items="${roomAmenities[room.id]}">
                    <li><c:out value="${amenity.name}"/></li>
                </c:forEach></ul></c:otherwise>
            </c:choose>
            <c:if test="${empty roomImages[room.id]}"><p>Chưa có ảnh.</p></c:if>
            <div class="tf-cluster">
                <c:forEach var="image" items="${roomImages[room.id]}" varStatus="loop">
                    <c:url var="imageUrl" value="/media"><c:param name="id" value="${image.id}"/></c:url>
                    <a href="<c:out value='${imageUrl}'/>"><img src="<c:out value='${imageUrl}'/>"
                        alt="Ảnh phòng ${loop.count}" width="128" height="96" loading="lazy" data-tf-admin-image="${image.id}"></a>
                </c:forEach>
            </div>
        </details>
        <c:if test="${room.approvalStatus == 'PENDING'}">
            <form method="post" action="<c:url value='/admin/rooms/approve'/>">
                <input type="hidden" name="csrfToken" value="<c:out value='${csrfToken}'/>">
                <input type="hidden" name="id" value="${room.id}">
                <input type="hidden" name="contentRevision" value="${room.contentRevision}">
                <button type="submit" class="tf-btn tf-btn--primary">Duyệt tin</button>
            </form>
            <details>
                <summary>Từ chối tin</summary>
                <form method="post" action="<c:url value='/admin/rooms/reject'/>">
                    <input type="hidden" name="csrfToken" value="<c:out value='${csrfToken}'/>">
                    <input type="hidden" name="id" value="${room.id}">
                    <input type="hidden" name="contentRevision" value="${room.contentRevision}">
                    <label>Lý do <textarea class="tf-input" name="reason" maxlength="500" required></textarea></label>
                    <button type="submit" class="tf-btn tf-btn--secondary">Xác nhận từ chối</button>
                </form>
            </details>
        </c:if>
        <details>
            <summary>Xóa tin</summary>
            <form method="post" action="<c:url value='/admin/rooms/delete'/>">
                <input type="hidden" name="csrfToken" value="<c:out value='${csrfToken}'/>">
                <input type="hidden" name="id" value="${room.id}">
                <button type="submit" class="tf-btn tf-btn--danger-outline">Xác nhận xóa</button>
            </form>
        </details>
    </article>
</c:forEach>
<c:set var="listRoute" value="/admin/rooms"/>
<%@ include file="pagination.jspf" %>
<%@ include file="layout-end.jspf" %>
