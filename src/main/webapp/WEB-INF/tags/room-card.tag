<%@ tag pageEncoding="UTF-8" body-content="empty" %>
<%@ attribute name="card" required="true" type="vn.trofinder.model.bean.RoomCardBean" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%@ taglib prefix="fmt" uri="jakarta.tags.fmt" %>
<c:url var="detailUrl" value="/room"><c:param name="id" value="${card.id}"/></c:url>
<article class="tf-card" data-tf-room-id="${card.id}">
    <p class="tf-card__subtitle">
        <c:choose>
            <c:when test="${card.imageCount > 0}"><c:out value="${card.imageCount}"/> ảnh</c:when>
            <c:otherwise>Chưa có ảnh</c:otherwise>
        </c:choose>
    </p>
    <h3 class="tf-card__title">
        <a href="<c:out value='${detailUrl}'/>"><c:out value="${card.title}"/></a>
    </h3>
    <p><fmt:formatNumber value="${card.price}"/> đ/tháng · <c:out value="${card.areaM2}"/> m² · <c:out value="${card.areaName}"/></p>
    <p><c:out value="${card.address}"/></p>
    <p><c:out value="${card.descriptionPreview}"/></p>
    <p><c:out value="${card.availability == 'RENTED' ? 'Đã cho thuê' : 'Còn phòng'}"/></p>
    <c:if test="${not empty card.amenities}">
        <ul><c:forEach items="${card.amenities}" var="amenity"><li><c:out value="${amenity.name}"/></li></c:forEach></ul>
    </c:if>
</article>
