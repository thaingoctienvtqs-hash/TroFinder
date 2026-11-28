<%@ tag language="java" pageEncoding="UTF-8" body-content="empty" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%@ taglib prefix="fmt" uri="jakarta.tags.fmt" %>
<fmt:setLocale value="vi_VN"/>
<%@ attribute name="card" required="true" type="vn.trofinder.model.bean.RoomCardBean" %>
<%@ attribute name="layout" required="false" type="java.lang.String" %>
<c:url value="/room" var="detailUrl">
    <c:param name="id" value="${card.id}"/>
</c:url>
<article class="tf-room-card tf-room-card--commercial ${layout == 'row' ? 'tf-room-card--row' : ''}" data-tf-room-id="${card.id}">
    <a href="${detailUrl}" class="tf-room-card__thumb" aria-label="Xem chi tiết <c:out value='${card.title}'/>">
        <div class="tf-room-card__thumb-badges">
            <c:choose>
                <c:when test="${card.availability == 'AVAILABLE'}">
                    <span class="tf-badge tf-badge--success">Còn phòng</span>
                </c:when>
                <c:otherwise>
                    <span class="tf-badge tf-badge--accent">Đã cho thuê</span>
                </c:otherwise>
            </c:choose>
        </div>
        <div class="tf-room-card__thumb-art" aria-hidden="true">
            <svg width="40" height="40" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.6" stroke-linecap="round" stroke-linejoin="round">
                <path d="M3 10.5L12 3l9 7.5"></path>
                <path d="M5 9.5V20h14V9.5"></path>
                <path d="M9.5 20v-5.5h5V20"></path>
                <rect x="8.5" y="10" width="2" height="2" rx="0.3"></rect>
                <rect x="13.5" y="10" width="2" height="2" rx="0.3"></rect>
            </svg>
            <span class="tf-room-card__thumb-label">
                <c:out value="${card.areaName}"/>
            </span>
        </div>
        <span class="tf-room-card__photo-pill">
            <svg width="13" height="13" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" aria-hidden="true">
                <path d="M23 19a2 2 0 0 1-2 2H3a2 2 0 0 1-2-2V8a2 2 0 0 1 2-2h4l2-3h6l2 3h4a2 2 0 0 1 2 2z"></path>
                <circle cx="12" cy="13" r="4"></circle>
            </svg>
            <c:choose>
                <c:when test="${card.imageCount > 0}"><c:out value="${card.imageCount}"/> ảnh</c:when>
                <c:otherwise>Chưa có ảnh</c:otherwise>
            </c:choose>
        </span>
    </a>

    <div class="tf-room-card__body">
        <div class="tf-room-card__top">
            <h3 class="tf-room-card__title">
                <a href="${detailUrl}"><c:out value="${card.title}"/></a>
            </h3>
            <div class="tf-room-card__stats">
                <span class="tf-room-card__price">
                    <fmt:formatNumber value="${card.price}" type="number" groupingUsed="true"/> đ<span class="tf-room-card__price-unit">/tháng</span>
                </span>
                <span class="tf-room-card__area-pill"><fmt:formatNumber value="${card.areaM2}" type="number" groupingUsed="true" minFractionDigits="0" maxFractionDigits="2"/> m²</span>
            </div>
        </div>

        <p class="tf-room-card__location">
            <svg width="15" height="15" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" aria-hidden="true">
                <path d="M12 21s-6-4.35-6-10a6 6 0 1 1 12 0c0 5.65-6 10-6 10z"></path>
                <circle cx="12" cy="11" r="2.2"></circle>
            </svg>
            <span class="tf-room-card__location-text">
                <c:out value="${card.address}"/> · <c:out value="${card.areaName}"/>
            </span>
        </p>

        <c:if test="${not empty card.descriptionPreview}">
            <p class="tf-room-card__desc"><c:out value="${card.descriptionPreview}"/></p>
        </c:if>

        <c:if test="${not empty card.amenities}">
            <ul class="tf-amenity-list" aria-label="Tiện nghi nổi bật">
                <c:forEach items="${card.amenities}" var="amenity">
                    <li class="tf-amenity-pill"><c:out value="${amenity.name}"/></li>
                </c:forEach>
            </ul>
        </c:if>

        <div class="tf-room-card__footer">
            <span class="tf-room-card__district-tag"><c:out value="${card.areaName}"/></span>
            <a href="${detailUrl}" class="tf-room-card__cta">
                Xem chi tiết
                <svg width="14" height="14" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2.2" aria-hidden="true">
                    <path d="M5 12h14"></path>
                    <path d="M13 6l6 6-6 6"></path>
                </svg>
            </a>
        </div>
    </div>
</article>
