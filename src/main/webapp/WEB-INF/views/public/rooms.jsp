<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" session="false" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%@ taglib prefix="fmt" uri="jakarta.tags.fmt" %>
<%@ taglib prefix="tf" tagdir="/WEB-INF/tags" %>
<fmt:setLocale value="vi_VN"/>
<c:set var="selectedAreaName" value=""/>
<c:if test="${filter.areaId != null}">
    <c:forEach items="${areas}" var="area">
        <c:if test="${area.id == filter.areaId}">
            <c:set var="selectedAreaName" value="${area.name}"/>
        </c:if>
    </c:forEach>
</c:if>
<c:set var="activeFilterCount" value="${0}"/>
<c:if test="${not empty filter.keyword}"><c:set var="activeFilterCount" value="${activeFilterCount + 1}"/></c:if>
<c:if test="${filter.areaId != null}"><c:set var="activeFilterCount" value="${activeFilterCount + 1}"/></c:if>
<c:if test="${filter.minPrice != null}"><c:set var="activeFilterCount" value="${activeFilterCount + 1}"/></c:if>
<c:if test="${filter.maxPrice != null}"><c:set var="activeFilterCount" value="${activeFilterCount + 1}"/></c:if>
<c:if test="${filter.minArea != null}"><c:set var="activeFilterCount" value="${activeFilterCount + 1}"/></c:if>
<c:if test="${filter.maxArea != null}"><c:set var="activeFilterCount" value="${activeFilterCount + 1}"/></c:if>
<c:if test="${filter.includeRented}"><c:set var="activeFilterCount" value="${activeFilterCount + 1}"/></c:if>
<c:forEach items="${filter.amenityIds}" var="ignoredAid">
    <c:set var="activeFilterCount" value="${activeFilterCount + 1}"/>
</c:forEach>
<c:set var="totalPagesNum" value="${page.total <= 0 ? 0 : (((page.total - (page.total mod page.pageSize)) div page.pageSize) + (page.total mod page.pageSize > 0 ? 1 : 0))}"/>
<fmt:formatNumber value="${totalPagesNum}" maxFractionDigits="0" groupingUsed="false" var="totalPagesText"/>

<c:set var="pageTitle" value="Tìm phòng trọ | TroFinder" scope="request"/>
<c:set var="activeNav" value="rooms" scope="request"/>
<c:set var="usePublicCss" value="true" scope="request"/>
<!DOCTYPE html>
<html lang="vi">
<head>
    <jsp:include page="/WEB-INF/views/layout/head.jsp"/>
</head>
<body data-tf-page="rooms">
<jsp:include page="/WEB-INF/views/layout/header.jsp"/>

<main id="main-content" class="tf-main">
    <section class="tf-pub-search-hero">
        <div class="tf-container">
            <nav class="tf-breadcrumb" aria-label="Đường dẫn trang">
                <a href="<c:url value='/home'/>">Trang chủ</a>
                <span class="tf-breadcrumb__sep" aria-hidden="true">/</span>
                <c:choose>
                    <c:when test="${not empty selectedAreaName}">
                        <a href="<c:url value='/rooms'/>">Tìm phòng trọ</a>
                        <span class="tf-breadcrumb__sep" aria-hidden="true">/</span>
                        <span class="tf-breadcrumb__current"><c:out value="${selectedAreaName}"/></span>
                    </c:when>
                    <c:otherwise>
                        <span class="tf-breadcrumb__current">Tìm phòng trọ</span>
                    </c:otherwise>
                </c:choose>
            </nav>

            <h1 class="tf-pub-search-hero__title">
                <c:choose>
                    <c:when test="${not empty selectedAreaName}">
                        Phòng trọ tại <c:out value="${selectedAreaName}"/>
                    </c:when>
                    <c:otherwise>
                        Tìm phòng trọ tại Đà Nẵng
                    </c:otherwise>
                </c:choose>
            </h1>
            <p class="tf-pub-search-hero__sub">
                Lọc theo khu vực, mức giá thuê hàng tháng, diện tích và các tiện nghi phù hợp nhu cầu của bạn.
            </p>
        </div>
    </section>

    <section class="tf-pub-search-shell">
        <div class="tf-container tf-pub-search-layout">
            <div class="tf-pub-filter-backdrop" data-tf-filter-backdrop aria-hidden="true"></div>

            <aside id="tf-filter-drawer" class="tf-pub-filter-sidebar" aria-label="Bộ lọc tìm kiếm">
                <div class="tf-pub-filter-sidebar__head">
                    <h2 class="tf-pub-filter-sidebar__title">Bộ lọc tìm kiếm</h2>
                    <button type="button" class="tf-nav-toggle tf-pub-filter-close" data-tf-filter-close aria-label="Đóng bộ lọc">
                        <svg width="18" height="18" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2.2" aria-hidden="true">
                            <path d="M18 6L6 18M6 6l12 12"></path>
                        </svg>
                    </button>
                </div>

                <form method="get" action="<c:url value='/rooms'/>" id="tf-room-filter-form" class="tf-pub-filter-form">
                    <div class="tf-field">
                        <label class="tf-label" for="filter-keyword">Từ khóa</label>
                        <input id="filter-keyword" name="keyword" type="text" class="tf-input" maxlength="255"
                               value="<c:out value='${filter.keyword}'/>"
                               placeholder="Tên đường, tiêu đề, khu trọ...">
                    </div>

                    <div class="tf-field">
                        <label class="tf-label" for="filter-area">Khu vực</label>
                        <select id="filter-area" name="areaId" class="tf-select">
                            <option value="">Tất cả khu vực</option>
                            <c:forEach items="${areas}" var="area">
                                <option value="${area.id}" <c:if test="${filter.areaId == area.id}">selected</c:if>>
                                    <c:out value="${area.name}"/>
                                </option>
                            </c:forEach>
                        </select>
                    </div>

                    <div class="tf-field">
                        <span class="tf-label">Khoảng giá (đ/tháng)</span>
                        <div class="tf-pub-presets" role="group" aria-label="Chọn nhanh khoảng giá">
                            <button type="button" class="tf-preset-btn" data-tf-price-preset data-form="tf-room-filter-form" data-min="" data-max="2000000">&lt; 2 triệu</button>
                            <button type="button" class="tf-preset-btn" data-tf-price-preset data-form="tf-room-filter-form" data-min="2000000" data-max="3000000">2 – 3 triệu</button>
                            <button type="button" class="tf-preset-btn" data-tf-price-preset data-form="tf-room-filter-form" data-min="3000000" data-max="5000000">3 – 5 triệu</button>
                        </div>
                        <div class="tf-pub-filter-pair tf-mt-2">
                            <div class="tf-field">
                                <label class="tf-text-xs tf-text-muted" for="filter-min-price">Giá từ</label>
                                <input id="filter-min-price" name="minPrice" type="number" class="tf-input" min="0" step="100000"
                                       placeholder="Từ"
                                       value="<c:if test='${filter.minPrice != null}'><c:out value='${filter.minPrice}'/></c:if>">
                            </div>
                            <div class="tf-field">
                                <label class="tf-text-xs tf-text-muted" for="filter-max-price">Giá đến</label>
                                <input id="filter-max-price" name="maxPrice" type="number" class="tf-input" min="0" step="100000"
                                       placeholder="Đến"
                                       value="<c:if test='${filter.maxPrice != null}'><c:out value='${filter.maxPrice}'/></c:if>">
                            </div>
                        </div>
                    </div>

                    <div class="tf-field">
                        <span class="tf-label">Diện tích (m²)</span>
                        <div class="tf-pub-filter-pair">
                            <div class="tf-field">
                                <label class="tf-text-xs tf-text-muted" for="filter-min-area">Từ m²</label>
                                <input id="filter-min-area" name="minArea" type="number" class="tf-input" min="0" step="0.5"
                                       placeholder="Từ"
                                       value="<c:if test='${filter.minArea != null}'><c:out value='${filter.minArea}'/></c:if>">
                            </div>
                            <div class="tf-field">
                                <label class="tf-text-xs tf-text-muted" for="filter-max-area">Đến m²</label>
                                <input id="filter-max-area" name="maxArea" type="number" class="tf-input" min="0" step="0.5"
                                       placeholder="Đến"
                                       value="<c:if test='${filter.maxArea != null}'><c:out value='${filter.maxArea}'/></c:if>">
                            </div>
                        </div>
                    </div>

                    <fieldset class="tf-pub-amenity-box">
                        <legend>Tiện nghi</legend>
                        <div class="tf-pub-amenity-grid">
                            <c:forEach items="${amenities}" var="amenity">
                                <c:set var="checkedAmenity" value="false"/>
                                <c:forEach items="${filter.amenityIds}" var="selectedAmenityId">
                                    <c:if test="${selectedAmenityId == amenity.id}">
                                        <c:set var="checkedAmenity" value="true"/>
                                    </c:if>
                                </c:forEach>
                                <label class="tf-checkbox">
                                    <input type="checkbox" name="amenityId" value="${amenity.id}"
                                           <c:if test="${checkedAmenity}">checked</c:if>>
                                    <span><c:out value="${amenity.name}"/></span>
                                </label>
                            </c:forEach>
                        </div>
                    </fieldset>

                    <label class="tf-checkbox">
                        <input type="checkbox" name="includeRented" value="true"
                               <c:if test="${filter.includeRented}">checked</c:if>>
                        <span>Hiển thị cả phòng đã cho thuê</span>
                    </label>

                    <div class="tf-pub-filter-actions">
                        <button type="submit" class="tf-btn tf-btn--primary tf-btn--full">Áp dụng bộ lọc</button>
                        <a class="tf-btn tf-btn--ghost tf-btn--full" href="<c:url value='/rooms'/>">Đặt lại mặc định</a>
                    </div>
                </form>
            </aside>

            <div class="tf-pub-results-col">
                <div class="tf-pub-toolbar">
                    <div class="tf-pub-toolbar__left">
                        <button type="button" class="tf-btn tf-btn--secondary tf-pub-filter-trigger"
                                data-tf-filter-toggle aria-expanded="false" aria-controls="tf-filter-drawer">
                            <svg width="16" height="16" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" aria-hidden="true">
                                <path d="M4 6h16M7 12h10M10 18h4"></path>
                            </svg>
                            Bộ lọc<c:if test="${activeFilterCount > 0}"> (<c:out value="${activeFilterCount}"/>)</c:if>
                        </button>

                        <div>
                            <p class="tf-pub-result-count" data-tf-result-total="${page.total}">
                                <c:out value="${page.total}"/> phòng phù hợp
                            </p>
                            <c:if test="${page.total > 0}">
                                <p class="tf-pub-result-sub">
                                    Trang <c:out value="${page.pageNo}"/> / <c:out value="${totalPagesText}"/>
                                </p>
                            </c:if>
                        </div>
                    </div>

                    <div class="tf-pub-sort-group">
                        <label class="tf-pub-sort-label" for="filter-sort">Sắp xếp:</label>
                        <select id="filter-sort" name="sort" form="tf-room-filter-form" class="tf-select tf-pub-sort-select" data-tf-auto-submit>
                            <option value="newest" <c:if test="${filter.sort == 'newest'}">selected</c:if>>Mới nhất</option>
                            <option value="price_asc" <c:if test="${filter.sort == 'price_asc'}">selected</c:if>>Giá tăng dần</option>
                            <option value="price_desc" <c:if test="${filter.sort == 'price_desc'}">selected</c:if>>Giá giảm dần</option>
                            <option value="area_desc" <c:if test="${filter.sort == 'area_desc'}">selected</c:if>>Diện tích lớn nhất</option>
                        </select>
                    </div>
                </div>

                <c:if test="${activeFilterCount > 0}">
                    <div class="tf-pub-active-filters" aria-label="Bộ lọc đang áp dụng">
                        <span class="tf-text-xs tf-text-muted">Đang lọc:</span>

                        <c:if test="${not empty filter.keyword}">
                            <c:url value="/rooms" var="rmKeywordUrl">
                                <c:if test="${filter.areaId != null}"><c:param name="areaId" value="${filter.areaId}"/></c:if>
                                <c:if test="${filter.minPrice != null}"><c:param name="minPrice" value="${filter.minPrice}"/></c:if>
                                <c:if test="${filter.maxPrice != null}"><c:param name="maxPrice" value="${filter.maxPrice}"/></c:if>
                                <c:if test="${filter.minArea != null}"><c:param name="minArea" value="${filter.minArea}"/></c:if>
                                <c:if test="${filter.maxArea != null}"><c:param name="maxArea" value="${filter.maxArea}"/></c:if>
                                <c:if test="${filter.includeRented}"><c:param name="includeRented" value="true"/></c:if>
                                <c:forEach items="${filter.amenityIds}" var="aid"><c:param name="amenityId" value="${aid}"/></c:forEach>
                                <c:if test="${not empty filter.sort}"><c:param name="sort" value="${filter.sort}"/></c:if>
                            </c:url>
                            <a href="${rmKeywordUrl}" class="tf-pub-active-chip" aria-label="Xóa lọc từ khóa"><span class="tf-sr-only">Xóa lọc </span>Từ khóa: &ldquo;<c:out value="${filter.keyword}"/>&rdquo;<span aria-hidden="true"> ×</span></a>
                        </c:if>

                        <c:if test="${filter.areaId != null}">
                            <c:url value="/rooms" var="rmAreaUrl">
                                <c:if test="${not empty filter.keyword}"><c:param name="keyword" value="${filter.keyword}"/></c:if>
                                <c:if test="${filter.minPrice != null}"><c:param name="minPrice" value="${filter.minPrice}"/></c:if>
                                <c:if test="${filter.maxPrice != null}"><c:param name="maxPrice" value="${filter.maxPrice}"/></c:if>
                                <c:if test="${filter.minArea != null}"><c:param name="minArea" value="${filter.minArea}"/></c:if>
                                <c:if test="${filter.maxArea != null}"><c:param name="maxArea" value="${filter.maxArea}"/></c:if>
                                <c:if test="${filter.includeRented}"><c:param name="includeRented" value="true"/></c:if>
                                <c:forEach items="${filter.amenityIds}" var="aid"><c:param name="amenityId" value="${aid}"/></c:forEach>
                                <c:if test="${not empty filter.sort}"><c:param name="sort" value="${filter.sort}"/></c:if>
                            </c:url>
                            <a href="${rmAreaUrl}" class="tf-pub-active-chip" aria-label="Xóa lọc khu vực"><span class="tf-sr-only">Xóa lọc </span>Khu vực: <c:out value="${empty selectedAreaName ? filter.areaId : selectedAreaName}"/><span aria-hidden="true"> ×</span></a>
                        </c:if>

                        <c:if test="${filter.minPrice != null}">
                            <c:url value="/rooms" var="rmMinPriceUrl">
                                <c:if test="${not empty filter.keyword}"><c:param name="keyword" value="${filter.keyword}"/></c:if>
                                <c:if test="${filter.areaId != null}"><c:param name="areaId" value="${filter.areaId}"/></c:if>
                                <c:if test="${filter.maxPrice != null}"><c:param name="maxPrice" value="${filter.maxPrice}"/></c:if>
                                <c:if test="${filter.minArea != null}"><c:param name="minArea" value="${filter.minArea}"/></c:if>
                                <c:if test="${filter.maxArea != null}"><c:param name="maxArea" value="${filter.maxArea}"/></c:if>
                                <c:if test="${filter.includeRented}"><c:param name="includeRented" value="true"/></c:if>
                                <c:forEach items="${filter.amenityIds}" var="aid"><c:param name="amenityId" value="${aid}"/></c:forEach>
                                <c:if test="${not empty filter.sort}"><c:param name="sort" value="${filter.sort}"/></c:if>
                            </c:url>
                            <a href="${rmMinPriceUrl}" class="tf-pub-active-chip" aria-label="Xóa lọc giá tối thiểu"><span class="tf-sr-only">Xóa lọc </span>Giá từ <fmt:formatNumber value="${filter.minPrice}" type="number" groupingUsed="true"/> đ<span aria-hidden="true"> ×</span></a>
                        </c:if>

                        <c:if test="${filter.maxPrice != null}">
                            <c:url value="/rooms" var="rmMaxPriceUrl">
                                <c:if test="${not empty filter.keyword}"><c:param name="keyword" value="${filter.keyword}"/></c:if>
                                <c:if test="${filter.areaId != null}"><c:param name="areaId" value="${filter.areaId}"/></c:if>
                                <c:if test="${filter.minPrice != null}"><c:param name="minPrice" value="${filter.minPrice}"/></c:if>
                                <c:if test="${filter.minArea != null}"><c:param name="minArea" value="${filter.minArea}"/></c:if>
                                <c:if test="${filter.maxArea != null}"><c:param name="maxArea" value="${filter.maxArea}"/></c:if>
                                <c:if test="${filter.includeRented}"><c:param name="includeRented" value="true"/></c:if>
                                <c:forEach items="${filter.amenityIds}" var="aid"><c:param name="amenityId" value="${aid}"/></c:forEach>
                                <c:if test="${not empty filter.sort}"><c:param name="sort" value="${filter.sort}"/></c:if>
                            </c:url>
                            <a href="${rmMaxPriceUrl}" class="tf-pub-active-chip" aria-label="Xóa lọc giá tối đa"><span class="tf-sr-only">Xóa lọc </span>Giá đến <fmt:formatNumber value="${filter.maxPrice}" type="number" groupingUsed="true"/> đ<span aria-hidden="true"> ×</span></a>
                        </c:if>

                        <c:if test="${filter.minArea != null}">
                            <c:url value="/rooms" var="rmMinAreaUrl">
                                <c:if test="${not empty filter.keyword}"><c:param name="keyword" value="${filter.keyword}"/></c:if>
                                <c:if test="${filter.areaId != null}"><c:param name="areaId" value="${filter.areaId}"/></c:if>
                                <c:if test="${filter.minPrice != null}"><c:param name="minPrice" value="${filter.minPrice}"/></c:if>
                                <c:if test="${filter.maxPrice != null}"><c:param name="maxPrice" value="${filter.maxPrice}"/></c:if>
                                <c:if test="${filter.maxArea != null}"><c:param name="maxArea" value="${filter.maxArea}"/></c:if>
                                <c:if test="${filter.includeRented}"><c:param name="includeRented" value="true"/></c:if>
                                <c:forEach items="${filter.amenityIds}" var="aid"><c:param name="amenityId" value="${aid}"/></c:forEach>
                                <c:if test="${not empty filter.sort}"><c:param name="sort" value="${filter.sort}"/></c:if>
                            </c:url>
                            <a href="${rmMinAreaUrl}" class="tf-pub-active-chip" aria-label="Xóa lọc diện tích tối thiểu"><span class="tf-sr-only">Xóa lọc </span>Từ <fmt:formatNumber value="${filter.minArea}" type="number" groupingUsed="true" minFractionDigits="0" maxFractionDigits="2"/> m²<span aria-hidden="true"> ×</span></a>
                        </c:if>

                        <c:if test="${filter.maxArea != null}">
                            <c:url value="/rooms" var="rmMaxAreaUrl">
                                <c:if test="${not empty filter.keyword}"><c:param name="keyword" value="${filter.keyword}"/></c:if>
                                <c:if test="${filter.areaId != null}"><c:param name="areaId" value="${filter.areaId}"/></c:if>
                                <c:if test="${filter.minPrice != null}"><c:param name="minPrice" value="${filter.minPrice}"/></c:if>
                                <c:if test="${filter.maxPrice != null}"><c:param name="maxPrice" value="${filter.maxPrice}"/></c:if>
                                <c:if test="${filter.minArea != null}"><c:param name="minArea" value="${filter.minArea}"/></c:if>
                                <c:if test="${filter.includeRented}"><c:param name="includeRented" value="true"/></c:if>
                                <c:forEach items="${filter.amenityIds}" var="aid"><c:param name="amenityId" value="${aid}"/></c:forEach>
                                <c:if test="${not empty filter.sort}"><c:param name="sort" value="${filter.sort}"/></c:if>
                            </c:url>
                            <a href="${rmMaxAreaUrl}" class="tf-pub-active-chip" aria-label="Xóa lọc diện tích tối đa"><span class="tf-sr-only">Xóa lọc </span>Đến <fmt:formatNumber value="${filter.maxArea}" type="number" groupingUsed="true" minFractionDigits="0" maxFractionDigits="2"/> m²<span aria-hidden="true"> ×</span></a>
                        </c:if>

                        <c:forEach items="${filter.amenityIds}" var="selectedAid">
                            <c:set var="selectedAmenityName" value="${selectedAid}"/>
                            <c:forEach items="${amenities}" var="amenityItem">
                                <c:if test="${amenityItem.id == selectedAid}">
                                    <c:set var="selectedAmenityName" value="${amenityItem.name}"/>
                                </c:if>
                            </c:forEach>
                            <c:url value="/rooms" var="rmAmenityUrl">
                                <c:if test="${not empty filter.keyword}"><c:param name="keyword" value="${filter.keyword}"/></c:if>
                                <c:if test="${filter.areaId != null}"><c:param name="areaId" value="${filter.areaId}"/></c:if>
                                <c:if test="${filter.minPrice != null}"><c:param name="minPrice" value="${filter.minPrice}"/></c:if>
                                <c:if test="${filter.maxPrice != null}"><c:param name="maxPrice" value="${filter.maxPrice}"/></c:if>
                                <c:if test="${filter.minArea != null}"><c:param name="minArea" value="${filter.minArea}"/></c:if>
                                <c:if test="${filter.maxArea != null}"><c:param name="maxArea" value="${filter.maxArea}"/></c:if>
                                <c:if test="${filter.includeRented}"><c:param name="includeRented" value="true"/></c:if>
                                <c:forEach items="${filter.amenityIds}" var="aid">
                                    <c:if test="${aid != selectedAid}"><c:param name="amenityId" value="${aid}"/></c:if>
                                </c:forEach>
                                <c:if test="${not empty filter.sort}"><c:param name="sort" value="${filter.sort}"/></c:if>
                            </c:url>
                            <a href="${rmAmenityUrl}" class="tf-pub-active-chip" aria-label="Xóa lọc tiện nghi <c:out value='${selectedAmenityName}'/>"><span class="tf-sr-only">Xóa lọc </span><c:out value="${selectedAmenityName}"/><span aria-hidden="true"> ×</span></a>
                        </c:forEach>

                        <c:if test="${filter.includeRented}">
                            <c:url value="/rooms" var="rmRentedUrl">
                                <c:if test="${not empty filter.keyword}"><c:param name="keyword" value="${filter.keyword}"/></c:if>
                                <c:if test="${filter.areaId != null}"><c:param name="areaId" value="${filter.areaId}"/></c:if>
                                <c:if test="${filter.minPrice != null}"><c:param name="minPrice" value="${filter.minPrice}"/></c:if>
                                <c:if test="${filter.maxPrice != null}"><c:param name="maxPrice" value="${filter.maxPrice}"/></c:if>
                                <c:if test="${filter.minArea != null}"><c:param name="minArea" value="${filter.minArea}"/></c:if>
                                <c:if test="${filter.maxArea != null}"><c:param name="maxArea" value="${filter.maxArea}"/></c:if>
                                <c:forEach items="${filter.amenityIds}" var="aid"><c:param name="amenityId" value="${aid}"/></c:forEach>
                                <c:if test="${not empty filter.sort}"><c:param name="sort" value="${filter.sort}"/></c:if>
                            </c:url>
                            <a href="${rmRentedUrl}" class="tf-pub-active-chip" aria-label="Bỏ lọc bao gồm phòng đã cho thuê"><span class="tf-sr-only">Xóa lọc </span>Bao gồm phòng đã cho thuê<span aria-hidden="true"> ×</span></a>
                        </c:if>

                        <a href="<c:url value='/rooms'/>" class="tf-text-xs tf-text-muted" style="margin-left: auto; font-weight: 600;">Xóa tất cả</a>
                    </div>
                </c:if>

                <c:choose>
                    <c:when test="${page.total == 0}">
                        <div class="tf-empty-state">
                            <div class="tf-empty-state__icon" aria-hidden="true">
                                <svg width="26" height="26" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2">
                                    <circle cx="11" cy="11" r="8"></circle>
                                    <path d="M21 21l-4.35-4.35"></path>
                                </svg>
                            </div>
                            <h2 class="tf-empty-state__title">Không tìm thấy phòng trọ phù hợp</h2>
                            <p class="tf-empty-state__desc">
                                Hãy thử nới rộng khoảng giá, giảm bớt tiện nghi hoặc chọn tất cả khu vực tại Đà Nẵng.
                            </p>
                            <a class="tf-btn tf-btn--primary" href="<c:url value='/rooms'/>">Xem tất cả phòng</a>
                        </div>
                    </c:when>

                    <c:when test="${empty rooms}">
                        <div class="tf-empty-state">
                            <div class="tf-empty-state__icon" aria-hidden="true">
                                <svg width="26" height="26" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2">
                                    <path d="M3 12h18"></path>
                                    <path d="M3 6h18"></path>
                                    <path d="M3 18h10"></path>
                                </svg>
                            </div>
                            <h2 class="tf-empty-state__title">Trang <c:out value="${filter.page}"/> không có dữ liệu</h2>
                            <p class="tf-empty-state__desc">
                                Bộ lọc hiện có <c:out value="${page.total}"/> phòng phù hợp trải trên <c:out value="${totalPagesText}"/> trang.
                            </p>
                            <tf:search-page-link filter="${filter}" target="${1}" label="Về trang 1" cssClass="tf-btn tf-btn--primary"/>
                        </div>
                    </c:when>

                    <c:otherwise>
                        <div class="tf-pub-room-list">
                            <c:forEach items="${rooms}" var="card">
                                <tf:room-card card="${card}" layout="row" returnTo="search" filter="${filter}" pageNo="${page.pageNo}"/>
                            </c:forEach>
                        </div>
                    </c:otherwise>
                </c:choose>

                <c:if test="${page.total > 0 and (totalPagesNum > 1 or page.pageNo > 1)}">
                    <nav class="tf-pub-pagination" aria-label="Phân trang phòng trọ">
                        <c:if test="${page.pageNo > 1}">
                            <tf:search-page-link filter="${filter}" target="${page.pageNo - 1}" label="Trang trước" ariaLabel="Trang trước"/>
                        </c:if>

                        <c:forEach begin="1" end="${totalPagesNum}" var="pNum">
                            <c:if test="${pNum == 1 or pNum == totalPagesNum or (pNum >= page.pageNo - 2 and pNum <= page.pageNo + 2)}">
                                <tf:search-page-link filter="${filter}" target="${pNum}" label="${pNum}" current="${pNum == page.pageNo}" ariaLabel="Trang ${pNum}"/>
                            </c:if>
                        </c:forEach>

                        <c:if test="${page.pageNo * page.pageSize < page.total}">
                            <tf:search-page-link filter="${filter}" target="${page.pageNo + 1}" label="Trang sau" ariaLabel="Trang sau"/>
                        </c:if>
                    </nav>
                </c:if>
            </div>
        </div>
    </section>
</main>

<jsp:include page="/WEB-INF/views/layout/footer.jsp"/>
<script defer src="<c:url value='/assets/js/public.js'/>"></script>
</body>
</html>
