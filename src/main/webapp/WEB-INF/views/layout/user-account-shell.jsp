<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" session="false" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<section class="tf-card tf-card--padded" aria-labelledby="user-overview-heading">
    <div class="tf-card__header">
        <div>
            <span class="tf-badge tf-badge--success">Phiên hoạt động hợp lệ</span>
            <h2 id="user-overview-heading" class="tf-card__title tf-mt-2">
                Xin chào, <c:out value="${requestScope.loggedUser.fullName}"/>.
            </h2>
            <p class="tf-card__subtitle">
                Quản lý thông tin tài khoản, tin đăng cho thuê và danh sách phòng đã lưu của bạn.
            </p>
        </div>
        <div class="tf-cluster">
            <a href="<c:url value='/user/rooms/create'/>" class="tf-btn tf-btn--primary tf-btn--sm">Đăng tin mới</a>
            <a href="<c:url value='/home'/>" class="tf-btn tf-btn--secondary tf-btn--sm">Trang chủ</a>
        </div>
    </div>

    <div class="tf-kv-grid">
        <div class="tf-kv-item">
            <div class="tf-kv-item__label">Họ và tên</div>
            <div class="tf-kv-item__value"><c:out value="${requestScope.loggedUser.fullName}"/></div>
        </div>
        <div class="tf-kv-item">
            <div class="tf-kv-item__label">Email đăng nhập</div>
            <div class="tf-kv-item__value"><c:out value="${requestScope.loggedUser.email}"/></div>
        </div>
        <div class="tf-kv-item">
            <div class="tf-kv-item__label">Số điện thoại</div>
            <div class="tf-kv-item__value">
                <c:out value="${not empty requestScope.loggedUser.phone ? requestScope.loggedUser.phone : 'Chưa cập nhật'}"/>
            </div>
        </div>
        <div class="tf-kv-item">
            <div class="tf-kv-item__label">Vai trò</div>
            <div class="tf-kv-item__value">
                <c:out value="${requestScope.loggedUser.role == 'USER' ? 'Thành viên' : requestScope.loggedUser.role}"/>
            </div>
        </div>
        <div class="tf-kv-item">
            <div class="tf-kv-item__label">Trạng thái tài khoản</div>
            <div class="tf-kv-item__value">
                <span class="tf-badge tf-badge--success">
                    <c:out value="${requestScope.loggedUser.status == 'ACTIVE' ? 'Đang hoạt động' : requestScope.loggedUser.status}"/>
                </span>
            </div>
        </div>
    </div>
</section>

<section aria-labelledby="user-modules-heading" class="tf-stack-md">
    <div class="tf-between">
        <div>
            <h2 id="user-modules-heading" class="tf-card__title">Chức năng thành viên</h2>
        </div>
    </div>

    <div class="tf-grid tf-grid--3">
        <article class="tf-card tf-stack-sm">
            <div class="tf-between">
                <h3 class="tf-card__title">Hồ sơ &amp; Mật khẩu</h3>
                <a class="tf-btn tf-btn--secondary tf-btn--sm" href="<c:url value='/user/profile'/>">Mở hồ sơ</a>
            </div>
            <p class="tf-text-sm tf-text-muted">
                Cập nhật họ tên, số điện thoại liên hệ và bảo mật mật khẩu đăng nhập của bạn.
            </p>
        </article>

        <article class="tf-card tf-stack-sm">
            <div class="tf-between">
                <h3 class="tf-card__title">Tin phòng của tôi</h3>
                <a class="tf-btn tf-btn--secondary tf-btn--sm" href="<c:url value='/user/rooms'/>">Mở danh sách tin</a>
            </div>
            <p class="tf-text-sm tf-text-muted">
                Đăng tin mới, tải ảnh phòng trọ, theo dõi kiểm duyệt và cập nhật trạng thái Còn phòng / Đã cho thuê.
            </p>
        </article>

        <article class="tf-card tf-stack-sm">
            <div class="tf-between">
                <h3 class="tf-card__title">Danh sách yêu thích</h3>
                <a class="tf-btn tf-btn--secondary tf-btn--sm" href="<c:url value='/user/favorites'/>">Mở phòng đã lưu</a>
            </div>
            <p class="tf-text-sm tf-text-muted">
                Lưu giữ và so sánh nhanh các phòng trọ phù hợp mà bạn đang quan tâm.
            </p>
        </article>
    </div>
</section>
