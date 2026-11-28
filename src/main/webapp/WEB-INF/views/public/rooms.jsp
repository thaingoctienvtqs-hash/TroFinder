<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" session="false" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%@ taglib prefix="tf" tagdir="/WEB-INF/tags" %>
<c:set var="pageTitle" value="Tìm phòng trọ | TroFinder" scope="request"/>
<!doctype html>
<html lang="vi">
<head><jsp:include page="/WEB-INF/views/layout/head.jsp"/></head>
<body data-tf-page="rooms">
<jsp:include page="/WEB-INF/views/layout/header.jsp"/>
<main id="main-content" class="tf-main tf-section">
    <div class="tf-container">
        <h1>Tìm phòng trọ</h1>
        <form method="get" action="<c:url value='/rooms'/>" class="tf-card">
            <div class="tf-grid tf-grid--3">
                <div class="tf-field">
                    <label for="keyword" class="tf-label">Từ khóa</label>
                    <input id="keyword" name="keyword" class="tf-input" maxlength="255" value="<c:out value='${filter.keyword}'/>">
                </div>
                <div class="tf-field">
                    <label for="area-id" class="tf-label">Khu vực</label>
                    <select id="area-id" name="areaId" class="tf-select">
                        <option value="">Tất cả khu vực</option>
                        <c:forEach var="area" items="${areas}">
                            <option value="${area.id}" ${filter.areaId == area.id ? 'selected' : ''}><c:out value="${area.name}"/></option>
                        </c:forEach>
                    </select>
                </div>
                <div class="tf-field">
                    <label for="sort" class="tf-label">Sắp xếp</label>
                    <select id="sort" name="sort" class="tf-select">
                        <option value="newest" ${filter.sort == 'newest' ? 'selected' : ''}>Mới nhất</option>
                        <option value="price_asc" ${filter.sort == 'price_asc' ? 'selected' : ''}>Giá tăng dần</option>
                        <option value="price_desc" ${filter.sort == 'price_desc' ? 'selected' : ''}>Giá giảm dần</option>
                        <option value="area_desc" ${filter.sort == 'area_desc' ? 'selected' : ''}>Diện tích giảm dần</option>
                    </select>
                </div>
                <div class="tf-field">
                    <label for="min-price" class="tf-label">Giá từ (đ/tháng)</label>
                    <input id="min-price" name="minPrice" class="tf-input" type="number" min="0" value="<c:out value='${filter.minPrice}'/>">
                </div>
                <div class="tf-field">
                    <label for="max-price" class="tf-label">Giá đến (đ/tháng)</label>
                    <input id="max-price" name="maxPrice" class="tf-input" type="number" min="0" value="<c:out value='${filter.maxPrice}'/>">
                </div>
                <div class="tf-field">
                    <label for="min-area" class="tf-label">Diện tích từ (m²)</label>
                    <input id="min-area" name="minArea" class="tf-input" type="number" min="0" max="9999.9" step="0.1" value="<c:out value='${filter.minArea}'/>">
                </div>
                <div class="tf-field">
                    <label for="max-area" class="tf-label">Diện tích đến (m²)</label>
                    <input id="max-area" name="maxArea" class="tf-input" type="number" min="0" max="9999.9" step="0.1" value="<c:out value='${filter.maxArea}'/>">
                </div>
            </div>
            <fieldset class="tf-mt-4">
                <legend>Tiện nghi</legend>
                <div class="tf-cluster">
                    <c:forEach var="amenity" items="${amenities}">
                        <c:set var="selected" value="${false}"/>
                        <c:forEach var="id" items="${filter.amenityIds}">
                            <c:if test="${id == amenity.id}"><c:set var="selected" value="${true}"/></c:if>
                        </c:forEach>
                        <label class="tf-checkbox">
                            <input type="checkbox" name="amenityId" value="${amenity.id}" ${selected ? 'checked' : ''}>
                            <c:out value="${amenity.name}"/>
                        </label>
                    </c:forEach>
                </div>
            </fieldset>
            <label class="tf-checkbox tf-mt-4">
                <input type="checkbox" name="includeRented" value="true" ${filter.includeRented ? 'checked' : ''}>
                Hiển thị cả phòng đã cho thuê
            </label>
            <div class="tf-cluster tf-mt-4">
                <button type="submit" class="tf-btn tf-btn--primary">Áp dụng bộ lọc</button>
                <a href="<c:url value='/rooms'/>">Đặt lại</a>
            </div>
        </form>

        <section aria-labelledby="result-heading" class="tf-mt-4">
            <h2 id="result-heading">Kết quả tìm kiếm</h2>
            <p data-tf-result-total="${page.total}"><c:out value="${page.total}"/> phòng phù hợp</p>
            <c:choose>
                <c:when test="${empty rooms}">
                    <p class="tf-empty-state">Không có phòng trên trang này.</p>
                </c:when>
                <c:otherwise>
                    <div class="tf-grid tf-grid--3">
                        <c:forEach var="card" items="${rooms}"><tf:room-card card="${card}"/></c:forEach>
                    </div>
                </c:otherwise>
            </c:choose>
            <c:if test="${page.pageNo > 1 || page.total > page.pageSize}">
                <nav class="tf-cluster tf-mt-4" aria-label="Phân trang phòng trọ">
                    <c:if test="${page.pageNo > 1}">
                        <tf:search-page-link filter="${filter}" target="${page.pageNo - 1}" label="Trang trước"/>
                    </c:if>
                    <span>Trang <c:out value="${page.pageNo}"/></span>
                    <c:if test="${page.total > page.pageNo * page.pageSize}">
                        <tf:search-page-link filter="${filter}" target="${page.pageNo + 1}" label="Trang sau"/>
                    </c:if>
                </nav>
            </c:if>
        </section>
    </div>
</main>
<jsp:include page="/WEB-INF/views/layout/footer.jsp"/>
</body>
</html>
