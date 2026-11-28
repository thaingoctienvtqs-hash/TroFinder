<%@ tag language="java" pageEncoding="UTF-8" body-content="empty" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%@ taglib prefix="fmt" uri="jakarta.tags.fmt" %>
<fmt:setLocale value="vi_VN"/>
<%@ attribute name="card" required="true" type="vn.trofinder.model.bean.RoomCardBean" %>
<%@ attribute name="layout" required="false" type="java.lang.String" %>
<%@ attribute name="returnTo" required="false" type="java.lang.String" %>
<%@ attribute name="filter" required="false" type="vn.trofinder.model.bean.RoomFilterBean" %>
<%@ attribute name="pageNo" required="false" type="java.lang.Integer" %>
<%@ attribute name="favorited" required="false" type="java.lang.Boolean" %>
<c:set var="isFav" value="${favorited != null ? favorited : (requestScope.favoriteRoomIds != null and requestScope.favoriteRoomIds.contains(card.id))}"/>
<c:url value="/room" var="detailUrl">
    <c:param name="id" value="${card.id}"/>
</c:url>
<article class="tf-room-card tf-room-card--commercial ${layout == 'row' ? 'tf-room-card--row' : ''}" data-tf-room-id="${card.id}">
    <a href="${detailUrl}" class="tf-room-card__thumb tf-media-frame" data-tf-media-frame aria-label="Xem chi tiết <c:out value='${card.title}'/>">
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
        <c:if test="${card.coverImageId != null}">
            <c:url value="/media" var="coverUrl">
                <c:param name="id" value="${card.coverImageId}"/>
            </c:url>
            <img class="tf-media-img" src="${coverUrl}" alt="Ảnh phòng <c:out value='${card.title}'/>" loading="lazy" data-tf-media-img>
        </c:if>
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
            <div class="tf-room-card__actions">
                <c:choose>
                    <c:when test="${not empty requestScope.csrfToken and requestScope.loggedUser.role == 'USER' and not empty returnTo}">
                        <form method="post" action="<c:url value='/user/favorites/toggle'/>" class="tf-fav-inline-form">
                            <input type="hidden" name="csrfToken" value="<c:out value='${requestScope.csrfToken}'/>">
                            <input type="hidden" name="roomId" value="${card.id}">
                            <input type="hidden" name="returnTo" value="<c:out value='${returnTo}'/>">
                            <c:if test="${returnTo == 'search' and filter != null}">
                                <c:if test="${not empty filter.keyword}"><input type="hidden" name="keyword" value="<c:out value='${filter.keyword}'/>"></c:if>
                                <c:if test="${filter.areaId != null}"><input type="hidden" name="areaId" value="${filter.areaId}"></c:if>
                                <c:if test="${filter.minPrice != null}"><input type="hidden" name="minPrice" value="${filter.minPrice}"></c:if>
                                <c:if test="${filter.maxPrice != null}"><input type="hidden" name="maxPrice" value="${filter.maxPrice}"></c:if>
                                <c:if test="${filter.minArea != null}"><input type="hidden" name="minArea" value="${filter.minArea}"></c:if>
                                <c:if test="${filter.maxArea != null}"><input type="hidden" name="maxArea" value="${filter.maxArea}"></c:if>
                                <c:if test="${filter.includeRented}"><input type="hidden" name="includeRented" value="true"></c:if>
                                <c:forEach items="${filter.amenityIds}" var="aid"><input type="hidden" name="amenityId" value="${aid}"></c:forEach>
                                <c:if test="${not empty filter.sort}"><input type="hidden" name="sort" value="<c:out value='${filter.sort}'/>"></c:if>
                                <c:if test="${pageNo != null and pageNo >= 1}"><input type="hidden" name="page" value="${pageNo}"></c:if>
                            </c:if>
                            <button type="submit" class="tf-fav-btn ${isFav ? 'is-favorited' : ''}" aria-pressed="${isFav ? 'true' : 'false'}">
                                <svg width="14" height="14" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2.1" aria-hidden="true">
                                    <path d="M20.84 4.61a5.5 5.5 0 0 0-7.78 0L12 5.67l-1.06-1.06a5.5 5.5 0 0 0-7.78 7.78l1.06 1.06L12 21.23l7.78-7.78 1.06-1.06a5.5 5.5 0 0 0 0-7.78z"></path>
                                </svg>
                                <c:choose>
                                    <c:when test="${returnTo == 'favorites'}">Bỏ lưu</c:when>
                                    <c:when test="${isFav}">Đã lưu</c:when>
                                    <c:otherwise>Lưu tin</c:otherwise>
                                </c:choose>
                            </button>
                        </form>
                    </c:when>
                    <c:when test="${empty requestScope.loggedUser and returnTo != 'favorites'}">
                        <a href="<c:url value='/login'/>" class="tf-fav-btn tf-fav-btn--guest">
                            <svg width="14" height="14" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2.1" aria-hidden="true">
                                <path d="M20.84 4.61a5.5 5.5 0 0 0-7.78 0L12 5.67l-1.06-1.06a5.5 5.5 0 0 0-7.78 7.78l1.06 1.06L12 21.23l7.78-7.78 1.06-1.06a5.5 5.5 0 0 0 0-7.78z"></path>
                            </svg>
                            Lưu tin
                        </a>
                    </c:when>
                </c:choose>
                <a href="${detailUrl}" class="tf-room-card__cta">
                    Xem chi tiết
                    <svg width="14" height="14" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2.2" aria-hidden="true">
                        <path d="M5 12h14"></path>
                        <path d="M13 6l6 6-6 6"></path>
                    </svg>
                </a>
            </div>
        </div>
    </div>
</article>
