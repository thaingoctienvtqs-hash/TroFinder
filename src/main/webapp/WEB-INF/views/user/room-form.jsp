<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" session="false" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%@ taglib prefix="tf" tagdir="/WEB-INF/tags" %>
<c:set var="edit" value="${room.id > 0}"/>
<c:url var="formAction" value="${edit ? '/user/rooms/edit' : '/user/rooms/create'}"/>
<tf:user-page title="${edit ? 'Sửa tin phòng' : 'Đăng tin phòng'}" marker="room-form">
    <tf:user-field-errors/>
    <form method="post" action="<c:out value='${formAction}'/>" enctype="multipart/form-data" class="tf-card tf-stack-md">
        <input type="hidden" name="csrfToken" value="<c:out value='${requestScope.csrfToken}'/>">
        <c:if test="${edit}">
            <input type="hidden" name="id" value="${room.id}">
            <input type="hidden" name="contentRevision" value="${room.contentRevision}">
        </c:if>
        <label class="tf-field">Tiêu đề
            <input class="tf-input" name="title" maxlength="150" value="<c:out value='${room.title}'/>" required>
        </label>
        <label class="tf-field">Mô tả
            <textarea class="tf-input" name="description" rows="5" required><c:out value="${room.description}"/></textarea>
        </label>
        <label class="tf-field">Khu vực
            <select class="tf-select" name="areaId" required>
                <option value="">Chọn khu vực</option>
                <c:forEach var="area" items="${areas}">
                    <option value="${area.id}" ${area.id == room.areaId ? 'selected' : ''}><c:out value="${area.name}"/></option>
                </c:forEach>
            </select>
        </label>
        <label class="tf-field">Giá thuê (đ/tháng)
            <input class="tf-input" name="price" type="number" min="1" max="2147483647"
                   value="${room.price > 0 ? room.price : ''}" required>
        </label>
        <label class="tf-field">Diện tích (m²)
            <input class="tf-input" name="areaM2" type="number" min="0.1" max="9999.9" step="0.1"
                   value="<c:out value='${room.areaM2}'/>" required>
        </label>
        <label class="tf-field">Địa chỉ
            <input class="tf-input" name="address" maxlength="255" value="<c:out value='${room.address}'/>" required>
        </label>
        <label class="tf-field">Số liên hệ
            <input class="tf-input" name="contactPhone" type="tel" maxlength="32"
                   value="<c:out value='${room.contactPhone}'/>" required>
        </label>
        <fieldset class="tf-stack-sm">
            <legend>Tiện nghi</legend>
            <c:forEach var="amenity" items="${amenities}">
                <label class="tf-checkbox">
                    <input type="checkbox" name="amenityId" value="${amenity.id}" ${selectedAmenityIds.contains(amenity.id) ? 'checked' : ''}>
                    <c:out value="${amenity.name}"/>
                </label>
            </c:forEach>
        </fieldset>
        <label class="tf-field">Thêm ảnh JPEG/PNG, tối đa 5 ảnh mỗi phòng, 5 MiB mỗi ảnh
            <input class="tf-input" name="images" type="file" accept="image/jpeg,image/png" multiple>
        </label>
        <button type="submit" class="tf-btn tf-btn--primary">Lưu tin</button>
    </form>
    <c:if test="${not empty images}">
        <section class="tf-card tf-stack-md" aria-label="Ảnh hiện có">
            <c:forEach var="image" items="${images}">
                <div class="tf-cluster" data-tf-room-image="${image.id}">
                    <c:url var="imageUrl" value="/media"><c:param name="id" value="${image.id}"/></c:url>
                    <img src="<c:out value='${imageUrl}'/>" alt="Ảnh phòng" width="128" height="96" loading="lazy">
                    <c:choose>
                        <c:when test="${image.cover}"><span>Ảnh bìa</span></c:when>
                        <c:otherwise>
                            <form method="post" action="<c:url value='/user/rooms/images/cover'/>">
                                <input type="hidden" name="csrfToken" value="<c:out value='${requestScope.csrfToken}'/>">
                                <input type="hidden" name="id" value="${room.id}">
                                <input type="hidden" name="contentRevision" value="${room.contentRevision}">
                                <input type="hidden" name="imageId" value="${image.id}">
                                <button type="submit" class="tf-btn tf-btn--secondary">Đặt ảnh bìa</button>
                            </form>
                        </c:otherwise>
                    </c:choose>
                    <form method="post" action="<c:url value='/user/rooms/images/delete'/>">
                        <input type="hidden" name="csrfToken" value="<c:out value='${requestScope.csrfToken}'/>">
                        <input type="hidden" name="id" value="${room.id}">
                        <input type="hidden" name="contentRevision" value="${room.contentRevision}">
                        <input type="hidden" name="imageId" value="${image.id}">
                        <button type="submit" class="tf-btn tf-btn--danger-outline">Xóa ảnh</button>
                    </form>
                </div>
            </c:forEach>
        </section>
    </c:if>
    <a href="<c:url value='/user/rooms'/>">Về danh sách tin</a>
</tf:user-page>
