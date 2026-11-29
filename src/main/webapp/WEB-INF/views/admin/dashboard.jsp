<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" session="false" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%@ taglib prefix="fmt" uri="jakarta.tags.fmt" %>
<fmt:setLocale value="vi_VN"/>
<c:set var="adminTitle" value="Tổng quan quản trị" scope="request"/>
<c:set var="adminSubtitle" value="Số liệu thực tế về tài khoản thành viên, tin đăng và hàng đợi kiểm duyệt." scope="request"/>
<%@ include file="/WEB-INF/views/admin/layout-start.jspf" %>

<section class="tf-admin-kpi-sections" aria-label="Chỉ số hệ thống">
    <div class="tf-admin-kpi-group">
        <div class="tf-admin-kpi-group__head">
            <h3 class="tf-admin-kpi-group__title">Tài khoản thành viên</h3>
            <span class="tf-admin-kpi-group__note">Chỉ tính tài khoản vai trò Thành viên (không bao gồm Quản trị viên)</span>
        </div>
        <div class="tf-admin-kpi-grid tf-admin-kpi-grid--3">
            <dl class="tf-admin-kpi-card tf-admin-kpi-card--primary">
                <div class="tf-admin-kpi-card__top">
                    <dt class="tf-admin-kpi-card__label">Tổng thành viên</dt>
                    <span class="tf-admin-kpi-card__icon" aria-hidden="true">
                        <svg width="20" height="20" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2">
                            <path d="M16 21v-2a4 4 0 0 0-4-4H6a4 4 0 0 0-4 4v2"></path>
                            <circle cx="9" cy="7" r="4"></circle>
                            <path d="M22 21v-2a4 4 0 0 0-3-3.87"></path>
                            <path d="M16 3.13a4 4 0 0 1 0 7.75"></path>
                        </svg>
                    </span>
                </div>
                <dd class="tf-admin-kpi-card__value" data-tf-stat="userCount">${stats.userCount}</dd>
                <div class="tf-admin-kpi-card__foot">
                    <span>Thành viên đăng ký</span>
                    <a class="tf-admin-kpi-card__link" href="<c:url value='/admin/users'/>">Xem tất cả</a>
                </div>
            </dl>

            <dl class="tf-admin-kpi-card tf-admin-kpi-card--success">
                <div class="tf-admin-kpi-card__top">
                    <dt class="tf-admin-kpi-card__label">Thành viên đang hoạt động</dt>
                    <span class="tf-admin-kpi-card__icon" aria-hidden="true">
                        <svg width="20" height="20" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2">
                            <path d="M16 21v-2a4 4 0 0 0-4-4H5a4 4 0 0 0-4 4v2"></path>
                            <circle cx="8.5" cy="7" r="4"></circle>
                            <polyline points="17 11 19 13 23 9"></polyline>
                        </svg>
                    </span>
                </div>
                <dd class="tf-admin-kpi-card__value" data-tf-stat="activeUserCount">${stats.activeUserCount}</dd>
                <div class="tf-admin-kpi-card__foot">
                    <span>Đang có quyền truy cập</span>
                    <a class="tf-admin-kpi-card__link" href="<c:url value='/admin/users?status=ACTIVE'/>">Lọc đang mở</a>
                </div>
            </dl>

            <dl class="tf-admin-kpi-card tf-admin-kpi-card--danger">
                <div class="tf-admin-kpi-card__top">
                    <dt class="tf-admin-kpi-card__label">Thành viên đã khóa</dt>
                    <span class="tf-admin-kpi-card__icon" aria-hidden="true">
                        <svg width="20" height="20" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2">
                            <rect x="3" y="11" width="18" height="11" rx="2"></rect>
                            <path d="M7 11V7a5 5 0 0 1 10 0v4"></path>
                        </svg>
                    </span>
                </div>
                <dd class="tf-admin-kpi-card__value" data-tf-stat="lockedUserCount">${stats.lockedUserCount}</dd>
                <div class="tf-admin-kpi-card__foot">
                    <span>Đang bị tạm ngưng</span>
                    <a class="tf-admin-kpi-card__link" href="<c:url value='/admin/users?status=LOCKED'/>">Lọc đã khóa</a>
                </div>
            </dl>
        </div>
    </div>

    <div class="tf-admin-kpi-group">
        <div class="tf-admin-kpi-group__head">
            <h3 class="tf-admin-kpi-group__title">Tin phòng &amp; Danh mục</h3>
            <span class="tf-admin-kpi-group__note">Tổng hợp tình trạng kiểm duyệt tin đăng và dữ liệu danh mục</span>
        </div>
        <div class="tf-admin-kpi-grid tf-admin-kpi-grid--4">
            <dl class="tf-admin-kpi-card tf-admin-kpi-card--accent">
                <div class="tf-admin-kpi-card__top">
                    <dt class="tf-admin-kpi-card__label">Tin chờ duyệt</dt>
                    <span class="tf-admin-kpi-card__icon" aria-hidden="true">
                        <svg width="20" height="20" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2">
                            <circle cx="12" cy="12" r="9"></circle>
                            <polyline points="12 7 12 12 15 15"></polyline>
                        </svg>
                    </span>
                </div>
                <dd class="tf-admin-kpi-card__value" data-tf-stat="pendingRoomCount">${stats.pendingRoomCount}</dd>
                <div class="tf-admin-kpi-card__foot">
                    <span>Cần kiểm duyệt</span>
                    <a class="tf-admin-kpi-card__link" href="<c:url value='/admin/rooms?status=PENDING'/>">Duyệt ngay</a>
                </div>
            </dl>

            <dl class="tf-admin-kpi-card tf-admin-kpi-card--success">
                <div class="tf-admin-kpi-card__top">
                    <dt class="tf-admin-kpi-card__label">Tin đã duyệt</dt>
                    <span class="tf-admin-kpi-card__icon" aria-hidden="true">
                        <svg width="20" height="20" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2">
                            <path d="M9 11l3 3L22 4"></path>
                            <path d="M21 12v7a2 2 0 0 1-2 2H5a2 2 0 0 1-2-2V5a2 2 0 0 1 2-2h11"></path>
                        </svg>
                    </span>
                </div>
                <dd class="tf-admin-kpi-card__value" data-tf-stat="approvedRoomCount">${stats.approvedRoomCount}</dd>
                <div class="tf-admin-kpi-card__foot">
                    <span>Đủ điều kiện hiển thị</span>
                    <a class="tf-admin-kpi-card__link" href="<c:url value='/admin/rooms?status=APPROVED'/>">Xem danh sách</a>
                </div>
            </dl>

            <dl class="tf-admin-kpi-card tf-admin-kpi-card--primary">
                <div class="tf-admin-kpi-card__top">
                    <dt class="tf-admin-kpi-card__label">Khu vực</dt>
                    <span class="tf-admin-kpi-card__icon" aria-hidden="true">
                        <svg width="20" height="20" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2">
                            <path d="M12 22s-7-5.5-7-12a7 7 0 0 1 14 0c0 6.5-7 12-7 12z"></path>
                            <circle cx="12" cy="10" r="2.5"></circle>
                        </svg>
                    </span>
                </div>
                <dd class="tf-admin-kpi-card__value" data-tf-stat="areaCount">${stats.areaCount}</dd>
                <div class="tf-admin-kpi-card__foot">
                    <span>Quận / khu vực</span>
                    <a class="tf-admin-kpi-card__link" href="<c:url value='/admin/catalog/areas'/>">Quản lý</a>
                </div>
            </dl>

            <dl class="tf-admin-kpi-card tf-admin-kpi-card--neutral">
                <div class="tf-admin-kpi-card__top">
                    <dt class="tf-admin-kpi-card__label">Tiện nghi</dt>
                    <span class="tf-admin-kpi-card__icon" aria-hidden="true">
                        <svg width="20" height="20" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2">
                            <polygon points="12 2 2 7 12 12 22 7 12 2"></polygon>
                            <polyline points="2 12 12 17 22 12"></polyline>
                            <polyline points="2 17 12 22 22 17"></polyline>
                        </svg>
                    </span>
                </div>
                <dd class="tf-admin-kpi-card__value" data-tf-stat="amenityCount">${stats.amenityCount}</dd>
                <div class="tf-admin-kpi-card__foot">
                    <span>Hạng mục phòng</span>
                    <a class="tf-admin-kpi-card__link" href="<c:url value='/admin/catalog/amenities'/>">Quản lý</a>
                </div>
            </dl>
        </div>
    </div>
</section>

<section class="tf-admin-charts-grid" aria-label="Biểu đồ thống kê">
    <article class="tf-admin-panel">
        <div class="tf-admin-panel__head">
            <div>
                <h3 class="tf-admin-panel__title">Tin phòng theo khu vực</h3>
                <p class="tf-admin-panel__sub">Phân bố toàn bộ tin đăng hiện có theo từng khu vực (kể cả khu vực 0 tin).</p>
            </div>
        </div>
        <c:choose>
            <c:when test="${empty stats.roomsByArea}">
                <div class="tf-empty-state">
                    <p class="tf-empty-state__title">Chưa có dữ liệu khu vực</p>
                </div>
            </c:when>
            <c:otherwise>
                <c:set var="maxAreaCount" value="1"/>
                <c:forEach var="entry" items="${stats.roomsByArea}">
                    <c:if test="${entry.value > maxAreaCount}">
                        <c:set var="maxAreaCount" value="${entry.value}"/>
                    </c:if>
                </c:forEach>
                <ul class="tf-admin-hbar-list">
                    <c:forEach var="entry" items="${stats.roomsByArea}">
                        <c:set var="pct" value="${entry.value == 0 ? 0 : (entry.value * 100) / maxAreaCount}"/>
                        <li class="tf-admin-hbar-item" data-tf-stat-area="<c:out value='${entry.key}'/>" data-tf-stat-count="${entry.value}">
                            <span class="tf-admin-hbar__label" title="<c:out value='${entry.key}'/>"><c:out value="${entry.key}"/></span>
                            <div class="tf-admin-hbar__track" aria-hidden="true">
                                <div class="tf-admin-hbar__fill ${entry.value == 0 ? 'is-zero' : ''}" style="width: ${pct}%;"></div>
                            </div>
                            <span class="tf-admin-hbar__count"><c:out value="${entry.value}"/> tin</span>
                        </li>
                    </c:forEach>
                </ul>
            </c:otherwise>
        </c:choose>
    </article>

    <article class="tf-admin-panel">
        <div class="tf-admin-panel__head">
            <div>
                <h3 class="tf-admin-panel__title">Tin đăng trong 6 tháng gần nhất</h3>
                <p class="tf-admin-panel__sub">Thống kê số lượng tin tạo mới theo từng tháng (bao gồm tháng có 0 tin).</p>
            </div>
        </div>
        <c:set var="maxMonthCount" value="1"/>
        <c:forEach var="entry" items="${stats.roomsByMonth}">
            <c:if test="${entry.value > maxMonthCount}">
                <c:set var="maxMonthCount" value="${entry.value}"/>
            </c:if>
        </c:forEach>
        <div class="tf-admin-vchart">
            <ul class="tf-admin-vchart__list">
                <c:forEach var="entry" items="${stats.roomsByMonth}">
                    <c:set var="mpct" value="${entry.value == 0 ? 0 : (entry.value * 100) / maxMonthCount}"/>
                    <li class="tf-admin-vchart__col ${entry.value == 0 ? 'is-zero' : ''}" data-tf-stat-month="<c:out value='${entry.key}'/>" data-tf-stat-count="${entry.value}">
                        <span class="tf-admin-vchart__count"><c:out value="${entry.value}"/></span>
                        <div class="tf-admin-vchart__bar-wrap" aria-hidden="true">
                            <div class="tf-admin-vchart__bar" style="height: ${mpct}%;"></div>
                        </div>
                        <span class="tf-admin-vchart__month"><c:out value="${entry.key}"/></span>
                    </li>
                </c:forEach>
            </ul>
        </div>
    </article>
</section>

<section class="tf-admin-panel" aria-label="Hàng đợi chờ duyệt">
    <div class="tf-admin-panel__head">
        <div>
            <h3 class="tf-admin-panel__title">Tin chờ duyệt mới nhất</h3>
            <p class="tf-admin-panel__sub">Tối đa 5 tin vừa gửi cần kiểm tra nội dung và hình ảnh.</p>
        </div>
        <a class="tf-btn tf-btn--primary tf-btn--sm" href="<c:url value='/admin/rooms?status=PENDING'/>">Mở hàng đợi duyệt tin</a>
    </div>
    <c:choose>
        <c:when test="${empty pendingRooms}">
            <div class="tf-empty-state">
                <div class="tf-empty-state__icon" aria-hidden="true">
                    <svg width="24" height="24" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2">
                        <path d="M9 11l3 3L22 4"></path>
                        <path d="M21 12v7a2 2 0 0 1-2 2H5a2 2 0 0 1-2-2V5a2 2 0 0 1 2-2h11"></path>
                    </svg>
                </div>
                <p class="tf-empty-state__title">Không có tin phòng nào đang chờ duyệt</p>
                <p class="tf-empty-state__desc">Mọi tin đăng mới của thành viên sẽ xuất hiện tại đây để bạn kiểm tra nhanh.</p>
            </div>
        </c:when>
        <c:otherwise>
            <ul class="tf-admin-pending-list">
                <c:forEach var="room" items="${pendingRooms}">
                    <c:url var="reviewUrl" value="/admin/rooms">
                        <c:param name="status" value="PENDING"/>
                    </c:url>
                    <li class="tf-admin-pending-row" data-tf-pending-room="${room.id}">
                        <div class="tf-admin-pending-row__main">
                            <a class="tf-admin-pending-row__title" href="${reviewUrl}#room-${room.id}">
                                <c:out value="${room.title}"/>
                            </a>
                            <span class="tf-admin-pending-row__meta">
                                Chủ tin: <c:out value="${room.ownerName}"/> · Khu vực: <c:out value="${room.areaName}"/> ·
                                <fmt:formatNumber value="${room.price}" type="number" groupingUsed="true"/> đ/tháng ·
                                <fmt:formatNumber value="${room.areaM2}" type="number" groupingUsed="true" minFractionDigits="0" maxFractionDigits="2"/> m²
                            </span>
                        </div>
                        <div class="tf-admin-pending-row__actions">
                            <span class="tf-badge tf-badge--primary">Chờ duyệt</span>
                            <a class="tf-btn tf-btn--secondary tf-btn--sm" href="${reviewUrl}#room-${room.id}">Xem &amp; duyệt</a>
                        </div>
                    </li>
                </c:forEach>
            </ul>
        </c:otherwise>
    </c:choose>
</section>

<%@ include file="/WEB-INF/views/admin/layout-end.jspf" %>
