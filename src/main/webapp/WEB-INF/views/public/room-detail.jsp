<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" session="false" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%@ taglib prefix="fmt" uri="jakarta.tags.fmt" %>
<c:set var="pageTitle" value="${room.title} | TroFinder" scope="request"/>
<!doctype html>
<html lang="vi">
<head><jsp:include page="/WEB-INF/views/layout/head.jsp"/></head>
<body data-tf-page="room-detail">
<jsp:include page="/WEB-INF/views/layout/header.jsp"/>
<main id="main-content" class="tf-main tf-section">
    <div class="tf-container">
        <a href="<c:url value='/rooms'/>">Danh sách phòng trọ</a>
        <article class="tf-card tf-mt-4" data-tf-detail-id="${room.id}">
            <h1><c:out value="${room.title}"/></h1>
            <p><c:out value="${room.availability == 'RENTED' ? 'Đã cho thuê' : 'Còn phòng'}"/></p>
            <p><fmt:formatNumber value="${room.price}"/> đ/tháng · <c:out value="${room.areaM2}"/> m²</p>
            <p><c:out value="${room.address}"/> · <c:out value="${areaName}"/></p>
            <p class="tf-empty-state">
                <c:choose>
                    <c:when test="${empty images}">Chưa có ảnh.</c:when>
                    <c:otherwise>Có <c:out value="${images.size()}"/> ảnh.</c:otherwise>
                </c:choose>
            </p>
            <h2>Mô tả</h2>
            <p><c:out value="${room.description}"/></p>
            <h2>Tiện nghi</h2>
            <c:choose>
                <c:when test="${empty amenities}"><p>Chưa có thông tin tiện nghi.</p></c:when>
                <c:otherwise>
                    <ul><c:forEach var="amenity" items="${amenities}"><li><c:out value="${amenity.name}"/></li></c:forEach></ul>
                </c:otherwise>
            </c:choose>
            <h2>Chủ tin</h2>
            <p><c:out value="${ownerName}"/></p>
            <c:if test="${not empty contactPhoneDisplay}">
                <p data-tf-contact-phone="${showFullContactPhone ? 'full' : 'masked'}">
                    <c:choose>
                        <c:when test="${showFullContactPhone}">
                            <a href="tel:<c:out value='${contactPhoneDisplay}'/>"><c:out value="${contactPhoneDisplay}"/></a>
                        </c:when>
                        <c:otherwise><c:out value="${contactPhoneDisplay}"/></c:otherwise>
                    </c:choose>
                </p>
            </c:if>
        </article>
    </div>
</main>
<jsp:include page="/WEB-INF/views/layout/footer.jsp"/>
</body>
</html>
