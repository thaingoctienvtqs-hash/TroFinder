<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" session="false" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%@ taglib prefix="fn" uri="jakarta.tags.functions" %>
<%@ taglib prefix="tf" tagdir="/WEB-INF/tags" %>
<c:set var="useWorkspaceJs" value="true" scope="request"/>
<c:set var="edit" value="${room.id > 0}"/>
<c:set var="existingImageCount" value="${empty images ? 0 : fn:length(images)}"/>
<c:url var="formAction" value="${edit ? '/user/rooms/edit' : '/user/rooms/create'}"/>
<tf:user-page title="${edit ? 'Sửa tin phòng' : 'Đăng tin phòng'}"
              marker="room-form"
              subtitle="${edit ? 'Cập nhật thông tin chi tiết và hình ảnh phòng trọ của bạn.' : 'Điền đầy đủ thông tin phòng trọ tại Đà Nẵng để gửi kiểm duyệt.'}">

    <div class="tf-between">
        <a class="tf-btn tf-btn--secondary tf-btn--sm" href="<c:url value='/user/rooms'/>">
            <svg width="15" height="15" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2.2" aria-hidden="true">
                <path d="M19 12H5"></path>
                <path d="M12 19l-7-7 7-7"></path>
            </svg>
            Về danh sách tin
        </a>
        <c:if test="${edit}">
            <span class="tf-badge tf-badge--neutral">Mã tin #<c:out value="${room.id}"/> · Phiên bản <c:out value="${room.contentRevision}"/></span>
        </c:if>
    </div>

    <c:if test="${edit and room.approvalStatus == 'APPROVED'}">
        <div class="tf-alert tf-alert--warning" role="note">
            <svg class="tf-alert__icon" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" aria-hidden="true">
                <circle cx="12" cy="12" r="10"></circle>
                <line x1="12" y1="8" x2="12" y2="12"></line>
                <line x1="12" y1="16" x2="12.01" y2="16"></line>
            </svg>
            <div class="tf-alert__body">
                <span class="tf-alert__title">Lưu ý khi chỉnh sửa tin đã duyệt</span>
                Mọi cập nhật nội dung, tải thêm ảnh, xóa ảnh hoặc đổi ảnh bìa sẽ đưa tin trở về trạng thái <strong>Chờ duyệt</strong> để quản trị viên kiểm tra lại.
            </div>
        </div>
    </c:if>

    <c:if test="${edit and room.approvalStatus == 'REJECTED' and not empty room.rejectReason}">
        <div class="tf-alert tf-alert--danger" role="note">
            <svg class="tf-alert__icon" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" aria-hidden="true">
                <circle cx="12" cy="12" r="10"></circle>
                <line x1="15" y1="9" x2="9" y2="15"></line>
                <line x1="9" y1="9" x2="15" y2="15"></line>
            </svg>
            <div class="tf-alert__body">
                <span class="tf-alert__title">Tin cần bổ sung trước khi gửi duyệt lại</span>
                <c:out value="${room.rejectReason}"/>
            </div>
        </div>
    </c:if>

    <tf:user-field-errors/>

    <form method="post"
          action="<c:out value='${formAction}'/>"
          enctype="multipart/form-data"
          class="tf-card tf-card--padded tf-stack-md"
          data-tf-room-form="${edit ? 'edit' : 'create'}">
        <input type="hidden" name="csrfToken" value="<c:out value='${requestScope.csrfToken}'/>">
        <c:if test="${edit}">
            <input type="hidden" name="id" value="${room.id}">
            <input type="hidden" name="contentRevision" value="${room.contentRevision}">
        </c:if>

        <section class="tf-room-form-section">
            <div class="tf-room-form-section__head">
                <h3 class="tf-room-form-section__title">1. Thông tin cơ bản</h3>
                <span class="tf-room-form-section__hint">Tiêu đề rõ ràng giúp người thuê tìm thấy phòng nhanh hơn</span>
            </div>

            <div class="tf-form-grid-2">
                <div class="tf-field ${not empty requestScope.fieldErrors['title'] ? 'tf-field--invalid' : ''}">
                    <label class="tf-label" for="room-title">Tiêu đề tin đăng <span class="tf-label__required">*</span></label>
                    <input id="room-title" class="tf-input" name="title" maxlength="150"
                           value="<c:out value='${room.title}'/>"
                           placeholder="Ví dụ: Phòng trọ gần ĐH Bách khoa có gác lửng"
                           <c:if test="${not empty requestScope.fieldErrors['title']}">aria-invalid="true"</c:if> required>
                    <c:if test="${not empty requestScope.fieldErrors['title']}">
                        <span class="tf-field-error"><c:out value="${requestScope.fieldErrors['title']}"/></span>
                    </c:if>
                </div>

                <div class="tf-field ${not empty requestScope.fieldErrors['areaId'] ? 'tf-field--invalid' : ''}">
                    <label class="tf-label" for="room-area">Khu vực <span class="tf-label__required">*</span></label>
                    <select id="room-area" class="tf-select" name="areaId"
                            <c:if test="${not empty requestScope.fieldErrors['areaId']}">aria-invalid="true"</c:if> required>
                        <option value="">Chọn khu vực tại Đà Nẵng</option>
                        <c:forEach var="area" items="${areas}">
                            <option value="${area.id}" ${area.id == room.areaId ? 'selected' : ''}><c:out value="${area.name}"/></option>
                        </c:forEach>
                    </select>
                    <c:if test="${not empty requestScope.fieldErrors['areaId']}">
                        <span class="tf-field-error"><c:out value="${requestScope.fieldErrors['areaId']}"/></span>
                    </c:if>
                </div>
            </div>

            <div class="tf-field ${not empty requestScope.fieldErrors['description'] ? 'tf-field--invalid' : ''}">
                <label class="tf-label" for="room-description">Mô tả chi tiết <span class="tf-label__required">*</span></label>
                <textarea id="room-description" class="tf-textarea" name="description" rows="5"
                          placeholder="Mô tả nội thất, giờ giấc, chi phí điện nước, chỗ để xe và điều kiện thuê phòng..."
                          <c:if test="${not empty requestScope.fieldErrors['description']}">aria-invalid="true"</c:if> required><c:out value="${room.description}"/></textarea>
                <c:if test="${not empty requestScope.fieldErrors['description']}">
                    <span class="tf-field-error"><c:out value="${requestScope.fieldErrors['description']}"/></span>
                </c:if>
            </div>
        </section>

        <section class="tf-room-form-section">
            <div class="tf-room-form-section__head">
                <h3 class="tf-room-form-section__title">2. Giá thuê &amp; Diện tích</h3>
                <span class="tf-room-form-section__hint">Nhập giá hàng tháng theo đồng Việt Nam (VND)</span>
            </div>

            <div class="tf-form-grid-2">
                <div class="tf-field ${not empty requestScope.fieldErrors['price'] ? 'tf-field--invalid' : ''}">
                    <label class="tf-label" for="room-price">Giá thuê (đ/tháng) <span class="tf-label__required">*</span></label>
                    <input id="room-price" class="tf-input" name="price" type="number" min="1" max="2147483647"
                           value="${room.price > 0 ? room.price : ''}"
                           placeholder="Ví dụ: 2500000"
                           <c:if test="${not empty requestScope.fieldErrors['price']}">aria-invalid="true"</c:if> required>
                    <span id="room-price-preview" class="tf-help">Nhập giá thuê hàng tháng bằng đồng (Ví dụ: 2500000).</span>
                    <c:if test="${not empty requestScope.fieldErrors['price']}">
                        <span class="tf-field-error"><c:out value="${requestScope.fieldErrors['price']}"/></span>
                    </c:if>
                </div>

                <div class="tf-field ${not empty requestScope.fieldErrors['areaM2'] ? 'tf-field--invalid' : ''}">
                    <label class="tf-label" for="room-area-m2">Diện tích (m²) <span class="tf-label__required">*</span></label>
                    <input id="room-area-m2" class="tf-input" name="areaM2" type="number" min="0.1" max="9999.9" step="0.1"
                           value="<c:out value='${room.areaM2}'/>"
                           placeholder="Ví dụ: 24.5"
                           <c:if test="${not empty requestScope.fieldErrors['areaM2']}">aria-invalid="true"</c:if> required>
                    <span class="tf-help">Nhập số từ 0,1 đến 9.999,9 m².</span>
                    <c:if test="${not empty requestScope.fieldErrors['areaM2']}">
                        <span class="tf-field-error"><c:out value="${requestScope.fieldErrors['areaM2']}"/></span>
                    </c:if>
                </div>
            </div>
        </section>

        <section class="tf-room-form-section">
            <div class="tf-room-form-section__head">
                <h3 class="tf-room-form-section__title">3. Địa chỉ &amp; Liên hệ</h3>
                <span class="tf-room-form-section__hint">Số điện thoại đầy đủ chỉ hiển thị với thành viên đã đăng nhập</span>
            </div>

            <div class="tf-form-grid-2">
                <div class="tf-field ${not empty requestScope.fieldErrors['address'] ? 'tf-field--invalid' : ''}">
                    <label class="tf-label" for="room-address">Địa chỉ phòng trọ <span class="tf-label__required">*</span></label>
                    <input id="room-address" class="tf-input" name="address" maxlength="255"
                           value="<c:out value='${room.address}'/>"
                           placeholder="Số nhà, tên đường, phường..."
                           <c:if test="${not empty requestScope.fieldErrors['address']}">aria-invalid="true"</c:if> required>
                    <c:if test="${not empty requestScope.fieldErrors['address']}">
                        <span class="tf-field-error"><c:out value="${requestScope.fieldErrors['address']}"/></span>
                    </c:if>
                </div>

                <div class="tf-field ${not empty requestScope.fieldErrors['contactPhone'] ? 'tf-field--invalid' : ''}">
                    <label class="tf-label" for="room-phone">Số điện thoại liên hệ <span class="tf-label__required">*</span></label>
                    <input id="room-phone" class="tf-input" name="contactPhone" type="tel" maxlength="32"
                           value="<c:out value='${room.contactPhone}'/>"
                           placeholder="Ví dụ: 0905123456"
                           <c:if test="${not empty requestScope.fieldErrors['contactPhone']}">aria-invalid="true"</c:if> required>
                    <c:if test="${not empty requestScope.fieldErrors['contactPhone']}">
                        <span class="tf-field-error"><c:out value="${requestScope.fieldErrors['contactPhone']}"/></span>
                    </c:if>
                </div>
            </div>
        </section>

        <section class="tf-room-form-section">
            <div class="tf-room-form-section__head">
                <h3 class="tf-room-form-section__title">4. Tiện nghi đi kèm</h3>
                <span class="tf-room-form-section__hint">Chọn các tiện nghi có sẵn tại phòng</span>
            </div>

            <div class="tf-amenity-check-grid">
                <c:forEach var="amenity" items="${amenities}">
                    <label class="tf-amenity-check-pill">
                        <input type="checkbox" name="amenityId" value="${amenity.id}" ${selectedAmenityIds.contains(amenity.id) ? 'checked' : ''}>
                        <span><c:out value="${amenity.name}"/></span>
                    </label>
                </c:forEach>
            </div>
            <c:if test="${not empty requestScope.fieldErrors['amenityId']}">
                <span class="tf-field-error"><c:out value="${requestScope.fieldErrors['amenityId']}"/></span>
            </c:if>
        </section>

        <section class="tf-room-form-section">
            <div class="tf-room-form-section__head">
                <h3 class="tf-room-form-section__title">5. Thêm ảnh mới (JPG / PNG)</h3>
                <span class="tf-room-form-section__hint">
                    Hiện có <c:out value="${existingImageCount}"/> / 5 ảnh · tối đa 5 MB mỗi ảnh
                </span>
            </div>

            <div class="tf-upload-drop" data-tf-upload-zone data-existing-count="${existingImageCount}">
                <div class="tf-upload-drop__head">
                    <div>
                        <label class="tf-label" for="room-images-input">Chọn hoặc kéo thả ảnh phòng vào đây</label>
                        <p class="tf-help" data-tf-upload-count>
                            Có thể tải thêm tối đa <c:out value="${5 - existingImageCount}"/> ảnh định dạng JPG hoặc PNG (≤ 5 MB/ảnh).
                        </p>
                    </div>
                </div>

                <div data-tf-upload-drop>
                    <input id="room-images-input" class="tf-input" name="images" type="file" accept="image/jpeg,image/png" multiple>
                </div>

                <p class="tf-upload-feedback" data-tf-upload-feedback role="status" hidden></p>
                <div class="tf-upload-previews" data-tf-upload-previews hidden></div>
            </div>
            <c:if test="${not empty requestScope.fieldErrors['images']}">
                <span class="tf-field-error"><c:out value="${requestScope.fieldErrors['images']}"/></span>
            </c:if>
        </section>

        <div class="tf-form-actions">
            <button type="submit" class="tf-btn tf-btn--primary">
                <c:out value="${edit ? 'Lưu cập nhật' : 'Đăng tin'}"/>
            </button>
            <a class="tf-btn tf-btn--secondary" href="<c:url value='/user/rooms'/>">Hủy và quay lại</a>
        </div>
    </form>

    <c:if test="${not empty images}">
        <section class="tf-card tf-card--padded tf-stack-md" aria-label="Quản lý ảnh hiện có">
            <div class="tf-room-form-section__head">
                <div>
                    <h3 class="tf-room-form-section__title">Ảnh hiện có (<c:out value="${existingImageCount}"/> / 5)</h3>
                    <p class="tf-room-form-section__hint">
                        Thao tác đặt ảnh bìa hoặc xóa ảnh sẽ cập nhật ngay và tăng phiên bản tin đăng. Nếu bạn vừa sửa nội dung ở trên, hãy lưu tin trước khi đổi ảnh.
                    </p>
                </div>
            </div>

            <div class="tf-existing-images-grid">
                <c:forEach var="image" items="${images}" varStatus="st">
                    <div class="tf-existing-image-card" data-tf-room-image="${image.id}">
                        <c:url var="imageUrl" value="/media">
                            <c:param name="id" value="${image.id}"/>
                        </c:url>
                        <div class="tf-existing-image-card__frame tf-media-frame" data-tf-media-frame>
                            <c:if test="${image.cover}">
                                <span class="tf-badge tf-badge--primary tf-existing-image-card__cover-pill">Ảnh bìa</span>
                            </c:if>
                            <img class="tf-media-img" src="<c:out value='${imageUrl}'/>" alt="Ảnh phòng #<c:out value='${st.count}'/>" width="240" height="150" loading="lazy" data-tf-media-img>
                            <span class="tf-ws-thumb__fallback tf-text-xs">Ảnh #<c:out value="${st.count}"/></span>
                        </div>

                        <div class="tf-existing-image-card__actions">
                            <c:if test="${not image.cover}">
                                <form method="post" action="<c:url value='/user/rooms/images/cover'/>" data-tf-image-action-form>
                                    <input type="hidden" name="csrfToken" value="<c:out value='${requestScope.csrfToken}'/>">
                                    <input type="hidden" name="id" value="${room.id}">
                                    <input type="hidden" name="contentRevision" value="${room.contentRevision}">
                                    <input type="hidden" name="imageId" value="${image.id}">
                                    <button type="submit" class="tf-btn tf-btn--secondary tf-btn--sm tf-btn--full">Đặt ảnh bìa</button>
                                </form>
                            </c:if>
                            <form method="post" action="<c:url value='/user/rooms/images/delete'/>" data-tf-image-action-form>
                                <input type="hidden" name="csrfToken" value="<c:out value='${requestScope.csrfToken}'/>">
                                <input type="hidden" name="id" value="${room.id}">
                                <input type="hidden" name="contentRevision" value="${room.contentRevision}">
                                <input type="hidden" name="imageId" value="${image.id}">
                                <button type="submit" class="tf-btn tf-btn--danger-outline tf-btn--sm tf-btn--full">Xóa ảnh</button>
                            </form>
                        </div>
                    </div>
                </c:forEach>
            </div>
        </section>
    </c:if>
</tf:user-page>
