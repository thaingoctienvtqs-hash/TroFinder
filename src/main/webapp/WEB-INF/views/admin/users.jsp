<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" session="false" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%@ taglib prefix="fn" uri="jakarta.tags.functions" %>
<c:set var="adminTitle" value="Quản lý người dùng" scope="request"/>
<c:set var="adminSubtitle" value="Tìm kiếm tài khoản theo họ tên hoặc email, lọc trạng thái và khóa/mở khóa quyền truy cập." scope="request"/>
<c:set var="pageRoute" value="/admin/users" scope="request"/>
<%@ include file="/WEB-INF/views/admin/layout-start.jspf" %>

<section class="tf-admin-filter-card" aria-label="Bộ lọc người dùng">
    <form class="tf-admin-filter-form" method="get" action="<c:url value='/admin/users'/>">
        <div class="tf-field">
            <label class="tf-label" for="admin-user-keyword">Tên hoặc email</label>
            <input id="admin-user-keyword" class="tf-input" type="search" name="keyword" maxlength="255"
                   placeholder="Nhập họ tên hoặc địa chỉ email..." value="<c:out value='${keyword}'/>">
        </div>
        <div class="tf-field">
            <label class="tf-label" for="admin-user-status">Trạng thái tài khoản</label>
            <select id="admin-user-status" class="tf-select" name="status">
                <option value="ALL" ${status == 'ALL' ? 'selected' : ''}>Tất cả trạng thái</option>
                <option value="ACTIVE" ${status == 'ACTIVE' ? 'selected' : ''}>Đang hoạt động</option>
                <option value="LOCKED" ${status == 'LOCKED' ? 'selected' : ''}>Đã khóa</option>
            </select>
        </div>
        <div class="tf-admin-filter-actions">
            <button type="submit" class="tf-btn tf-btn--primary">Lọc danh sách</button>
            <c:if test="${not empty keyword or (not empty status and status != 'ALL')}">
                <a class="tf-btn tf-btn--secondary" href="<c:url value='/admin/users'/>">Đặt lại</a>
            </c:if>
        </div>
    </form>
</section>

<c:choose>
    <c:when test="${empty users}">
        <div class="tf-empty-state tf-card">
            <div class="tf-empty-state__icon" aria-hidden="true">
                <svg width="24" height="24" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2">
                    <path d="M17 21v-2a4 4 0 0 0-4-4H5a4 4 0 0 0-4 4v2"></path>
                    <circle cx="9" cy="7" r="4"></circle>
                    <line x1="17" y1="8" x2="23" y2="14"></line>
                    <line x1="23" y1="8" x2="17" y2="14"></line>
                </svg>
            </div>
            <h3 class="tf-empty-state__title">Không tìm thấy tài khoản phù hợp</h3>
            <p class="tf-empty-state__desc">
                Thử thay đổi từ khóa tìm kiếm hoặc chọn bộ lọc trạng thái khác để xem danh sách tài khoản.
            </p>
            <a class="tf-btn tf-btn--secondary tf-btn--sm" href="<c:url value='/admin/users'/>">Xem tất cả tài khoản</a>
        </div>
    </c:when>
    <c:otherwise>
        <div class="tf-card">
            <div class="tf-table-wrap tf-rooms-table-wrap">
                <table class="tf-table tf-rooms-table">
                    <thead>
                        <tr>
                            <th scope="col">Họ tên</th>
                            <th scope="col">Email</th>
                            <th scope="col">Số điện thoại</th>
                            <th scope="col">Vai trò</th>
                            <th scope="col">Trạng thái</th>
                            <th scope="col">Ngày tạo</th>
                            <th scope="col">Thao tác</th>
                        </tr>
                    </thead>
                    <tbody>
                        <c:forEach var="user" items="${users}">
                            <c:set var="createdDisplay" value="—"/>
                            <c:if test="${not empty user.createdAt}">
                                <c:set var="createdRaw"><c:out value="${user.createdAt}"/></c:set>
                                <c:choose>
                                    <c:when test="${fn:length(createdRaw) >= 16}">
                                        <c:set var="createdDisplay" value="${fn:substring(createdRaw, 8, 10)}/${fn:substring(createdRaw, 5, 7)}/${fn:substring(createdRaw, 0, 4)} ${fn:substring(createdRaw, 11, 16)}"/>
                                    </c:when>
                                    <c:otherwise>
                                        <c:set var="createdDisplay" value="${createdRaw}"/>
                                    </c:otherwise>
                                </c:choose>
                            </c:if>
                            <tr data-tf-admin-user="${user.id}">
                                <td data-label="Họ tên">
                                    <span class="tf-admin-user-name"><c:out value="${user.fullName}"/></span>
                                </td>
                                <td data-label="Email">
                                    <span class="tf-admin-user-email"><c:out value="${user.email}"/></span>
                                </td>
                                <td data-label="Số điện thoại">
                                    <c:choose>
                                        <c:when test="${not empty user.phone}">
                                            <span><c:out value="${user.phone}"/></span>
                                        </c:when>
                                        <c:otherwise>
                                            <span class="tf-text-subtle">Chưa cập nhật</span>
                                        </c:otherwise>
                                    </c:choose>
                                </td>
                                <td data-label="Vai trò">
                                    <c:choose>
                                        <c:when test="${user.role == 'ADMIN'}">
                                            <span class="tf-badge tf-badge--accent">
                                                <svg width="12" height="12" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2.2" aria-hidden="true">
                                                    <path d="M12 2l7 4v6c0 5-3.5 9.5-7 10-3.5-.5-7-5-7-10V6l7-4z"></path>
                                                </svg>
                                                Quản trị viên
                                            </span>
                                        </c:when>
                                        <c:otherwise>
                                            <span class="tf-badge tf-badge--neutral">
                                                <svg width="12" height="12" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2.2" aria-hidden="true">
                                                    <circle cx="12" cy="8" r="4"></circle>
                                                    <path d="M4 20c0-3.5 3.6-6 8-6s8 2.5 8 6"></path>
                                                </svg>
                                                Thành viên
                                            </span>
                                        </c:otherwise>
                                    </c:choose>
                                </td>
                                <td data-label="Trạng thái">
                                    <c:choose>
                                        <c:when test="${user.status == 'LOCKED'}">
                                            <span class="tf-badge tf-badge--danger">
                                                <svg width="12" height="12" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2.2" aria-hidden="true">
                                                    <rect x="3" y="11" width="18" height="11" rx="2"></rect>
                                                    <path d="M7 11V7a5 5 0 0 1 10 0v4"></path>
                                                </svg>
                                                Đã khóa
                                            </span>
                                        </c:when>
                                        <c:otherwise>
                                            <span class="tf-badge tf-badge--success">
                                                <svg width="12" height="12" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2.2" aria-hidden="true">
                                                    <polyline points="20 6 9 17 4 12"></polyline>
                                                </svg>
                                                Đang hoạt động
                                            </span>
                                        </c:otherwise>
                                    </c:choose>
                                </td>
                                <td data-label="Ngày tạo">
                                    <span class="tf-admin-date-cell"><c:out value="${createdDisplay}"/></span>
                                </td>
                                <td data-label="Thao tác">
                                    <c:choose>
                                        <c:when test="${user.role == 'USER' or user.status == 'LOCKED'}">
                                            <c:choose>
                                                <c:when test="${user.status == 'LOCKED'}">
                                                    <form method="post" action="<c:url value='/admin/users/unlock'/>">
                                                        <input type="hidden" name="csrfToken" value="<c:out value='${requestScope.csrfToken}'/>">
                                                        <input type="hidden" name="id" value="${user.id}">
                                                        <button type="submit" class="tf-btn tf-btn--secondary tf-btn--sm">Mở khóa</button>
                                                    </form>
                                                </c:when>
                                                <c:otherwise>
                                                    <details class="tf-confirm-disclosure" data-tf-confirm-disclosure>
                                                        <summary class="tf-btn tf-btn--danger-outline tf-btn--sm">Khóa</summary>
                                                        <div class="tf-confirm-disclosure__panel" role="group" aria-label="Xác nhận khóa tài khoản">
                                                            <p class="tf-confirm-disclosure__text">
                                                                Khóa tài khoản <strong><c:out value="${user.fullName}"/></strong>? Tài khoản sẽ không thể tiếp tục truy cập các chức năng thành viên khi hệ thống kiểm tra yêu cầu tiếp theo.
                                                            </p>
                                                            <div class="tf-confirm-disclosure__btns">
                                                                <form method="post" action="<c:url value='/admin/users/lock'/>">
                                                                    <input type="hidden" name="csrfToken" value="<c:out value='${requestScope.csrfToken}'/>">
                                                                    <input type="hidden" name="id" value="${user.id}">
                                                                    <button type="submit" class="tf-btn tf-btn--danger-outline tf-btn--sm">Xác nhận khóa</button>
                                                                </form>
                                                                <button type="button" class="tf-btn tf-btn--ghost tf-btn--sm" data-tf-confirm-cancel>Hủy</button>
                                                            </div>
                                                        </div>
                                                    </details>
                                                </c:otherwise>
                                            </c:choose>
                                        </c:when>
                                        <c:otherwise>
                                            <span class="tf-admin-protected-note">
                                                <svg width="14" height="14" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" aria-hidden="true">
                                                    <path d="M12 2l7 4v6c0 5-3.5 9.5-7 10-3.5-.5-7-5-7-10V6l7-4z"></path>
                                                </svg>
                                                Quản trị được bảo vệ
                                            </span>
                                        </c:otherwise>
                                    </c:choose>
                                </td>
                            </tr>
                        </c:forEach>
                    </tbody>
                </table>
            </div>
        </div>
    </c:otherwise>
</c:choose>

<%@ include file="/WEB-INF/views/admin/pagination.jspf" %>
<%@ include file="/WEB-INF/views/admin/layout-end.jspf" %>
