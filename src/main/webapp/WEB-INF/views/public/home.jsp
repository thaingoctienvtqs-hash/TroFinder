<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" session="false" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%@ taglib prefix="tf" tagdir="/WEB-INF/tags" %>
<c:set var="pageTitle" value="TroFinder | Tìm kiếm nhà trọ tại Đà Nẵng" scope="request"/>
<c:set var="activeNav" value="home" scope="request"/>
<c:set var="usePublicCss" value="true" scope="request"/>
<!DOCTYPE html>
<html lang="vi">
<head>
    <jsp:include page="/WEB-INF/views/layout/head.jsp"/>
</head>
<body data-tf-page="home">
<jsp:include page="/WEB-INF/views/layout/header.jsp"/>

<main id="main-content" class="tf-main">
    <section class="tf-pub-hero" aria-labelledby="tf-hero-heading">
        <div class="tf-container tf-pub-hero__wrap">
            <div class="tf-pub-hero__head">
                <span class="tf-eyebrow">Đà Nẵng · Nền tảng tìm kiếm nhà trọ</span>
                <h1 id="tf-hero-heading" class="tf-pub-hero__title">Tìm phòng trọ phù hợp tại Đà Nẵng</h1>
                <p class="tf-pub-hero__subtitle">
                    Tra cứu nhanh phòng trọ gần trường học và nơi làm việc theo khu vực, khoảng giá, diện tích với trạng thái phòng minh bạch.
                </p>
            </div>

            <form method="get" action="<c:url value='/rooms'/>" id="tf-home-search-form" class="tf-pub-search-box" aria-label="Tìm kiếm phòng trọ nhanh">
                <fieldset class="tf-pub-search-box__fieldset">
                    <legend class="tf-sr-only">Tìm kiếm phòng trọ theo từ khóa, khu vực và khoảng giá</legend>
                    <div class="tf-pub-search-box__grid">
                        <div class="tf-field">
                            <label class="tf-label" for="home-keyword">Từ khóa</label>
                            <input id="home-keyword" name="keyword" type="text" class="tf-input" maxlength="255"
                                   placeholder="Tên đường, khu trọ, gần ĐH...">
                        </div>

                        <div class="tf-field">
                            <label class="tf-label" for="home-area">Khu vực</label>
                            <select id="home-area" name="areaId" class="tf-select">
                                <option value="">Tất cả khu vực</option>
                                <c:forEach items="${areas}" var="area">
                                    <option value="${area.id}"><c:out value="${area.name}"/></option>
                                </c:forEach>
                            </select>
                        </div>

                        <div class="tf-field">
                            <label class="tf-label" for="home-min-price">Giá từ (đ)</label>
                            <input id="home-min-price" name="minPrice" type="number" class="tf-input" min="0" step="100000" placeholder="1500000">
                        </div>

                        <div class="tf-field">
                            <label class="tf-label" for="home-max-price">Giá đến (đ)</label>
                            <input id="home-max-price" name="maxPrice" type="number" class="tf-input" min="0" step="100000" placeholder="3500000">
                        </div>

                        <button type="submit" class="tf-btn tf-btn--primary tf-pub-search-box__submit">
                            <svg width="16" height="16" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2.2" aria-hidden="true">
                                <circle cx="11" cy="11" r="8"></circle>
                                <path d="M21 21l-4.35-4.35"></path>
                            </svg>
                            Tìm phòng
                        </button>
                    </div>

                    <div class="tf-pub-search-box__bottom">
                        <div class="tf-pub-presets" role="group" aria-label="Chọn nhanh khoảng giá">
                            <span class="tf-pub-presets__label">Mức giá phổ biến:</span>
                            <button type="button" class="tf-preset-btn" data-tf-price-preset data-form="tf-home-search-form" data-min="" data-max="2000000">Dưới 2 triệu</button>
                            <button type="button" class="tf-preset-btn" data-tf-price-preset data-form="tf-home-search-form" data-min="2000000" data-max="3000000">2 – 3 triệu</button>
                            <button type="button" class="tf-preset-btn" data-tf-price-preset data-form="tf-home-search-form" data-min="3000000" data-max="5000000">3 – 5 triệu</button>
                            <button type="button" class="tf-preset-btn" data-tf-price-preset data-form="tf-home-search-form" data-min="" data-max="">Tất cả mức giá</button>
                        </div>

                        <a href="<c:url value='/rooms'/>" class="tf-text-sm">
                            Bộ lọc nâng cao (diện tích, tiện nghi) →
                        </a>
                    </div>
                </fieldset>
            </form>

            <div class="tf-pub-hero__footer-bar">
                <div class="tf-pub-trust-strip">
                    <span class="tf-pub-trust-item">
                        <svg width="16" height="16" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2.2" aria-hidden="true">
                            <path d="M22 11.08V12a10 10 0 1 1-5.93-9.14"></path>
                            <path d="M22 4L12 14.01l-3-3"></path>
                        </svg>
                        Tin đăng qua kiểm duyệt
                    </span>
                    <span class="tf-pub-trust-item">
                        <svg width="16" height="16" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2.2" aria-hidden="true">
                            <path d="M22 11.08V12a10 10 0 1 1-5.93-9.14"></path>
                            <path d="M22 4L12 14.01l-3-3"></path>
                        </svg>
                        Trạng thái Còn phòng / Đã cho thuê rõ ràng
                    </span>
                    <span class="tf-pub-trust-item">
                        <svg width="16" height="16" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2.2" aria-hidden="true">
                            <path d="M22 11.08V12a10 10 0 1 1-5.93-9.14"></path>
                            <path d="M22 4L12 14.01l-3-3"></path>
                        </svg>
                        Đăng nhập để xem số điện thoại đầy đủ
                    </span>
                </div>

                <div class="tf-pub-hero__role-cta">
                    <c:choose>
                        <c:when test="${requestScope.loggedUser.role == 'USER'}">
                            <a href="<c:url value='/user/account'/>" class="tf-btn tf-btn--secondary tf-btn--sm">Tài khoản của tôi</a>
                        </c:when>
                        <c:when test="${requestScope.loggedUser.role == 'ADMIN'}">
                            <a href="<c:url value='/admin/dashboard'/>" class="tf-btn tf-btn--secondary tf-btn--sm">Bảng điều khiển</a>
                        </c:when>
                        <c:otherwise>
                            <a href="<c:url value='/rooms'/>" class="tf-btn tf-btn--secondary tf-btn--sm">Khám phá phòng trống</a>
                        </c:otherwise>
                    </c:choose>
                </div>
            </div>
        </div>
    </section>

    <section id="khu-vuc" class="tf-section">
        <div class="tf-container">
            <div class="tf-section-head">
                <span class="tf-eyebrow">Khám phá theo quận</span>
                <h2 class="tf-section-title">Khu vực phòng trọ tại Đà Nẵng</h2>
                <p class="tf-section-desc">Chọn nhanh khu vực bạn muốn thuê để xem danh sách phòng đang mở.</p>
            </div>

            <c:choose>
                <c:when test="${not empty areas}">
                    <div class="tf-pub-area-grid">
                        <c:forEach items="${areas}" var="area">
                            <c:url value="/rooms" var="areaUrl">
                                <c:param name="areaId" value="${area.id}"/>
                            </c:url>
                            <a class="tf-pub-area-card" href="${areaUrl}">
                                <span class="tf-pub-area-card__left">
                                    <span class="tf-pub-area-card__icon" aria-hidden="true">
                                        <svg width="16" height="16" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2">
                                            <path d="M12 21s-6-4.35-6-10a6 6 0 1 1 12 0c0 5.65-6 10-6 10z"></path>
                                            <circle cx="12" cy="11" r="2.2"></circle>
                                        </svg>
                                    </span>
                                    <span class="tf-pub-area-card__name"><c:out value="${area.name}"/></span>
                                </span>
                                <svg width="16" height="16" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" aria-hidden="true">
                                    <path d="M9 6l6 6-6 6"></path>
                                </svg>
                            </a>
                        </c:forEach>
                    </div>
                </c:when>
                <c:otherwise>
                    <p class="tf-text-muted tf-text-sm">Danh mục khu vực đang được cập nhật.</p>
                </c:otherwise>
            </c:choose>
        </div>
    </section>

    <section class="tf-section tf-section--muted">
        <div class="tf-container">
            <div class="tf-between tf-mt-2" style="margin-bottom: var(--tf-space-6);">
                <div>
                    <span class="tf-eyebrow">Mới cập nhật</span>
                    <h2 class="tf-section-title tf-mt-2">Phòng trọ mới đăng</h2>
                    <p class="tf-section-desc">Các phòng đang còn trống được cập nhật gần nhất tại Đà Nẵng.</p>
                </div>
                <a class="tf-btn tf-btn--secondary" href="<c:url value='/rooms'/>">Xem tất cả phòng →</a>
            </div>

            <c:choose>
                <c:when test="${not empty latestRooms}">
                    <div class="tf-grid tf-grid--3">
                        <c:forEach items="${latestRooms}" var="card">
                            <tf:room-card card="${card}" layout="grid" returnTo="home"/>
                        </c:forEach>
                    </div>
                </c:when>
                <c:otherwise>
                    <c:set var="emptyTitle" value="Hiện chưa có phòng trọ mới đăng" scope="request"/>
                    <c:set var="emptyDesc" value="Bạn có thể mở trang tìm kiếm để xem thêm phòng đang mở hoặc điều chỉnh bộ lọc phù hợp." scope="request"/>
                    <c:set var="emptyActionUrl" value="/rooms" scope="request"/>
                    <c:set var="emptyActionLabel" value="Mở trang tìm kiếm" scope="request"/>
                    <jsp:include page="/WEB-INF/views/layout/empty-state.jsp"/>
                </c:otherwise>
            </c:choose>
        </div>
    </section>

    <section class="tf-section">
        <div class="tf-container">
            <div class="tf-section-head">
                <span class="tf-eyebrow">Trải nghiệm tìm trọ</span>
                <h2 class="tf-section-title">Rõ ràng từ lúc tìm đến khi liên hệ xem phòng</h2>
            </div>

            <div class="tf-grid tf-grid--3">
                <article class="tf-card">
                    <div class="tf-feature-icon" aria-hidden="true">
                        <svg width="20" height="20" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2">
                            <circle cx="11" cy="11" r="8"></circle>
                            <path d="M21 21l-4.35-4.35"></path>
                        </svg>
                    </div>
                    <h3 class="tf-card__title">Lọc chính xác theo nhu cầu</h3>
                    <p class="tf-card__subtitle">
                        Thu hẹp nhanh kết quả theo khu vực, ngân sách hàng tháng, diện tích mong muốn và tiện nghi đi kèm.
                    </p>
                </article>

                <article class="tf-card">
                    <div class="tf-feature-icon tf-feature-icon--success" aria-hidden="true">
                        <svg width="20" height="20" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2">
                            <path d="M9 12l2 2 4-4"></path>
                            <circle cx="12" cy="12" r="9"></circle>
                        </svg>
                    </div>
                    <h3 class="tf-card__title">Hiển thị trạng thái trung thực</h3>
                    <p class="tf-card__subtitle">
                        Mặc định ưu tiên phòng còn trống, đồng thời cho phép bật xem lại tin đã cho thuê để tham khảo mặt bằng giá.
                    </p>
                </article>

                <article class="tf-card">
                    <div class="tf-feature-icon tf-feature-icon--accent" aria-hidden="true">
                        <svg width="20" height="20" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2">
                            <path d="M22 16.92v3a2 2 0 0 1-2.18 2 19.79 19.79 0 0 1-8.63-3.07 19.5 19.5 0 0 1-6-6 19.79 19.79 0 0 1-3.07-8.67A2 2 0 0 1 4.11 2h3a2 2 0 0 1 2 1.72 12.84 12.84 0 0 0 .7 2.81 2 2 0 0 1-.45 2.11L8.09 9.91a16 16 0 0 0 6 6l1.27-1.27a2 2 0 0 1 2.11-.45 12.84 12.84 0 0 0 2.81.7A2 2 0 0 1 22 16.92z"></path>
                        </svg>
                    </div>
                    <h3 class="tf-card__title">Bảo vệ thông tin liên hệ</h3>
                    <p class="tf-card__subtitle">
                        Số điện thoại được che một phần với khách vãng lai và mở đầy đủ khi bạn đăng nhập tài khoản hợp lệ.
                    </p>
                </article>
            </div>
        </div>
    </section>
</main>

<jsp:include page="/WEB-INF/views/layout/footer.jsp"/>
<script defer src="<c:url value='/assets/js/public.js'/>"></script>
</body>
</html>
