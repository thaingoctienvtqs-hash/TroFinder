<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" session="false" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%@ taglib prefix="fmt" uri="jakarta.tags.fmt" %>
<%@ taglib prefix="fn" uri="jakarta.tags.functions" %>
<fmt:setLocale value="vi_VN"/>
<c:set var="adminTitle" value="Duyệt và quản lý tin phòng" scope="request"/>
<c:set var="adminSubtitle" value="Kiểm tra thông tin chi tiết, tiện nghi, hình ảnh thực tế và xét duyệt tin phòng trọ." scope="request"/>
<c:set var="pageRoute" value="/admin/rooms" scope="request"/>
<%@ include file="/WEB-INF/views/admin/layout-start.jspf" %>

<nav class="tf-admin-tabs" aria-label="Lọc trạng thái kiểm duyệt">
    <a class="tf-admin-tab ${status == 'PENDING' ? 'is-active' : ''}" href="<c:url value='/admin/rooms?status=PENDING'/>"
       <c:if test="${status == 'PENDING'}">aria-current="page"</c:if>>
        <span>Chờ duyệt</span>
        <c:if test="${status == 'PENDING'}"><span class="tf-admin-tab__count">${page.total}</span></c:if>
    </a>
    <a class="tf-admin-tab ${status == 'APPROVED' ? 'is-active' : ''}" href="<c:url value='/admin/rooms?status=APPROVED'/>"
       <c:if test="${status == 'APPROVED'}">aria-current="page"</c:if>>
        <span>Đã duyệt</span>
        <c:if test="${status == 'APPROVED'}"><span class="tf-admin-tab__count">${page.total}</span></c:if>
    </a>
    <a class="tf-admin-tab ${status == 'REJECTED' ? 'is-active' : ''}" href="<c:url value='/admin/rooms?status=REJECTED'/>"
       <c:if test="${status == 'REJECTED'}">aria-current="page"</c:if>>
        <span>Đã từ chối</span>
        <c:if test="${status == 'REJECTED'}"><span class="tf-admin-tab__count">${page.total}</span></c:if>
    </a>
    <a class="tf-admin-tab ${status == 'ALL' ? 'is-active' : ''}" href="<c:url value='/admin/rooms?status=ALL'/>"
       <c:if test="${status == 'ALL'}">aria-current="page"</c:if>>
        <span>Tất cả tin</span>
        <c:if test="${status == 'ALL'}"><span class="tf-admin-tab__count">${page.total}</span></c:if>
    </a>
</nav>

<c:choose>
    <c:when test="${empty rooms}">
        <div class="tf-empty-state tf-card">
            <div class="tf-empty-state__icon" aria-hidden="true">
                <svg width="24" height="24" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2">
                    <path d="M3 10.5L12 3l9 7.5"></path>
                    <path d="M5 9.5V20h14V9.5"></path>
                </svg>
            </div>
            <h3 class="tf-empty-state__title">Không có tin phòng nào trong mục này</h3>
            <p class="tf-empty-state__desc">
                Chưa có tin phòng nào thuộc trạng thái đang chọn. Bạn có thể chuyển sang tab khác để kiểm tra toàn bộ danh sách.
            </p>
            <c:if test="${status != 'ALL'}">
                <a class="tf-btn tf-btn--secondary tf-btn--sm" href="<c:url value='/admin/rooms?status=ALL'/>">Xem tất cả tin</a>
            </c:if>
        </div>
    </c:when>
    <c:otherwise>
        <div class="tf-admin-room-list">
            <c:forEach var="room" items="${rooms}">
                <c:set var="images" value="${roomImages[room.id]}"/>
                <c:set var="amenities" value="${roomAmenities[room.id]}"/>
                <c:set var="imgCount" value="${empty images ? 0 : fn:length(images)}"/>
                <c:set var="updatedDisplay" value=""/>
                <c:if test="${not empty room.updatedAt}">
                    <c:set var="updatedRaw"><c:out value="${room.updatedAt}"/></c:set>
                    <c:if test="${fn:length(updatedRaw) >= 16}">
                        <c:set var="updatedDisplay" value="${fn:substring(updatedRaw, 8, 10)}/${fn:substring(updatedRaw, 5, 7)}/${fn:substring(updatedRaw, 0, 4)} ${fn:substring(updatedRaw, 11, 16)}"/>
                    </c:if>
                </c:if>

                <article id="room-${room.id}" class="tf-card tf-admin-room-card" data-tf-admin-room="${room.id}">
                    <div class="tf-admin-room-card__top">
                        <div class="tf-admin-room-thumb tf-media-frame" data-tf-media-frame>
                            <c:choose>
                                <c:when test="${not empty room.coverImageId}">
                                    <c:url var="coverUrl" value="/media">
                                        <c:param name="id" value="${room.coverImageId}"/>
                                    </c:url>
                                    <img class="tf-media-img" src="${coverUrl}" alt="Ảnh bìa <c:out value='${room.title}'/>" data-tf-media-img>
                                    <div class="tf-admin-room-thumb__fallback tf-admin-room-thumb__fallback--error" aria-hidden="true">
                                        <svg width="24" height="24" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.7">
                                            <rect x="3" y="5" width="18" height="14" rx="2"></rect>
                                            <circle cx="8.5" cy="10.5" r="1.4"></circle>
                                            <path d="M21 15l-5-5L5 19"></path>
                                        </svg>
                                        <span>Không tải được ảnh</span>
                                    </div>
                                </c:when>
                                <c:otherwise>
                                    <div class="tf-admin-room-thumb__fallback" aria-hidden="true">
                                        <svg width="28" height="28" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.7">
                                            <rect x="3" y="5" width="18" height="14" rx="2"></rect>
                                            <circle cx="8.5" cy="10.5" r="1.4"></circle>
                                            <path d="M21 15l-5-5L5 19"></path>
                                        </svg>
                                        <span>Chưa có ảnh</span>
                                    </div>
                                </c:otherwise>
                            </c:choose>
                            <c:if test="${imgCount > 0}">
                                <span class="tf-admin-room-thumb__count"><c:out value="${imgCount}"/> ảnh</span>
                            </c:if>
                        </div>

                        <div class="tf-admin-room-card__body">
                            <div class="tf-admin-room-badges">
                                <span class="tf-admin-status-group">
                                    <span>Kiểm duyệt:</span>
                                    <c:choose>
                                        <c:when test="${room.approvalStatus == 'APPROVED'}">
                                            <span class="tf-badge tf-badge--success">
                                                <svg width="12" height="12" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2.2" aria-hidden="true">
                                                    <polyline points="20 6 9 17 4 12"></polyline>
                                                </svg>
                                                Đã duyệt
                                            </span>
                                        </c:when>
                                        <c:when test="${room.approvalStatus == 'REJECTED'}">
                                            <span class="tf-badge tf-badge--danger">
                                                <svg width="12" height="12" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2.2" aria-hidden="true">
                                                    <line x1="18" y1="6" x2="6" y2="18"></line>
                                                    <line x1="6" y1="6" x2="18" y2="18"></line>
                                                </svg>
                                                Đã từ chối
                                            </span>
                                        </c:when>
                                        <c:otherwise>
                                            <span class="tf-badge tf-badge--primary">
                                                <svg width="12" height="12" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2.2" aria-hidden="true">
                                                    <circle cx="12" cy="12" r="9"></circle>
                                                    <polyline points="12 7 12 12 15 15"></polyline>
                                                </svg>
                                                Chờ duyệt
                                            </span>
                                        </c:otherwise>
                                    </c:choose>
                                </span>

                                <span class="tf-admin-status-group">
                                    <span>Tình trạng phòng:</span>
                                    <c:choose>
                                        <c:when test="${room.availability == 'AVAILABLE'}">
                                            <span class="tf-badge tf-badge--success">Còn phòng</span>
                                        </c:when>
                                        <c:otherwise>
                                            <span class="tf-badge tf-badge--accent">Đã cho thuê</span>
                                        </c:otherwise>
                                    </c:choose>
                                </span>

                                <c:if test="${not empty updatedDisplay}">
                                    <span class="tf-text-xs tf-text-subtle">Cập nhật <c:out value="${updatedDisplay}"/></span>
                                </c:if>
                            </div>

                            <h3 class="tf-admin-room-title"><c:out value="${room.title}"/></h3>

                            <div class="tf-admin-room-specs">
                                <span class="tf-admin-room-price">
                                    <fmt:formatNumber value="${room.price}" type="number" groupingUsed="true"/> đ/tháng
                                </span>
                                <span><fmt:formatNumber value="${room.areaM2}" type="number" groupingUsed="true" minFractionDigits="0" maxFractionDigits="2"/> m²</span>
                                <span>Khu vực: <strong><c:out value="${room.areaName}"/></strong></span>
                                <span>Chủ tin: <strong><c:out value="${room.ownerName}"/></strong></span>
                            </div>

                            <p class="tf-admin-room-address">
                                <svg width="15" height="15" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" aria-hidden="true">
                                    <path d="M12 22s-7-5.5-7-12a7 7 0 0 1 14 0c0 6.5-7 12-7 12z"></path>
                                    <circle cx="12" cy="10" r="2.5"></circle>
                                </svg>
                                <span><c:out value="${room.address}"/></span>
                            </p>

                            <c:if test="${not empty room.rejectReason}">
                                <p class="tf-ws-reject-note">
                                    <strong>Lý do từ chối:</strong> <c:out value="${room.rejectReason}"/>
                                </p>
                            </c:if>
                        </div>
                    </div>

                    <details class="tf-admin-preview-details" data-tf-admin-preview>
                        <summary class="tf-admin-preview-summary">
                            <span>Xem nội dung chi tiết, tiện nghi &amp; album (<c:out value="${imgCount}"/> ảnh)</span>
                            <svg class="tf-admin-preview-summary__chevron" width="18" height="18" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" aria-hidden="true">
                                <polyline points="6 9 12 15 18 9"></polyline>
                            </svg>
                        </summary>
                        <div class="tf-admin-preview-content">
                            <div>
                                <h4 class="tf-admin-preview-block__title">Địa chỉ</h4>
                                <p class="tf-text-sm"><c:out value="${room.address}"/></p>
                            </div>
                            <div>
                                <h4 class="tf-admin-preview-block__title">Mô tả chi tiết</h4>
                                <p class="tf-admin-desc"><c:out value="${room.description}"/></p>
                            </div>
                            <div>
                                <h4 class="tf-admin-preview-block__title">Tiện nghi đi kèm</h4>
                                <c:choose>
                                    <c:when test="${empty amenities}">
                                        <p class="tf-text-sm tf-text-muted">Chưa có tiện nghi nào được chọn.</p>
                                    </c:when>
                                    <c:otherwise>
                                        <div class="tf-admin-amenity-chips">
                                            <c:forEach var="amenity" items="${amenities}">
                                                <span class="tf-badge tf-badge--neutral"><c:out value="${amenity.name}"/></span>
                                            </c:forEach>
                                        </div>
                                    </c:otherwise>
                                </c:choose>
                            </div>
                            <div>
                                <h4 class="tf-admin-preview-block__title">Album ảnh phòng trọ</h4>
                                <c:choose>
                                    <c:when test="${empty images}">
                                        <p class="tf-text-sm tf-text-muted">Tin đăng chưa có ảnh đính kèm.</p>
                                    </c:when>
                                    <c:otherwise>
                                        <div class="tf-admin-gallery-grid">
                                            <c:forEach var="image" items="${images}" varStatus="loop">
                                                <c:url var="imageUrl" value="/media">
                                                    <c:param name="id" value="${image.id}"/>
                                                </c:url>
                                                <a class="tf-admin-gallery-card tf-media-frame"
                                                   href="${imageUrl}"
                                                   data-tf-media-frame
                                                   data-tf-admin-image="${image.id}"
                                                   data-tf-lightbox-trigger
                                                   data-tf-room-id="${room.id}"
                                                   data-tf-room-title="<c:out value='${room.title}'/>"
                                                   aria-label="Mở ảnh ${loop.index + 1} của <c:out value='${room.title}'/>">
                                                    <img class="tf-media-img" src="${imageUrl}"
                                                         alt="Ảnh ${loop.index + 1} - <c:out value='${room.title}'/>"
                                                         loading="lazy" data-tf-media-img>
                                                    <c:if test="${image.cover}">
                                                        <span class="tf-admin-gallery-card__badge">Ảnh bìa</span>
                                                    </c:if>
                                                    <span class="tf-admin-gallery-card__fallback" aria-hidden="true">Mở ảnh #<c:out value="${loop.index + 1}"/></span>
                                                </a>
                                            </c:forEach>
                                        </div>
                                    </c:otherwise>
                                </c:choose>
                            </div>
                        </div>
                    </details>

                    <div class="tf-admin-room-actions">
                        <c:if test="${room.approvalStatus == 'PENDING'}">
                            <form method="post" action="<c:url value='/admin/rooms/approve'/>">
                                <input type="hidden" name="csrfToken" value="<c:out value='${requestScope.csrfToken}'/>">
                                <input type="hidden" name="id" value="${room.id}">
                                <input type="hidden" name="contentRevision" value="${room.contentRevision}">
                                <button type="submit" class="tf-btn tf-btn--primary tf-btn--sm">
                                    <svg width="15" height="15" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2.2" aria-hidden="true">
                                        <polyline points="20 6 9 17 4 12"></polyline>
                                    </svg>
                                    Duyệt hiển thị
                                </button>
                            </form>

                            <c:set var="showRejectError" value="${rejectedRoomId == room.id}"/>
                            <details class="tf-confirm-disclosure" data-tf-confirm-disclosure
                                     <c:if test="${showRejectError}">open</c:if>>
                                <summary class="tf-btn tf-btn--secondary tf-btn--sm">Từ chối tin</summary>
                                <div class="tf-confirm-disclosure__panel tf-admin-reject-panel" role="group" aria-label="Biểu mẫu từ chối tin">
                                    <form method="post" action="<c:url value='/admin/rooms/reject'/>" class="tf-form">
                                        <input type="hidden" name="csrfToken" value="<c:out value='${requestScope.csrfToken}'/>">
                                        <input type="hidden" name="id" value="${room.id}">
                                        <input type="hidden" name="contentRevision" value="${showRejectError ? rejectRevision : room.contentRevision}">
                                        <input type="hidden" name="listStatus" value="<c:out value='${status}'/>">
                                        <input type="hidden" name="listPage" value="${page.pageNo}">
                                        <div class="tf-field">
                                            <label class="tf-label" for="reject-reason-${room.id}">
                                                Lý do từ chối <span class="tf-label__required">*</span>
                                            </label>
                                            <textarea id="reject-reason-${room.id}" class="tf-textarea" name="reason"
                                                      rows="3" maxlength="500" data-tf-char-input
                                                      <c:if test="${showRejectError}">aria-invalid="true" aria-describedby="reject-error-${room.id}" autofocus</c:if>
                                                      placeholder="Nêu rõ lý do cần bổ sung hoặc chỉnh sửa (tối đa 500 ký tự)..."><c:if test="${showRejectError}"><c:out value="${rejectReasonInput}"/></c:if></textarea>
                                            <span class="tf-admin-char-counter" data-tf-char-count>${showRejectError ? rejectReasonLength : 0} / 500 ký tự</span>
                                            <c:if test="${showRejectError}">
                                                <p id="reject-error-${room.id}" class="tf-alert tf-alert--danger" role="alert"
                                                   data-tf-field-error="reason"><c:out value="${rejectReasonError}"/></p>
                                            </c:if>
                                        </div>
                                        <div class="tf-confirm-disclosure__btns">
                                            <button type="submit" class="tf-btn tf-btn--danger-outline tf-btn--sm">Xác nhận từ chối</button>
                                            <button type="button" class="tf-btn tf-btn--ghost tf-btn--sm" data-tf-confirm-cancel>Hủy</button>
                                        </div>
                                    </form>
                                </div>
                            </details>
                        </c:if>

                        <details class="tf-confirm-disclosure" data-tf-confirm-disclosure>
                            <summary class="tf-btn tf-btn--danger-outline tf-btn--sm">Xóa tin</summary>
                            <div class="tf-confirm-disclosure__panel" role="group" aria-label="Xác nhận xóa vĩnh viễn tin phòng">
                                <p class="tf-confirm-disclosure__text">
                                    Xóa vĩnh viễn tin <strong><c:out value="${room.title}"/></strong>? Hành động này không thể khôi phục và sẽ xóa toàn bộ ảnh liên quan.
                                </p>
                                <div class="tf-confirm-disclosure__btns">
                                    <form method="post" action="<c:url value='/admin/rooms/delete'/>">
                                        <input type="hidden" name="csrfToken" value="<c:out value='${requestScope.csrfToken}'/>">
                                        <input type="hidden" name="id" value="${room.id}">
                                        <button type="submit" class="tf-btn tf-btn--danger-outline tf-btn--sm">Xác nhận xóa vĩnh viễn</button>
                                    </form>
                                    <button type="button" class="tf-btn tf-btn--ghost tf-btn--sm" data-tf-confirm-cancel>Hủy</button>
                                </div>
                            </div>
                        </details>
                    </div>
                </article>
            </c:forEach>
        </div>
    </c:otherwise>
</c:choose>

<div id="tf-admin-lightbox" class="tf-admin-lightbox" role="dialog" aria-modal="true" aria-labelledby="tf-admin-lightbox-title" hidden>
    <div class="tf-admin-lightbox__dialog">
        <div class="tf-admin-lightbox__head">
            <h3 id="tf-admin-lightbox-title" class="tf-admin-lightbox__title" data-tf-lightbox-title>Ảnh phòng trọ</h3>
            <button type="button" class="tf-btn tf-btn--secondary tf-btn--sm" data-tf-lightbox-close aria-label="Đóng cửa sổ xem ảnh">Đóng</button>
        </div>
        <div class="tf-admin-lightbox__stage" data-tf-lightbox-stage>
            <img class="tf-admin-lightbox__img" src="" alt="" data-tf-lightbox-img>
            <p class="tf-admin-lightbox__fallback">Không thể hiển thị ảnh trực tiếp. Bạn có thể mở ảnh gốc ở liên kết bên dưới.</p>
        </div>
        <div class="tf-admin-lightbox__foot">
            <div class="tf-admin-lightbox__nav">
                <button type="button" class="tf-btn tf-btn--secondary tf-btn--sm" data-tf-lightbox-prev>Ảnh trước</button>
                <span class="tf-text-xs tf-text-muted" data-tf-lightbox-counter>Ảnh 1 / 1</span>
                <button type="button" class="tf-btn tf-btn--secondary tf-btn--sm" data-tf-lightbox-next>Ảnh sau</button>
            </div>
            <a class="tf-btn tf-btn--ghost tf-btn--sm" href="#" target="_blank" rel="noopener noreferrer" data-tf-lightbox-raw>Mở ảnh gốc</a>
        </div>
    </div>
</div>

<%@ include file="/WEB-INF/views/admin/pagination.jspf" %>
<%@ include file="/WEB-INF/views/admin/layout-end.jspf" %>
