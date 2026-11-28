<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" session="false" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%@ taglib prefix="tf" tagdir="/WEB-INF/tags" %>
<c:set var="pageTitle" value="TroFinder | Tìm kiếm nhà trọ tại Đà Nẵng" scope="request"/>
<c:set var="activeNav" value="home" scope="request"/>
<!doctype html>
<html lang="vi">
<head>
    <jsp:include page="/WEB-INF/views/layout/head.jsp"/>
</head>
<body data-tf-page="home">
    <jsp:include page="/WEB-INF/views/layout/header.jsp"/>

    <main id="main-content" class="tf-main">
        <section class="tf-hero" aria-labelledby="hero-heading">
            <div class="tf-container tf-hero__grid">
                <div>
                    <span class="tf-eyebrow">Đà Nẵng · Nền tảng nhà trọ sinh viên</span>
                    <h1 id="hero-heading" class="tf-hero__title">Tìm phòng trọ minh bạch, phù hợp nhu cầu tại Đà Nẵng</h1>
                    <p class="tf-hero__subtitle">
                        TroFinder kết nối người thuê và chủ trọ theo từng quận tại Đà Nẵng với quy trình kiểm duyệt tin đăng rõ ràng và tài khoản phân quyền an toàn.
                    </p>
                    <div class="tf-hero__actions">
                        <c:choose>
                            <c:when test="${requestScope.loggedUser.role == 'USER'}">
                                <a href="<c:url value='/user/account'/>" class="tf-btn tf-btn--primary tf-btn--lg">Mở khu vực User</a>
                            </c:when>
                            <c:when test="${requestScope.loggedUser.role == 'ADMIN'}">
                                <a href="<c:url value='/admin/dashboard'/>" class="tf-btn tf-btn--primary tf-btn--lg">Mở khu vực Admin</a>
                            </c:when>
                            <c:otherwise>
                                <a href="<c:url value='/register'/>" class="tf-btn tf-btn--primary tf-btn--lg">Đăng ký tài khoản</a>
                                <a href="<c:url value='/login'/>" class="tf-btn tf-btn--secondary tf-btn--lg">Đăng nhập</a>
                            </c:otherwise>
                        </c:choose>
                        <a href="#khu-vuc-ho-tro" class="tf-btn tf-btn--ghost tf-btn--lg">Xem khu vực</a>
                    </div>
                </div>

                <aside class="tf-search-preview" aria-labelledby="search-slot-title">
                    <h2 id="search-slot-title" class="tf-card__title">Tìm kiếm phòng trọ</h2>
                    <form method="get" action="<c:url value='/rooms'/>" class="tf-search-preview__fields tf-mt-4">
                        <div class="tf-field">
                            <label for="preview-keyword" class="tf-label">Từ khóa</label>
                            <input id="preview-keyword" name="keyword" maxlength="255" type="text" class="tf-input"
                                   placeholder="Gần ĐH Bách khoa, Hòa Khánh...">
                        </div>

                        <div class="tf-search-preview__row">
                            <div class="tf-field">
                                <label for="preview-area" class="tf-label">Khu vực</label>
                                <select id="preview-area" name="areaId" class="tf-select">
                                    <option value="">Tất cả khu vực</option>
                                    <c:forEach items="${areas}" var="area">
                                        <option value="${area.id}"><c:out value="${area.name}"/></option>
                                    </c:forEach>
                                </select>
                            </div>
                            <div class="tf-field">
                                <label for="home-min-price" class="tf-label">Giá từ (đ/tháng)</label>
                                <input id="home-min-price" name="minPrice" class="tf-input" type="number" min="0">
                            </div>
                            <div class="tf-field">
                                <label for="home-max-price" class="tf-label">Giá đến (đ/tháng)</label>
                                <input id="home-max-price" name="maxPrice" class="tf-input" type="number" min="0">
                            </div>
                        </div>
                        <button type="submit" class="tf-btn tf-btn--primary tf-btn--full">Tìm phòng</button>
                    </form>
                </aside>
            </div>
        </section>

        <section class="tf-section" aria-labelledby="benefits-heading">
            <div class="tf-container">
                <div class="tf-section-head">
                    <span class="tf-eyebrow">Giá trị cốt lõi</span>
                    <h2 id="benefits-heading" class="tf-section-title">Thiết kế hướng tới sự rõ ràng và an toàn</h2>
                    <p class="tf-section-desc">
                        Mọi luồng nghiệp vụ được tách bạch giữa người tìm phòng, chủ tin và quản trị viên theo kiến trúc JSP–Servlet MVC.
                    </p>
                </div>

                <div class="tf-grid tf-grid--3">
                    <article class="tf-card">
                        <div class="tf-feature-icon" aria-hidden="true">
                            <svg width="20" height="20" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2">
                                <path d="M21 10c0 7-9 13-9 13s-9-6-9-13a9 9 0 0 1 18 0z"></path>
                                <circle cx="12" cy="10" r="3"></circle>
                            </svg>
                        </div>
                        <h3 class="tf-card__title">Phân loại theo khu vực Đà Nẵng</h3>
                        <p class="tf-card__subtitle">
                            Tìm theo danh mục khu vực và các tiện nghi đang có trên TroFinder.
                        </p>
                    </article>

                    <article class="tf-card">
                        <div class="tf-feature-icon tf-feature-icon--success" aria-hidden="true">
                            <svg width="20" height="20" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2">
                                <path d="M22 11.08V12a10 10 0 1 1-5.93-9.14"></path>
                                <polyline points="22 4 12 14.01 9 11.01"></polyline>
                            </svg>
                        </div>
                        <h3 class="tf-card__title">Kiểm duyệt &amp; trạng thái độc lập</h3>
                        <p class="tf-card__subtitle">
                            Tách riêng trạng thái kiểm duyệt của quản trị viên và tình trạng còn phòng hay đã thuê của chủ trọ.
                        </p>
                    </article>

                    <article class="tf-card">
                        <div class="tf-feature-icon tf-feature-icon--accent" aria-hidden="true">
                            <svg width="20" height="20" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2">
                                <rect x="3" y="11" width="18" height="11" rx="2" ry="2"></rect>
                                <path d="M7 11V7a5 5 0 0 1 10 0v4"></path>
                            </svg>
                        </div>
                        <h3 class="tf-card__title">Bảo mật phiên &amp; phân quyền</h3>
                        <p class="tf-card__subtitle">
                            Xác thực mật khẩu an toàn, chống CSRF trên biểu mẫu POST và kiểm tra trạng thái tài khoản trên từng yêu cầu.
                        </p>
                    </article>
                </div>
            </div>
        </section>

        <section id="khu-vuc-ho-tro" class="tf-section tf-section--muted" aria-labelledby="districts-heading">
            <div class="tf-container">
                <div class="tf-between">
                    <div class="tf-section-head">
                        <h2 id="districts-heading" class="tf-section-title">Khu vực tại Đà Nẵng</h2>
                    </div>
                </div>

                <div class="tf-district-chips" aria-label="Danh sách khu vực tại Đà Nẵng">
                    <c:forEach items="${areas}" var="area">
                        <c:url value="/rooms" var="areaUrl"><c:param name="areaId" value="${area.id}"/></c:url>
                        <a class="tf-district-chip" href="<c:out value='${areaUrl}'/>"><c:out value="${area.name}"/></a>
                    </c:forEach>
                </div>
            </div>
        </section>

        <section class="tf-section" aria-labelledby="rooms-slot-heading">
            <div class="tf-container">
                <div class="tf-section-head">
                    <h2 id="rooms-slot-heading" class="tf-section-title">Phòng trọ mới đăng</h2>
                    <a href="<c:url value='/rooms'/>">Xem tất cả phòng</a>
                </div>

                <c:choose>
                    <c:when test="${empty latestRooms}">
                        <p class="tf-empty-state">Hiện chưa có phòng đang mở cho thuê.</p>
                    </c:when>
                    <c:otherwise>
                        <div class="tf-grid tf-grid--3">
                            <c:forEach items="${latestRooms}" var="card"><tf:room-card card="${card}"/></c:forEach>
                        </div>
                    </c:otherwise>
                </c:choose>
            </div>
        </section>
    </main>

    <jsp:include page="/WEB-INF/views/layout/footer.jsp"/>
</body>
</html>
