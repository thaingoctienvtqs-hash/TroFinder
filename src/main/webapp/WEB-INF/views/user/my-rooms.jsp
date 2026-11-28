<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" session="false" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%@ taglib prefix="fmt" uri="jakarta.tags.fmt" %>
<%@ taglib prefix="fn" uri="jakarta.tags.functions" %>
<%@ taglib prefix="tf" tagdir="/WEB-INF/tags" %>
<fmt:setLocale value="vi_VN"/>
<c:set var="useWorkspaceJs" value="true" scope="request"/>
<c:set var="roomCount" value="${empty rooms ? 0 : fn:length(rooms)}"/>
<tf:user-page title="Tin phòng của tôi" marker="my-rooms" subtitle="Quản lý bài đăng, theo dõi kiểm duyệt và cập nhật trạng thái cho thuê.">
    <div class="tf-between">
        <p class="tf-text-sm tf-text-muted">
            Tổng số: <strong><c:out value="${roomCount}"/></strong> tin phòng
        </p>
        <a class="tf-btn tf-btn--primary" href="<c:url value='/user/rooms/create'/>">
            <svg width="16" height="16" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2.2" aria-hidden="true">
                <line x1="12" y1="5" x2="12" y2="19"></line>
                <line x1="5" y1="12" x2="19" y2="12"></line>
            </svg>
            Đăng tin mới
        </a>
    </div>

    <c:choose>
        <c:when test="${empty rooms}">
            <div class="tf-empty-state tf-card">
                <div class="tf-empty-state__icon" aria-hidden="true">
                    <svg width="24" height="24" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2">
                        <path d="M3 10.5L12 3l9 7.5"></path>
                        <path d="M5 9.5V20h14V9.5"></path>
                    </svg>
                </div>
                <h3 class="tf-empty-state__title">Bạn chưa đăng tin phòng nào</h3>
                <p class="tf-empty-state__desc">
                    Tạo tin đăng đầu tiên kèm ảnh thực tế và thông tin giá thuê để người tìm trọ tại Đà Nẵng dễ dàng tiếp cận.
                </p>
                <a class="tf-btn tf-btn--primary" href="<c:url value='/user/rooms/create'/>">Đăng tin đầu tiên</a>
            </div>
        </c:when>
        <c:otherwise>
            <div class="tf-card">
                <div class="tf-table-wrap tf-rooms-table-wrap">
                    <table class="tf-table tf-rooms-table">
                        <thead>
                            <tr>
                                <th scope="col">Tin phòng</th>
                                <th scope="col">Kiểm duyệt</th>
                                <th scope="col">Cho thuê</th>
                                <th scope="col">Thao tác</th>
                            </tr>
                        </thead>
                        <tbody>
                            <c:forEach var="room" items="${rooms}">
                                <c:set var="updatedDisplay" value=""/>
                                <c:if test="${not empty room.updatedAt}">
                                    <c:set var="updatedRaw"><c:out value="${room.updatedAt}"/></c:set>
                                    <c:if test="${fn:length(updatedRaw) >= 16}">
                                        <c:set var="updatedDisplay" value="${fn:substring(updatedRaw, 8, 10)}/${fn:substring(updatedRaw, 5, 7)}/${fn:substring(updatedRaw, 0, 4)} ${fn:substring(updatedRaw, 11, 16)}"/>
                                    </c:if>
                                </c:if>
                                <tr data-tf-managed-room="${room.id}">
                                    <td data-label="Tin phòng">
                                        <div class="tf-ws-room-cell">
                                            <div class="tf-ws-thumb tf-media-frame" data-tf-media-frame>
                                                <c:if test="${not empty room.coverImageId}">
                                                    <c:url var="coverUrl" value="/media">
                                                        <c:param name="id" value="${room.coverImageId}"/>
                                                    </c:url>
                                                    <img class="tf-media-img" src="${coverUrl}" alt="Ảnh bìa <c:out value='${room.title}'/>" width="84" height="60" loading="lazy" data-tf-media-img>
                                                </c:if>
                                                <div class="tf-ws-thumb__fallback" aria-hidden="true">
                                                    <svg width="24" height="24" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.7">
                                                        <rect x="3" y="5" width="18" height="14" rx="2"></rect>
                                                        <circle cx="8.5" cy="10.5" r="1.4"></circle>
                                                        <path d="M21 15l-5-5L5 19"></path>
                                                    </svg>
                                                </div>
                                            </div>
                                            <div class="tf-ws-room-cell__meta">
                                                <span class="tf-ws-room-cell__title"><c:out value="${room.title}"/></span>
                                                <span class="tf-ws-room-cell__specs">
                                                    <c:out value="${room.areaName}"/> ·
                                                    <span class="tf-ws-room-cell__price">
                                                        <fmt:formatNumber value="${room.price}" type="number" groupingUsed="true"/> đ/tháng
                                                    </span>
                                                    · <fmt:formatNumber value="${room.areaM2}" type="number" groupingUsed="true" minFractionDigits="0" maxFractionDigits="2"/> m²
                                                </span>
                                                <span class="tf-ws-room-cell__specs">
                                                    Phiên bản <c:out value="${room.contentRevision}"/>
                                                    <c:if test="${not empty updatedDisplay}"> · Cập nhật <c:out value="${updatedDisplay}"/></c:if>
                                                </span>
                                            </div>
                                        </div>
                                    </td>
                                    <td data-label="Kiểm duyệt">
                                        <c:choose>
                                            <c:when test="${room.approvalStatus == 'APPROVED'}">
                                                <span class="tf-badge tf-badge--success">Đã duyệt</span>
                                            </c:when>
                                            <c:when test="${room.approvalStatus == 'REJECTED'}">
                                                <span class="tf-badge tf-badge--danger">Từ chối</span>
                                            </c:when>
                                            <c:otherwise>
                                                <span class="tf-badge tf-badge--primary">Chờ duyệt</span>
                                            </c:otherwise>
                                        </c:choose>
                                        <c:if test="${not empty room.rejectReason}">
                                            <p class="tf-ws-reject-note">
                                                <strong>Lý do:</strong> <c:out value="${room.rejectReason}"/>
                                            </p>
                                        </c:if>
                                    </td>
                                    <td data-label="Tình trạng">
                                        <c:choose>
                                            <c:when test="${room.availability == 'AVAILABLE'}">
                                                <span class="tf-badge tf-badge--success">Còn phòng</span>
                                            </c:when>
                                            <c:otherwise>
                                                <span class="tf-badge tf-badge--accent">Đã cho thuê</span>
                                            </c:otherwise>
                                        </c:choose>
                                    </td>
                                    <td data-label="Thao tác">
                                        <div class="tf-ws-actions">
                                            <c:url var="editUrl" value="/user/rooms/edit">
                                                <c:param name="id" value="${room.id}"/>
                                            </c:url>
                                            <a class="tf-btn tf-btn--secondary tf-btn--sm" href="<c:out value='${editUrl}'/>">Sửa tin</a>

                                            <form method="post" action="<c:url value='/user/rooms/availability'/>">
                                                <input type="hidden" name="csrfToken" value="<c:out value='${requestScope.csrfToken}'/>">
                                                <input type="hidden" name="id" value="${room.id}">
                                                <input type="hidden" name="availability" value="${room.availability == 'AVAILABLE' ? 'RENTED' : 'AVAILABLE'}">
                                                <button type="submit" class="tf-btn tf-btn--secondary tf-btn--sm">
                                                    <c:out value="${room.availability == 'AVAILABLE' ? 'Đánh dấu đã cho thuê' : 'Đánh dấu còn phòng'}"/>
                                                </button>
                                            </form>

                                            <details class="tf-confirm-disclosure" data-tf-confirm-disclosure>
                                                <summary class="tf-btn tf-btn--danger-outline tf-btn--sm">Xóa tin</summary>
                                                <div class="tf-confirm-disclosure__panel" role="group" aria-label="Xác nhận xóa tin phòng">
                                                    <p class="tf-confirm-disclosure__text">
                                                        Xóa vĩnh viễn tin <strong><c:out value="${room.title}"/></strong> và toàn bộ ảnh đính kèm?
                                                    </p>
                                                    <div class="tf-confirm-disclosure__btns">
                                                        <form method="post" action="<c:url value='/user/rooms/delete'/>">
                                                            <input type="hidden" name="csrfToken" value="<c:out value='${requestScope.csrfToken}'/>">
                                                            <input type="hidden" name="id" value="${room.id}">
                                                            <button type="submit" class="tf-btn tf-btn--danger-outline tf-btn--sm">Xác nhận xóa</button>
                                                        </form>
                                                        <button type="button" class="tf-btn tf-btn--ghost tf-btn--sm" data-tf-confirm-cancel>Hủy</button>
                                                    </div>
                                                </div>
                                            </details>
                                        </div>
                                    </td>
                                </tr>
                            </c:forEach>
                        </tbody>
                    </table>
                </div>
            </div>
        </c:otherwise>
    </c:choose>
</tf:user-page>
