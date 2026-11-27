<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" session="false" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<section class="tf-card tf-card--padded" aria-labelledby="admin-overview-heading">
    <div class="tf-card__header">
        <div>
            <span class="tf-badge tf-badge--accent">Quản trị viên · ADMIN</span>
            <h2 id="admin-overview-heading" class="tf-card__title tf-mt-2">
                Xin chào, <c:out value="${requestScope.loggedUser.fullName}"/>.
            </h2>
            <p class="tf-card__subtitle">
                Khung giao diện bảng điều khiển quản trị cho <code>DashboardServlet</code>. Các số liệu nghiệp vụ sẽ kết nối ở Module C.
            </p>
        </div>
        <a href="<c:url value='/home'/>" class="tf-btn tf-btn--secondary tf-btn--sm">Trang chủ</a>
    </div>

    <div class="tf-kv-grid">
        <div class="tf-kv-item">
            <div class="tf-kv-item__label">Tài khoản quản trị</div>
            <div class="tf-kv-item__value"><c:out value="${requestScope.loggedUser.fullName}"/></div>
        </div>
        <div class="tf-kv-item">
            <div class="tf-kv-item__label">Email</div>
            <div class="tf-kv-item__value"><c:out value="${requestScope.loggedUser.email}"/></div>
        </div>
        <div class="tf-kv-item">
            <div class="tf-kv-item__label">Quyền &amp; Trạng thái</div>
            <div class="tf-kv-item__value">
                <span class="tf-badge tf-badge--accent"><c:out value="${requestScope.loggedUser.role}"/></span>
                <span class="tf-badge tf-badge--success"><c:out value="${requestScope.loggedUser.status}"/></span>
            </div>
        </div>
    </div>
</section>

<section aria-labelledby="admin-kpi-heading" class="tf-stack-md">
    <div class="tf-between">
        <h2 id="admin-kpi-heading" class="tf-card__title">Khung chỉ số tổng quan</h2>
        <span class="tf-badge tf-badge--neutral">StatsBO · PLANNED</span>
    </div>

    <div class="tf-grid tf-grid--4">
        <div class="tf-stat-card">
            <span class="tf-stat-card__label">Người dùng</span>
            <div class="tf-stat-card__value">--</div>
            <span class="tf-text-xs tf-text-muted">Chưa kết nối dữ liệu thống kê (Module C)</span>
        </div>
        <div class="tf-stat-card">
            <span class="tf-stat-card__label">Tin chờ duyệt</span>
            <div class="tf-stat-card__value">--</div>
            <span class="tf-text-xs tf-text-muted">Chưa triển khai hàng đợi duyệt (Module C)</span>
        </div>
        <div class="tf-stat-card">
            <span class="tf-stat-card__label">Tin đang hiển thị</span>
            <div class="tf-stat-card__value">--</div>
            <span class="tf-text-xs tf-text-muted">Chưa kết nối thống kê phòng (Module C)</span>
        </div>
        <div class="tf-stat-card">
            <span class="tf-stat-card__label">Khu vực &amp; Tiện nghi</span>
            <div class="tf-stat-card__value">--</div>
            <span class="tf-text-xs tf-text-muted">Chưa kết nối màn hình quản trị danh mục</span>
        </div>
    </div>
</section>

<div class="tf-grid tf-grid--2">
    <section class="tf-card tf-stack-md" aria-labelledby="admin-chart-slot">
        <div class="tf-between">
            <h2 id="admin-chart-slot" class="tf-card__title">Thống kê theo khu vực</h2>
            <span class="tf-badge tf-badge--neutral">PLANNED</span>
        </div>
        <c:set var="emptyBadge" value="Module C · PLANNED" scope="request"/>
        <c:set var="emptyTitle" value="Khu vực biểu đồ chưa triển khai" scope="request"/>
        <c:set var="emptyDesc" value="Thành viên C sẽ gắn dữ liệu từ StatsBO vào khung này khi phát triển DashboardServlet." scope="request"/>
        <jsp:include page="/WEB-INF/views/layout/empty-state.jsp"/>
    </section>

    <section class="tf-card tf-stack-md" aria-labelledby="admin-queue-slot">
        <div class="tf-between">
            <h2 id="admin-queue-slot" class="tf-card__title">Hàng đợi kiểm duyệt tin</h2>
            <span class="tf-badge tf-badge--neutral">PLANNED</span>
        </div>
        <div class="tf-table-wrap">
            <table class="tf-table">
                <thead>
                    <tr>
                        <th>Tiêu đề phòng</th>
                        <th>Khu vực</th>
                        <th>Trạng thái</th>
                        <th>Thao tác</th>
                    </tr>
                </thead>
                <tbody>
                    <tr>
                        <td colspan="4" class="tf-text-muted">
                            Chưa triển khai nghiệp vụ duyệt tin (<code>AdminRoomServlet</code> · Module C). Không tạo dữ liệu giả lập.
                        </td>
                    </tr>
                </tbody>
            </table>
        </div>
    </section>
</div>
