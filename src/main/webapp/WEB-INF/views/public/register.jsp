<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" session="false" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<c:set var="pageTitle" value="Đăng ký | TroFinder" scope="request"/>
<c:set var="activeNav" value="register" scope="request"/>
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
                <aside class="tf-auth-aside" aria-label="Quy định tạo tài khoản">
                    <div>
                        <div class="tf-brand tf-brand--inverse">
                            <jsp:include page="/WEB-INF/views/layout/brand-logo.jsp"/>
                        </div>
                        <h2 class="tf-auth-aside__title">Tạo tài khoản thành viên TroFinder</h2>
                        <p class="tf-auth-aside__desc">
                            Tài khoản mới mặc định có vai trò thành viên (<code>USER</code>) và trạng thái hoạt động ngay sau khi đăng ký thành công.
                        </p>
                    </div>

                    <ul class="tf-auth-aside__list">
                        <li class="tf-auth-aside__item">
                            <span class="tf-auth-aside__dot" aria-hidden="true"></span>
                            <span>Họ tên từ 1 đến 100 ký tự, email đúng định dạng và chưa từng đăng ký.</span>
                        </li>
                        <li class="tf-auth-aside__item">
                            <span class="tf-auth-aside__dot" aria-hidden="true"></span>
                            <span>Số điện thoại không bắt buộc; nếu nhập cần gồm 8 đến 15 chữ số (có thể bắt đầu bằng <code>+</code>).</span>
                        </li>
                        <li class="tf-auth-aside__item">
                            <span class="tf-auth-aside__dot" aria-hidden="true"></span>
                            <span>Mật khẩu bắt buộc dài từ 12 đến 128 ký tự và không chỉ gồm khoảng trắng.</span>
                        </li>
                    </ul>
                </aside>

                <section class="tf-auth-card" aria-labelledby="register-heading">
                    <h1 id="register-heading" class="tf-auth-card__title">Đăng ký</h1>
                    <p class="tf-auth-card__subtitle">Điền đầy đủ thông tin bên dưới để tạo tài khoản mới.</p>

                    <c:if test="${not empty requestScope.fieldErrors}">
                        <div class="tf-alert tf-alert--danger tf-mt-4" role="alert">
                            <svg class="tf-alert__icon" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" aria-hidden="true">
                                <circle cx="12" cy="12" r="10"></circle>
                                <line x1="12" y1="8" x2="12" y2="12"></line>
                                <line x1="12" y1="16" x2="12.01" y2="16"></line>
                            </svg>
                            <div class="tf-alert__body">Thông tin đăng ký chưa hợp lệ. Vui lòng kiểm tra lại các trường bên dưới.</div>
                        </div>
                    </c:if>

                    <form method="post" action="<c:url value='/register'/>" class="tf-form tf-mt-4">
                        <input type="hidden" name="csrfToken" value="<c:out value='${requestScope.csrfToken}'/>">

                        <div class="tf-field ${not empty requestScope.fieldErrors.fullName ? 'tf-field--invalid' : ''}">
                            <label for="reg-fullname" class="tf-label">
                                Họ tên <span class="tf-label__required" aria-hidden="true">*</span>
                            </label>
                            <input id="reg-fullname" class="tf-input" name="fullName" type="text"
                                   value="<c:out value='${requestScope.fullName}'/>"
                                   maxlength="100" autocomplete="name" placeholder="Nguyễn Văn An"
                                   <c:if test="${not empty requestScope.fieldErrors.fullName}">aria-invalid="true" aria-describedby="err-fullname"</c:if>
                                   required>
                            <c:if test="${not empty requestScope.fieldErrors.fullName}">
                                <span id="err-fullname" class="tf-field-error" data-tf-field-error="fullName"><c:out value="${requestScope.fieldErrors.fullName}"/></span>
                            </c:if>
                        </div>

                        <div class="tf-field ${not empty requestScope.fieldErrors.email ? 'tf-field--invalid' : ''}">
                            <label for="reg-email" class="tf-label">
                                Email <span class="tf-label__required" aria-hidden="true">*</span>
                            </label>
                            <input id="reg-email" class="tf-input" name="email" type="email"
                                   value="<c:out value='${requestScope.email}'/>"
                                   maxlength="254" autocomplete="email" placeholder="ten@example.com"
                                   <c:if test="${not empty requestScope.fieldErrors.email}">aria-invalid="true" aria-describedby="err-email"</c:if>
                                   required>
                            <c:if test="${not empty requestScope.fieldErrors.email}">
                                <span id="err-email" class="tf-field-error" data-tf-field-error="email"><c:out value="${requestScope.fieldErrors.email}"/></span>
                            </c:if>
                        </div>

                        <div class="tf-field ${not empty requestScope.fieldErrors.phone ? 'tf-field--invalid' : ''}">
                            <label for="reg-phone" class="tf-label">
                                Số điện thoại <span class="tf-label__optional">(không bắt buộc)</span>
                            </label>
                            <input id="reg-phone" class="tf-input" name="phone" type="tel"
                                   value="<c:out value='${requestScope.phone}'/>"
                                   maxlength="16" autocomplete="tel" placeholder="0905123456"
                                   aria-describedby="help-phone<c:if test='${not empty requestScope.fieldErrors.phone}'> err-phone</c:if>"
                                   <c:if test="${not empty requestScope.fieldErrors.phone}">aria-invalid="true"</c:if>>
                            <span id="help-phone" class="tf-help">Từ 8 đến 15 chữ số (tùy chọn mã + ở đầu).</span>
                            <c:if test="${not empty requestScope.fieldErrors.phone}">
                                <span id="err-phone" class="tf-field-error" data-tf-field-error="phone"><c:out value="${requestScope.fieldErrors.phone}"/></span>
                            </c:if>
                        </div>

                        <div class="tf-field ${not empty requestScope.fieldErrors.password ? 'tf-field--invalid' : ''}">
                            <label for="reg-password" class="tf-label">
                                Mật khẩu <span class="tf-label__required" aria-hidden="true">*</span>
                            </label>
                            <div class="tf-input-wrap">
                                <input id="reg-password" class="tf-input tf-input--with-toggle" name="password" type="password"
                                       minlength="12" maxlength="128" autocomplete="new-password" placeholder="Tối thiểu 12 ký tự"
                                       aria-describedby="reg-password-rules<c:if test='${not empty requestScope.fieldErrors.password}'> err-password</c:if>"
                                       <c:if test="${not empty requestScope.fieldErrors.password}">aria-invalid="true"</c:if>
                                       required>
                                <button type="button" class="tf-password-toggle" data-tf-password-toggle="reg-password"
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
                            <div id="reg-password-rules" class="tf-password-rules" aria-live="polite">
                                <div id="tf-rule-length" class="tf-rule-item">
                                    <span class="tf-rule-dot" aria-hidden="true"></span>
                                    <span>Độ dài từ 12 đến 128 ký tự</span>
                                </div>
                                <div id="tf-rule-nonblank" class="tf-rule-item">
                                    <span class="tf-rule-dot" aria-hidden="true"></span>
                                    <span>Không chỉ chứa khoảng trắng</span>
                                </div>
                            </div>
                            <c:if test="${not empty requestScope.fieldErrors.password}">
                                <span id="err-password" class="tf-field-error" data-tf-field-error="password"><c:out value="${requestScope.fieldErrors.password}"/></span>
                            </c:if>
                        </div>

                        <div class="tf-field ${not empty requestScope.fieldErrors.confirmation ? 'tf-field--invalid' : ''}">
                            <label for="reg-confirmation" class="tf-label">
                                Xác nhận mật khẩu <span class="tf-label__required" aria-hidden="true">*</span>
                            </label>
                            <div class="tf-input-wrap">
                                <input id="reg-confirmation" class="tf-input tf-input--with-toggle" name="confirmation" type="password"
                                       minlength="12" maxlength="128" autocomplete="new-password" placeholder="Nhập lại mật khẩu"
                                       aria-describedby="tf-rule-match<c:if test='${not empty requestScope.fieldErrors.confirmation}'> err-confirmation</c:if>"
                                       <c:if test="${not empty requestScope.fieldErrors.confirmation}">aria-invalid="true"</c:if>
                                       required>
                                <button type="button" class="tf-password-toggle" data-tf-password-toggle="reg-confirmation"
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
                            <div id="tf-rule-match" class="tf-rule-item tf-text-xs tf-text-muted" aria-live="polite">
                                <span class="tf-rule-dot" aria-hidden="true"></span>
                                <span>Mật khẩu xác nhận phải trùng khớp</span>
                            </div>
                            <c:if test="${not empty requestScope.fieldErrors.confirmation}">
                                <span id="err-confirmation" class="tf-field-error" data-tf-field-error="confirmation"><c:out value="${requestScope.fieldErrors.confirmation}"/></span>
                            </c:if>
                        </div>

                        <button type="submit" class="tf-btn tf-btn--primary tf-btn--full tf-mt-2">Tạo tài khoản</button>
                    </form>

                    <div class="tf-auth-footer">
                        <a href="<c:url value='/login'/>">Đã có tài khoản? Đăng nhập</a>
                        <a href="<c:url value='/home'/>">Trang chủ</a>
                    </div>
                </section>
            </div>
        </div>
    </main>

    <jsp:include page="/WEB-INF/views/layout/footer.jsp"/>
</body>
</html>
