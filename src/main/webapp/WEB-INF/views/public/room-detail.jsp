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

        <div class="tf-pub-detail-grid">
            <article class="tf-pub-detail-main">
                <section class="tf-pub-gallery" aria-label="Hình ảnh phòng trọ">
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
                            <span class="tf-badge tf-badge--neutral"><c:out value="${imageCount}"/> ảnh đính kèm</span>
                        </div>

                        <svg width="56" height="56" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.5" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true">
                            <rect x="3" y="5" width="18" height="14" rx="2"></rect>
                            <circle cx="8.5" cy="10.5" r="1.5"></circle>
                            <path d="M21 15l-5-5L5 19"></path>
                        </svg>

                        <c:choose>
                            <c:when test="${empty images}">
                                <p class="tf-room-card__thumb-label">
                                    <strong>Chưa có ảnh.</strong> Chủ tin hiện chưa tải lên hình ảnh cho phòng này.
                                </p>
                            </c:when>
                            <c:otherwise>
                                <p class="tf-room-card__thumb-label">
                                    Tin đăng có <strong><c:out value="${imageCount}"/> ảnh</strong> đính kèm từ chủ trọ. Liên hệ chủ tin để nhận ảnh chi tiết và hẹn xem phòng trực tiếp.
                                </p>
                            </c:otherwise>
                        </c:choose>
                    </div>

                    <c:if test="${not empty images}">
                        <div class="tf-pub-gallery__thumbs" aria-label="Thông tin ảnh từ chủ tin">
                            <c:forEach items="${images}" var="img" varStatus="st">
                                <span class="tf-pub-gallery__slot ${img.cover ? 'tf-pub-gallery__slot--cover' : ''}">
                                    Ảnh #<c:out value="${st.count}"/>
                                    <c:if test="${img.cover}"> · Ảnh chính</c:if>
                                </span>
                            </c:forEach>
                        </div>
                    </c:if>
                </section>

                <section class="tf-pub-detail-card">
                    <h1 class="tf-pub-detail-title"><c:out value="${room.title}"/></h1>
                    <p class="tf-pub-detail-address">
                        <svg width="18" height="18" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" aria-hidden="true">
                            <path d="M12 21s-6-4.35-6-10a6 6 0 1 1 12 0c0 5.65-6 10-6 10z"></path>
                            <circle cx="12" cy="11" r="2.2"></circle>
                        </svg>
                        <span><c:out value="${room.address}"/> · <c:out value="${areaName}"/></span>
                    </p>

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
</main>

<jsp:include page="/WEB-INF/views/layout/footer.jsp"/>
<script defer src="<c:url value='/assets/js/public.js'/>"></script>
</body>
</html>
