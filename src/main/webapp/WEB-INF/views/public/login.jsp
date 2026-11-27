<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" session="false" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<c:set var="pageTitle" value="Đăng nhập | TroFinder" scope="request"/>
<c:set var="activeNav" value="login" scope="request"/>
<!doctype html>
<html lang="vi">
<head>
    <jsp:include page="/WEB-INF/views/layout/head.jsp"/>
</head>
<body>
    <jsp:include page="/WEB-INF/views/layout/header.jsp"/>

    <main id="main-content" class="tf-auth-main">
        <div class="tf-container">
            <div class="tf-auth-shell">
                <aside class="tf-auth-aside" aria-label="Thông tin TroFinder">
                    <div>
                        <div class="tf-brand tf-brand--inverse">
                            <jsp:include page="/WEB-INF/views/layout/brand-logo.jsp"/>
                        </div>
                        <h2 class="tf-auth-aside__title">Chào mừng bạn quay lại TroFinder</h2>
                        <p class="tf-auth-aside__desc">
                            Đăng nhập bằng tài khoản đã đăng ký để truy cập khu vực cá nhân hoặc bảng điều khiển quản trị theo đúng vai trò.
                        </p>
                    </div>

                    <ul class="tf-auth-aside__list">
                        <li class="tf-auth-aside__item">
                            <span class="tf-auth-aside__dot" aria-hidden="true"></span>
                            <span>Phiên làm việc được bảo vệ bằng CSRF token và kiểm tra trạng thái tài khoản trên mỗi yêu cầu.</span>
                        </li>
                        <li class="tf-auth-aside__item">
                            <span class="tf-auth-aside__dot" aria-hidden="true"></span>
                            <span>Tài khoản đang bị khóa (<code>LOCKED</code>) sẽ bị từ chối đăng nhập theo chính sách bảo mật.</span>
                        </li>
                    </ul>
                </aside>

                <section class="tf-auth-card" aria-labelledby="login-heading">
                    <h1 id="login-heading" class="tf-auth-card__title">Đăng nhập</h1>
                    <p class="tf-auth-card__subtitle">Nhập email và mật khẩu để tiếp tục.</p>

                    <c:if test="${not empty requestScope.flashSuccess}">
                        <div class="tf-alert tf-alert--success tf-mt-4" role="status" data-tf-flash="registered">
                            <svg class="tf-alert__icon" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" aria-hidden="true">
                                <path d="M22 11.08V12a10 10 0 1 1-5.93-9.14"></path>
                                <polyline points="22 4 12 14.01 9 11.01"></polyline>
                            </svg>
                            <div class="tf-alert__body"><c:out value="${requestScope.flashSuccess}"/></div>
                        </div>
                    </c:if>

                    <c:if test="${not empty requestScope.error}">
                        <div class="tf-alert tf-alert--danger tf-mt-4" role="alert">
                            <svg class="tf-alert__icon" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" aria-hidden="true">
                                <circle cx="12" cy="12" r="10"></circle>
                                <line x1="12" y1="8" x2="12" y2="12"></line>
                                <line x1="12" y1="16" x2="12.01" y2="16"></line>
                            </svg>
                            <div class="tf-alert__body"><c:out value="${requestScope.error}"/></div>
                        </div>
                    </c:if>

                    <form method="post" action="<c:url value='/login'/>" class="tf-form tf-mt-4">
                        <input type="hidden" name="csrfToken" value="<c:out value='${requestScope.csrfToken}'/>">

                        <div class="tf-field">
                            <label for="login-email" class="tf-label">
                                Email <span class="tf-label__required" aria-hidden="true">*</span>
                            </label>
                            <input id="login-email" class="tf-input" name="email" type="email"
                                   value="<c:out value='${requestScope.email}'/>"
                                   maxlength="254" autocomplete="username" placeholder="ten@example.com" required>
                        </div>

                        <div class="tf-field">
                            <label for="login-password" class="tf-label">
                                Mật khẩu <span class="tf-label__required" aria-hidden="true">*</span>
                            </label>
                            <div class="tf-input-wrap">
                                <input id="login-password" class="tf-input tf-input--with-toggle" name="password" type="password"
                                       maxlength="128" autocomplete="current-password" placeholder="Nhập mật khẩu" required>
                                <button type="button" class="tf-password-toggle" data-tf-password-toggle="login-password"
                                        data-label-show="Hiện mật khẩu" data-label-hide="Ẩn mật khẩu"
                                        aria-label="Hiện mật khẩu" aria-pressed="false">
                                    <svg class="tf-icon-show" width="18" height="18" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" aria-hidden="true">
                                        <path d="M1 12s4-8 11-8 11 8 11 8-4 8-11 8-11-8-11-8z"></path>
                                        <circle cx="12" cy="12" r="3"></circle>
                                    </svg>
                                    <svg class="tf-icon-hide" width="18" height="18" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" aria-hidden="true">
                                        <path d="M17.94 17.94A10.07 10.07 0 0 1 12 20c-7 0-11-8-11-8a18.45 18.45 0 0 1 5.06-5.94"></path>
                                        <path d="M9.9 4.24A9.12 9.12 0 0 1 12 4c7 0 11 8 11 8a18.5 18.5 0 0 1-2.16 3.19"></path>
                                        <line x1="1" y1="1" x2="23" y2="23"></line>
                                    </svg>
                                </button>
                            </div>
                        </div>

                        <button type="submit" class="tf-btn tf-btn--primary tf-btn--full tf-mt-2">Đăng nhập</button>
                    </form>

                    <div class="tf-auth-footer">
                        <a href="<c:url value='/register'/>">Chưa có tài khoản? Đăng ký</a>
                        <a href="<c:url value='/home'/>">Trang chủ</a>
                    </div>
                </section>
            </div>
        </div>
    </main>

    <jsp:include page="/WEB-INF/views/layout/footer.jsp"/>
</body>
</html>
