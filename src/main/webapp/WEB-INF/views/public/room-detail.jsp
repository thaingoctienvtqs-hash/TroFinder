<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" session="false" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%@ taglib prefix="fmt" uri="jakarta.tags.fmt" %>
<%@ taglib prefix="fn" uri="jakarta.tags.functions" %>
<fmt:setLocale value="vi_VN"/>
<c:set var="pageTitle" value="${room.title} | TroFinder" scope="request"/>
<c:set var="activeNav" value="rooms" scope="request"/>
<c:set var="usePublicCss" value="true" scope="request"/>
<c:set var="imageCount" value="${empty images ? 0 : fn:length(images)}"/>
<c:set var="ownerNameStr"><c:out value="${ownerName}"/></c:set>
<c:set var="ownerInitial" value="${empty ownerNameStr ? 'T' : fn:toUpperCase(fn:substring(ownerNameStr, 0, 1))}"/>
<c:set var="updatedText" value=""/>
<c:if test="${not empty room.updatedAt}">
    <c:set var="updatedRaw"><c:out value="${room.updatedAt}"/></c:set>
    <c:if test="${fn:length(updatedRaw) >= 10}">
        <c:set var="updatedText" value="${fn:substring(updatedRaw, 8, 10)}/${fn:substring(updatedRaw, 5, 7)}/${fn:substring(updatedRaw, 0, 4)}"/>
    </c:if>
</c:if>
<!DOCTYPE html>
<html lang="vi">
<head>
    <jsp:include page="/WEB-INF/views/layout/head.jsp"/>
</head>
<body data-tf-page="room-detail">
<jsp:include page="/WEB-INF/views/layout/header.jsp"/>

<main id="main-content" class="tf-main tf-pub-detail-shell">
    <div class="tf-container" data-tf-detail-id="${room.id}">
        <nav class="tf-breadcrumb" aria-label="Đường dẫn trang">
            <a href="<c:url value='/home'/>">Trang chủ</a>
            <span class="tf-breadcrumb__sep" aria-hidden="true">/</span>
            <a href="<c:url value='/rooms'/>">Tìm phòng trọ</a>
            <span class="tf-breadcrumb__sep" aria-hidden="true">/</span>
            <c:url value="/rooms" var="areaFilterUrl">
                <c:param name="areaId" value="${room.areaId}"/>
            </c:url>
            <a href="${areaFilterUrl}"><c:out value="${areaName}"/></a>
            <span class="tf-breadcrumb__sep" aria-hidden="true">/</span>
            <span class="tf-breadcrumb__current"><c:out value="${room.title}"/></span>
        </nav>

        <c:set var="detailFav" value="${requestScope.favoriteRoomIds != null and requestScope.favoriteRoomIds.contains(room.id)}"/>
        <c:set var="mainImage" value="${null}"/>
        <c:set var="mainImageIndex" value="0"/>
        <c:if test="${not empty images}">
            <c:set var="mainImage" value="${images[0]}"/>
            <c:forEach items="${images}" var="imgItem" varStatus="st">
                <c:if test="${imgItem.cover}">
                    <c:set var="mainImage" value="${imgItem}"/>
                    <c:set var="mainImageIndex" value="${st.index}"/>
                </c:if>
            </c:forEach>
        </c:if>

        <div class="tf-pub-detail-grid">
            <article class="tf-pub-detail-main">
                <section class="tf-pub-gallery" aria-label="Hình ảnh phòng trọ" <c:if test="${not empty images}">data-tf-gallery</c:if>>
                    <c:choose>
                        <c:when test="${empty images}">
                            <div class="tf-pub-gallery__stage">
                                <div class="tf-pub-gallery__badge-row">
                                    <c:choose>
                                        <c:when test="${room.availability == 'AVAILABLE'}">
                                            <span class="tf-badge tf-badge--success">Còn phòng</span>
                                        </c:when>
                                        <c:otherwise>
                                            <span class="tf-badge tf-badge--accent">Đã cho thuê</span>
                                        </c:otherwise>
                                    </c:choose>
                                    <span class="tf-badge tf-badge--neutral">0 ảnh đính kèm</span>
                                </div>

                                <svg width="56" height="56" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.5" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true">
                                    <rect x="3" y="5" width="18" height="14" rx="2"></rect>
                                    <circle cx="8.5" cy="10.5" r="1.5"></circle>
                                    <path d="M21 15l-5-5L5 19"></path>
                                </svg>

                                <p class="tf-room-card__thumb-label">
                                    <strong>Chưa có ảnh.</strong> Chủ tin hiện chưa tải lên hình ảnh cho phòng này.
                                </p>
                            </div>
                        </c:when>
                        <c:otherwise>
                            <c:url value="/media" var="mainImageUrl">
                                <c:param name="id" value="${mainImage.id}"/>
                            </c:url>
                            <div class="tf-pub-gallery__stage tf-pub-gallery__stage--photo tf-media-frame" data-tf-gallery-stage data-tf-media-frame>
                                <div class="tf-pub-gallery__badge-row">
                                    <div class="tf-cluster" style="gap: 0.4rem;">
                                        <c:choose>
                                            <c:when test="${room.availability == 'AVAILABLE'}">
                                                <span class="tf-badge tf-badge--success">Còn phòng</span>
                                            </c:when>
                                            <c:otherwise>
                                                <span class="tf-badge tf-badge--accent">Đã cho thuê</span>
                                            </c:otherwise>
                                        </c:choose>
                                        <span class="tf-badge tf-badge--primary" data-tf-gallery-cover-badge <c:if test="${not mainImage.cover}">hidden</c:if>>Ảnh chính</span>
                                    </div>
                                    <span class="tf-badge tf-badge--neutral"><c:out value="${imageCount}"/> ảnh đính kèm</span>
                                </div>

                                <a href="${mainImageUrl}"
                                   class="tf-pub-gallery__main-link"
                                   data-tf-gallery-main-link
                                   aria-label="Mở ảnh chính <c:out value='${room.title}'/>">
                                    <img class="tf-pub-gallery__main-img tf-media-img"
                                         src="${mainImageUrl}"
                                         alt="Ảnh ${mainImageIndex + 1} của <c:out value='${room.title}'/>"
                                         data-tf-gallery-main data-tf-media-img>
                                </a>

                                <div class="tf-pub-gallery__fallback-panel" aria-hidden="true">
                                    <svg width="52" height="52" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.5" stroke-linecap="round" stroke-linejoin="round">
                                        <rect x="3" y="5" width="18" height="14" rx="2"></rect>
                                        <circle cx="8.5" cy="10.5" r="1.5"></circle>
                                        <path d="M21 15l-5-5L5 19"></path>
                                    </svg>
                                    <p class="tf-text-sm"><strong>Ảnh tạm thời không tải được.</strong> Vui lòng chọn ảnh khác hoặc liên hệ chủ tin.</p>
                                </div>

                                <c:if test="${imageCount > 1}">
                                    <button type="button" class="tf-gallery-nav tf-gallery-nav--prev tf-gallery-js-only" data-tf-gallery-prev aria-label="Ảnh trước">
                                        <svg width="18" height="18" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2.2" aria-hidden="true">
                                            <path d="M15 18l-6-6 6-6"></path>
                                        </svg>
                                    </button>
                                    <button type="button" class="tf-gallery-nav tf-gallery-nav--next tf-gallery-js-only" data-tf-gallery-next aria-label="Ảnh tiếp theo">
                                        <svg width="18" height="18" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2.2" aria-hidden="true">
                                            <path d="M9 18l6-6-6-6"></path>
                                        </svg>
                                    </button>
                                </c:if>

                                <div class="tf-gallery-stage-footer tf-gallery-js-only">
                                    <span class="tf-gallery-counter" data-tf-gallery-counter><c:out value="${mainImageIndex + 1}"/> / <c:out value="${imageCount}"/></span>
                                    <button type="button" class="tf-gallery-zoom-btn" data-tf-gallery-zoom aria-label="Xem ảnh kích thước lớn">
                                        <svg width="14" height="14" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" aria-hidden="true">
                                            <path d="M15 3h6v6M9 21H3v-6M21 3l-7 7M3 21l7-7"></path>
                                        </svg>
                                        Phóng to
                                    </button>
                                </div>
                            </div>

                            <div class="tf-pub-gallery__thumb-strip" role="group" aria-label="Danh sách ảnh phòng trọ" data-tf-gallery-thumbs>
                                <c:forEach items="${images}" var="img" varStatus="st">
                                    <c:url value="/media" var="thumbUrl">
                                        <c:param name="id" value="${img.id}"/>
                                    </c:url>
                                    <c:set var="thumbAlt">Ảnh <c:out value="${st.count}"/> của <c:out value="${room.title}"/></c:set>
                                    <c:set var="thumbCaption">Ảnh <c:out value="${st.count}"/> / <c:out value="${imageCount}"/><c:if test="${img.cover}"> · Ảnh chính</c:if></c:set>
                                    <a href="${thumbUrl}"
                                       class="tf-gallery-thumb-btn tf-media-frame ${img.id == mainImage.id ? 'is-active' : ''}"
                                       data-tf-gallery-thumb
                                       data-tf-media-frame
                                       data-index="${st.index}"
                                       data-src="${thumbUrl}"
                                       data-alt="${thumbAlt}"
                                       data-caption="${thumbCaption}"
                                       data-cover="${img.cover ? 'true' : 'false'}"
                                       aria-label="Xem <c:out value='${thumbCaption}'/>"
                                       <c:if test="${img.id == mainImage.id}">aria-current="true"</c:if>>
                                        <img class="tf-media-img" src="${thumbUrl}" alt="<c:out value='${thumbAlt}'/>" loading="lazy" data-tf-media-img>
                                        <span class="tf-gallery-thumb-btn__fallback">Ảnh #<c:out value="${st.count}"/></span>
                                        <c:if test="${img.cover}">
                                            <span class="tf-gallery-thumb-btn__tag">Chính</span>
                                        </c:if>
                                    </a>
                                </c:forEach>
                            </div>
                        </c:otherwise>
                    </c:choose>
                </section>

                <section class="tf-pub-detail-card">
                    <div class="tf-pub-detail-head-row">
                        <div class="tf-pub-detail-head-main">
                            <h1 class="tf-pub-detail-title"><c:out value="${room.title}"/></h1>
                            <p class="tf-pub-detail-address">
                                <svg width="18" height="18" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" aria-hidden="true">
                                    <path d="M12 21s-6-4.35-6-10a6 6 0 1 1 12 0c0 5.65-6 10-6 10z"></path>
                                    <circle cx="12" cy="11" r="2.2"></circle>
                                </svg>
                                <span><c:out value="${room.address}"/> · <c:out value="${areaName}"/></span>
                            </p>
                        </div>

                        <div class="tf-pub-detail-save-slot">
                            <c:choose>
                                <c:when test="${not empty requestScope.csrfToken and requestScope.loggedUser.role == 'USER'}">
                                    <form method="post" action="<c:url value='/user/favorites/toggle'/>" class="tf-fav-inline-form">
                                        <input type="hidden" name="csrfToken" value="<c:out value='${requestScope.csrfToken}'/>">
                                        <input type="hidden" name="roomId" value="${room.id}">
                                        <input type="hidden" name="returnTo" value="detail">
                                        <button type="submit" class="tf-fav-btn tf-fav-btn--detail ${detailFav ? 'is-favorited' : ''}" aria-pressed="${detailFav ? 'true' : 'false'}">
                                            <svg width="15" height="15" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2.1" aria-hidden="true">
                                                <path d="M20.84 4.61a5.5 5.5 0 0 0-7.78 0L12 5.67l-1.06-1.06a5.5 5.5 0 0 0-7.78 7.78l1.06 1.06L12 21.23l7.78-7.78 1.06-1.06a5.5 5.5 0 0 0 0-7.78z"></path>
                                            </svg>
                                            <c:choose>
                                                <c:when test="${detailFav}">Đã lưu</c:when>
                                                <c:otherwise>Lưu tin</c:otherwise>
                                            </c:choose>
                                        </button>
                                    </form>
                                </c:when>
                                <c:when test="${empty requestScope.loggedUser}">
                                    <a href="<c:url value='/login'/>" class="tf-fav-btn tf-fav-btn--guest tf-fav-btn--detail">
                                        <svg width="15" height="15" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2.1" aria-hidden="true">
                                            <path d="M20.84 4.61a5.5 5.5 0 0 0-7.78 0L12 5.67l-1.06-1.06a5.5 5.5 0 0 0-7.78 7.78l1.06 1.06L12 21.23l7.78-7.78 1.06-1.06a5.5 5.5 0 0 0 0-7.78z"></path>
                                        </svg>
                                        Đăng nhập để lưu tin
                                    </a>
                                </c:when>
                            </c:choose>
                        </div>
                    </div>

                    <div class="tf-pub-metrics">
                        <div class="tf-pub-metric">
                            <p class="tf-pub-metric__label">Mức giá thuê</p>
                            <p class="tf-pub-metric__val tf-pub-metric__val--price">
                                <fmt:formatNumber value="${room.price}" type="number" groupingUsed="true"/> đ/tháng
                            </p>
                        </div>
                        <div class="tf-pub-metric">
                            <p class="tf-pub-metric__label">Diện tích</p>
                            <p class="tf-pub-metric__val"><fmt:formatNumber value="${room.areaM2}" type="number" groupingUsed="true" minFractionDigits="0" maxFractionDigits="2"/> m²</p>
                        </div>
                        <div class="tf-pub-metric">
                            <p class="tf-pub-metric__label">Tình trạng</p>
                            <p class="tf-pub-metric__val">
                                <c:choose>
                                    <c:when test="${room.availability == 'AVAILABLE'}">Còn phòng</c:when>
                                    <c:otherwise>Đã cho thuê</c:otherwise>
                                </c:choose>
                            </p>
                        </div>
                    </div>
                </section>

                <section class="tf-pub-detail-card">
                    <h2 class="tf-pub-section-title">Mô tả chi tiết</h2>
                    <div class="tf-pub-prose"><c:out value="${room.description}"/></div>
                </section>

                <section class="tf-pub-detail-card">
                    <h2 class="tf-pub-section-title">Tiện nghi đi kèm</h2>
                    <c:choose>
                        <c:when test="${not empty amenities}">
                            <ul class="tf-pub-detail-amenities">
                                <c:forEach items="${amenities}" var="amenity">
                                    <li class="tf-pub-detail-amenity">
                                        <svg width="16" height="16" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2.2" aria-hidden="true">
                                            <path d="M22 11.08V12a10 10 0 1 1-5.93-9.14"></path>
                                            <path d="M22 4L12 14.01l-3-3"></path>
                                        </svg>
                                        <span><c:out value="${amenity.name}"/></span>
                                    </li>
                                </c:forEach>
                            </ul>
                        </c:when>
                        <c:otherwise>
                            <p class="tf-text-muted tf-text-sm">Chưa có thông tin tiện nghi đi kèm cho phòng này.</p>
                        </c:otherwise>
                    </c:choose>
                </section>

                <section class="tf-pub-detail-card">
                    <h2 class="tf-pub-section-title">Thông tin tổng quan</h2>
                    <div class="tf-pub-specs">
                        <div class="tf-pub-spec-row">
                            <span class="tf-pub-spec-label">Mã tin</span>
                            <span class="tf-pub-spec-value">#<c:out value="${room.id}"/></span>
                        </div>
                        <div class="tf-pub-spec-row">
                            <span class="tf-pub-spec-label">Khu vực</span>
                            <span class="tf-pub-spec-value"><c:out value="${areaName}"/></span>
                        </div>
                        <div class="tf-pub-spec-row">
                            <span class="tf-pub-spec-label">Địa chỉ</span>
                            <span class="tf-pub-spec-value"><c:out value="${room.address}"/></span>
                        </div>
                        <div class="tf-pub-spec-row">
                            <span class="tf-pub-spec-label">Diện tích sử dụng</span>
                            <span class="tf-pub-spec-value"><fmt:formatNumber value="${room.areaM2}" type="number" groupingUsed="true" minFractionDigits="0" maxFractionDigits="2"/> m²</span>
                        </div>
                        <c:if test="${not empty updatedText}">
                            <div class="tf-pub-spec-row">
                                <span class="tf-pub-spec-label">Cập nhật gần nhất</span>
                                <span class="tf-pub-spec-value"><c:out value="${updatedText}"/></span>
                            </div>
                        </c:if>
                    </div>
                </section>
            </article>

            <aside class="tf-pub-detail-aside" aria-label="Thông tin liên hệ chủ tin">
                <section class="tf-pub-detail-card">
                    <h2 class="tf-pub-section-title">Liên hệ chủ tin</h2>
                    <div class="tf-pub-owner-row">
                        <span class="tf-pub-owner-avatar" aria-hidden="true"><c:out value="${ownerInitial}"/></span>
                        <div>
                            <p style="font-weight: 700;"><c:out value="${ownerName}"/></p>
                            <p class="tf-text-xs tf-text-muted">Người đăng tin tại <c:out value="${areaName}"/></p>
                        </div>
                    </div>

                    <div class="tf-pub-phone-box">
                        <c:choose>
                            <c:when test="${not empty contactPhoneDisplay}">
                                <div>
                                    <p class="tf-text-xs tf-text-muted">Số điện thoại liên hệ</p>
                                    <p class="tf-pub-phone-display" data-tf-contact-phone="${showFullContactPhone ? 'full' : 'masked'}">
                                        <c:choose>
                                            <c:when test="${showFullContactPhone}">
                                                <a href="tel:<c:out value='${contactPhoneDisplay}'/>"><c:out value="${contactPhoneDisplay}"/></a>
                                            </c:when>
                                            <c:otherwise><c:out value="${contactPhoneDisplay}"/></c:otherwise>
                                        </c:choose>
                                    </p>
                                </div>

                                <c:choose>
                                    <c:when test="${showFullContactPhone}">
                                        <a href="tel:<c:out value='${contactPhoneDisplay}'/>" class="tf-btn tf-btn--primary tf-btn--full">
                                            Gọi ngay: <c:out value="${contactPhoneDisplay}"/>
                                        </a>
                                        <button type="button" class="tf-btn tf-btn--secondary tf-btn--full"
                                                data-tf-copy-phone="<c:out value='${contactPhoneDisplay}'/>">
                                            Sao chép số điện thoại
                                        </button>
                                        <p id="tf-copy-phone-status" class="tf-pub-copy-status" aria-live="polite"></p>
                                    </c:when>
                                    <c:when test="${empty requestScope.loggedUser}">
                                        <p class="tf-text-xs tf-text-muted">
                                            Số điện thoại được che một phần với khách. Đăng nhập tài khoản người dùng để xem đầy đủ.
                                        </p>
                                        <a href="<c:url value='/login'/>" class="tf-btn tf-btn--primary tf-btn--full">
                                            Đăng nhập để xem số điện thoại
                                        </a>
                                    </c:when>
                                    <c:otherwise>
                                        <p class="tf-text-xs tf-text-muted">
                                            Số liên hệ hiển thị ở chế độ che trên trang công khai đối với tài khoản hiện tại.
                                        </p>
                                    </c:otherwise>
                                </c:choose>
                            </c:when>
                            <c:otherwise>
                                <p class="tf-text-sm tf-text-muted">
                                    Tin đăng hiện chưa có số điện thoại liên hệ hợp lệ.
                                </p>
                            </c:otherwise>
                        </c:choose>
                    </div>
                </section>

                <section class="tf-pub-detail-card">
                    <h2 class="tf-pub-section-title">Lưu ý khi xem phòng</h2>
                    <ul class="tf-pub-safety-list">
                        <li>
                            <svg width="16" height="16" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" aria-hidden="true">
                                <path d="M12 22s8-4 8-10V5l-8-3-8 3v7c0 6 8 10 8 10z"></path>
                            </svg>
                            <span>Đến xem phòng trực tiếp vào ban ngày và kiểm tra khóa cửa, khu để xe.</span>
                        </li>
                        <li>
                            <svg width="16" height="16" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" aria-hidden="true">
                                <path d="M14 2H6a2 2 0 0 0-2 2v16a2 2 0 0 0 2 2h12a2 2 0 0 0 2-2V8z"></path>
                                <path d="M14 2v6h6"></path>
                            </svg>
                            <span>Đọc kỹ hợp đồng thuê, tiền cọc và đơn giá điện, nước, internet trước khi giao dịch.</span>
                        </li>
                        <li>
                            <svg width="16" height="16" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" aria-hidden="true">
                                <circle cx="12" cy="12" r="10"></circle>
                                <path d="M12 8v4l3 2"></path>
                            </svg>
                            <span>Hạn chế chuyển tiền giữ chỗ từ xa khi chưa xác minh chủ trọ.</span>
                        </li>
                    </ul>

                    <div class="tf-mt-4">
                        <a href="${areaFilterUrl}" class="tf-btn tf-btn--secondary tf-btn--full">
                            Xem thêm phòng tại <c:out value="${areaName}"/>
                        </a>
                    </div>
                </section>
            </aside>
        </div>
    </div>

    <div class="tf-pub-mobile-bar" role="region" aria-label="Thao tác nhanh trên thiết bị di động">
        <div>
            <p class="tf-text-xs tf-text-muted">Giá thuê</p>
            <p class="tf-pub-mobile-bar__price">
                <fmt:formatNumber value="${room.price}" type="number" groupingUsed="true"/> đ/tháng
            </p>
        </div>
        <c:choose>
            <c:when test="${not empty contactPhoneDisplay and showFullContactPhone}">
                <a href="tel:<c:out value='${contactPhoneDisplay}'/>" class="tf-btn tf-btn--primary tf-btn--sm">Gọi chủ trọ</a>
            </c:when>
            <c:when test="${not empty contactPhoneDisplay and empty requestScope.loggedUser}">
                <a href="<c:url value='/login'/>" class="tf-btn tf-btn--primary tf-btn--sm">Đăng nhập xem SĐT</a>
            </c:when>
            <c:otherwise>
                <a href="<c:url value='/rooms'/>" class="tf-btn tf-btn--secondary tf-btn--sm">Danh sách phòng</a>
            </c:otherwise>
        </c:choose>
    </div>

    <c:if test="${not empty images}">
        <div id="tf-gallery-lightbox" class="tf-lightbox" role="dialog" aria-modal="true" aria-labelledby="tf-lightbox-title" hidden>
            <h2 id="tf-lightbox-title" class="tf-sr-only">Xem ảnh phòng trọ kích thước lớn</h2>
            <div class="tf-lightbox__bar">
                <div class="tf-lightbox__meta">
                    <span class="tf-lightbox__counter" data-tf-lightbox-counter>1 / <c:out value="${imageCount}"/></span>
                    <span class="tf-lightbox__caption" data-tf-lightbox-caption><c:out value="${room.title}"/></span>
                </div>
                <button type="button" class="tf-lightbox__close" data-tf-lightbox-close aria-label="Đóng xem ảnh">Đóng ×</button>
            </div>
            <div class="tf-lightbox__stage" data-tf-lightbox-stage>
                <c:if test="${imageCount > 1}">
                    <button type="button" class="tf-gallery-nav tf-gallery-nav--prev" data-tf-lightbox-prev aria-label="Ảnh trước">
                        <svg width="20" height="20" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2.2" aria-hidden="true">
                            <path d="M15 18l-6-6 6-6"></path>
                        </svg>
                    </button>
                </c:if>
                <img class="tf-lightbox__img" src="<c:url value='/media'><c:param name='id' value='${mainImage.id}'/></c:url>" alt="<c:out value='${room.title}'/>" data-tf-lightbox-img>
                <div class="tf-lightbox__fallback" data-tf-lightbox-fallback aria-hidden="true">
                    <svg width="48" height="48" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.6">
                        <rect x="3" y="5" width="18" height="14" rx="2"></rect>
                        <circle cx="8.5" cy="10.5" r="1.5"></circle>
                        <path d="M21 15l-5-5L5 19"></path>
                    </svg>
                    <p>Ảnh này hiện không tải được từ máy chủ.</p>
                </div>
                <c:if test="${imageCount > 1}">
                    <button type="button" class="tf-gallery-nav tf-gallery-nav--next" data-tf-lightbox-next aria-label="Ảnh tiếp theo">
                        <svg width="20" height="20" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2.2" aria-hidden="true">
                            <path d="M9 18l6-6-6-6"></path>
                        </svg>
                    </button>
                </c:if>
            </div>
        </div>
    </c:if>
</main>

<jsp:include page="/WEB-INF/views/layout/footer.jsp"/>
<script defer src="<c:url value='/assets/js/public.js'/>"></script>
</body>
</html>
