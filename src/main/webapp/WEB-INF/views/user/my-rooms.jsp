<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" session="false" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%@ taglib prefix="tf" tagdir="/WEB-INF/tags" %>
<tf:user-page title="Tin phòng của tôi" marker="my-rooms">
    <a class="tf-btn tf-btn--primary" href="<c:url value='/user/rooms/create'/>">Đăng tin</a>
    <c:if test="${empty rooms}"><p>Chưa có tin phòng.</p></c:if>
    <c:forEach var="room" items="${rooms}">
        <article class="tf-card tf-stack-sm" data-tf-managed-room="${room.id}">
            <h3><c:out value="${room.title}"/></h3>
            <c:if test="${not empty room.coverImageId}">
                <c:url var="coverUrl" value="/media"><c:param name="id" value="${room.coverImageId}"/></c:url>
                <img src="<c:out value='${coverUrl}'/>" alt="Ảnh bìa phòng" width="128" height="96" loading="lazy">
            </c:if>
            <p><c:out value="${room.areaName}"/> · <c:out value="${room.price}"/> đ/tháng</p>
            <p>Duyệt tin: <c:out value="${room.approvalStatus}"/> · Tình trạng: <c:out value="${room.availability}"/>
                · Phiên bản: <c:out value="${room.contentRevision}"/></p>
            <c:if test="${not empty room.rejectReason}"><p><c:out value="${room.rejectReason}"/></p></c:if>
            <c:url var="editUrl" value="/user/rooms/edit"><c:param name="id" value="${room.id}"/></c:url>
            <a href="<c:out value='${editUrl}'/>">Sửa tin</a>
            <form method="post" action="<c:url value='/user/rooms/availability'/>">
                <input type="hidden" name="csrfToken" value="<c:out value='${requestScope.csrfToken}'/>">
                <input type="hidden" name="id" value="${room.id}">
                <input type="hidden" name="availability" value="${room.availability == 'AVAILABLE' ? 'RENTED' : 'AVAILABLE'}">
                <button type="submit" class="tf-btn tf-btn--secondary">
                    <c:out value="${room.availability == 'AVAILABLE' ? 'Đánh dấu đã cho thuê' : 'Đánh dấu còn phòng'}"/>
                </button>
            </form>
            <details>
                <summary>Xóa tin</summary>
                <form method="post" action="<c:url value='/user/rooms/delete'/>">
                    <input type="hidden" name="csrfToken" value="<c:out value='${requestScope.csrfToken}'/>">
                    <input type="hidden" name="id" value="${room.id}">
                    <button type="submit" class="tf-btn tf-btn--danger-outline">Xác nhận xóa tin và ảnh</button>
                </form>
            </details>
        </article>
    </c:forEach>
</tf:user-page>
