<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" session="false" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%@ taglib prefix="tf" tagdir="/WEB-INF/tags" %>
<c:set var="useWorkspaceJs" value="true" scope="request"/>
<tf:user-page title="Hồ sơ cá nhân" marker="profile" subtitle="Cập nhật thông tin liên hệ và bảo mật tài khoản của bạn.">
    <tf:user-field-errors/>

    <form method="post" action="<c:url value='/user/profile'/>" class="tf-card tf-card--padded tf-stack-md">
        <input type="hidden" name="csrfToken" value="<c:out value='${requestScope.csrfToken}'/>">

        <div class="tf-profile-grid">
            <section class="tf-profile-section" aria-labelledby="profile-info-heading">
                <div>
                    <h3 id="profile-info-heading" class="tf-card__title">Thông tin tài khoản</h3>
                    <p class="tf-card__subtitle">Thông tin hiển thị khi bạn đăng tin phòng trên TroFinder.</p>
                </div>

                <div class="tf-field ${not empty requestScope.fieldErrors['fullName'] ? 'tf-field--invalid' : ''}">
                    <label class="tf-label" for="prof-fullname">Họ và tên <span class="tf-label__required">*</span></label>
                    <input id="prof-fullname" class="tf-input" name="fullName" maxlength="100"
                           value="<c:out value='${submittedName != null ? submittedName : profile.fullName}'/>"
                           <c:if test="${not empty requestScope.fieldErrors['fullName']}">aria-invalid="true"</c:if> required>
                    <c:if test="${not empty requestScope.fieldErrors['fullName']}">
                        <span class="tf-field-error"><c:out value="${requestScope.fieldErrors['fullName']}"/></span>
                    </c:if>
                </div>

                <div class="tf-field">
                    <span class="tf-label">Email đăng nhập</span>
                    <div class="tf-readonly-value">
                        <span><c:out value="${profile.email}"/></span>
                        <span class="tf-badge tf-badge--neutral">Cố định</span>
                    </div>
                    <span class="tf-help">Email đăng nhập là định danh tài khoản và không thay đổi.</span>
                </div>

                <div class="tf-field ${not empty requestScope.fieldErrors['phone'] ? 'tf-field--invalid' : ''}">
                    <label class="tf-label" for="prof-phone">Số điện thoại liên hệ <span class="tf-label__optional">(không bắt buộc)</span></label>
                    <input id="prof-phone" class="tf-input" type="tel" name="phone" maxlength="16"
                           value="<c:out value='${submittedPhone != null ? submittedPhone : profile.phone}'/>"
                           placeholder="Ví dụ: 0905123456"
                           <c:if test="${not empty requestScope.fieldErrors['phone']}">aria-invalid="true"</c:if>>
                    <c:if test="${not empty requestScope.fieldErrors['phone']}">
                        <span class="tf-field-error"><c:out value="${requestScope.fieldErrors['phone']}"/></span>
                    </c:if>
                </div>
            </section>

            <section class="tf-profile-section" aria-labelledby="profile-password-heading">
                <div>
                    <h3 id="profile-password-heading" class="tf-card__title">Đổi mật khẩu <span class="tf-label__optional">(tùy chọn)</span></h3>
                    <p class="tf-card__subtitle">Chỉ điền các ô dưới đây nếu bạn muốn thay đổi mật khẩu mới.</p>
                </div>

                <div class="tf-field ${not empty requestScope.fieldErrors['currentPassword'] ? 'tf-field--invalid' : ''}">
                    <label class="tf-label" for="prof-curr-pwd">Mật khẩu hiện tại</label>
                    <div class="tf-input-wrap">
                        <input id="prof-curr-pwd" class="tf-input tf-input--with-toggle" type="password" name="currentPassword"
                               maxlength="128" autocomplete="current-password" value="">
                        <button type="button" class="tf-password-toggle" data-tf-password-toggle="prof-curr-pwd"
                                aria-label="Hiện mật khẩu hiện tại" aria-pressed="false"
                                data-label-show="Hiện mật khẩu hiện tại" data-label-hide="Ẩn mật khẩu hiện tại">
                            <svg class="tf-icon-show" width="18" height="18" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" aria-hidden="true">
                                <path d="M1 12s4-8 11-8 11 8 11 8-4 8-11 8-11-8-11-8z"></path>
                                <circle cx="12" cy="12" r="3"></circle>
                            </svg>
                            <svg class="tf-icon-hide" width="18" height="18" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" aria-hidden="true">
                                <path d="M17.94 17.94A10.94 10.94 0 0 1 12 20c-7 0-11-8-11-8a21.77 21.77 0 0 1 5.06-6.94"></path>
                                <path d="M9.9 4.24A10.87 10.87 0 0 1 12 4c7 0 11 8 11 8a21.8 21.8 0 0 1-3.17 4.74"></path>
                                <line x1="1" y1="1" x2="23" y2="23"></line>
                            </svg>
                        </button>
                    </div>
                    <c:if test="${not empty requestScope.fieldErrors['currentPassword']}">
                        <span class="tf-field-error"><c:out value="${requestScope.fieldErrors['currentPassword']}"/></span>
                    </c:if>
                </div>

                <div class="tf-field ${not empty requestScope.fieldErrors['newPassword'] ? 'tf-field--invalid' : ''}">
                    <label class="tf-label" for="prof-new-pwd">Mật khẩu mới</label>
                    <div class="tf-input-wrap">
                        <input id="prof-new-pwd" class="tf-input tf-input--with-toggle" type="password" name="newPassword"
                               minlength="12" maxlength="128" autocomplete="new-password" value="">
                        <button type="button" class="tf-password-toggle" data-tf-password-toggle="prof-new-pwd"
                                aria-label="Hiện mật khẩu mới" aria-pressed="false"
                                data-label-show="Hiện mật khẩu mới" data-label-hide="Ẩn mật khẩu mới">
                            <svg class="tf-icon-show" width="18" height="18" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" aria-hidden="true">
                                <path d="M1 12s4-8 11-8 11 8 11 8-4 8-11 8-11-8-11-8z"></path>
                                <circle cx="12" cy="12" r="3"></circle>
                            </svg>
                            <svg class="tf-icon-hide" width="18" height="18" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" aria-hidden="true">
                                <path d="M17.94 17.94A10.94 10.94 0 0 1 12 20c-7 0-11-8-11-8a21.77 21.77 0 0 1 5.06-6.94"></path>
                                <path d="M9.9 4.24A10.87 10.87 0 0 1 12 4c7 0 11 8 11 8a21.8 21.8 0 0 1-3.17 4.74"></path>
                                <line x1="1" y1="1" x2="23" y2="23"></line>
                            </svg>
                        </button>
                    </div>
                    <c:if test="${not empty requestScope.fieldErrors['newPassword']}">
                        <span class="tf-field-error"><c:out value="${requestScope.fieldErrors['newPassword']}"/></span>
                    </c:if>
                </div>

                <div class="tf-field ${not empty requestScope.fieldErrors['confirmation'] ? 'tf-field--invalid' : ''}">
                    <label class="tf-label" for="prof-confirm-pwd">Xác nhận mật khẩu mới</label>
                    <div class="tf-input-wrap">
                        <input id="prof-confirm-pwd" class="tf-input tf-input--with-toggle" type="password" name="confirmation"
                               minlength="12" maxlength="128" autocomplete="new-password" value="">
                        <button type="button" class="tf-password-toggle" data-tf-password-toggle="prof-confirm-pwd"
                                aria-label="Hiện xác nhận mật khẩu mới" aria-pressed="false"
                                data-label-show="Hiện xác nhận mật khẩu mới" data-label-hide="Ẩn xác nhận mật khẩu mới">
                            <svg class="tf-icon-show" width="18" height="18" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" aria-hidden="true">
                                <path d="M1 12s4-8 11-8 11 8 11 8-4 8-11 8-11-8-11-8z"></path>
                                <circle cx="12" cy="12" r="3"></circle>
                            </svg>
                            <svg class="tf-icon-hide" width="18" height="18" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" aria-hidden="true">
                                <path d="M17.94 17.94A10.94 10.94 0 0 1 12 20c-7 0-11-8-11-8a21.77 21.77 0 0 1 5.06-6.94"></path>
                                <path d="M9.9 4.24A10.87 10.87 0 0 1 12 4c7 0 11 8 11 8a21.8 21.8 0 0 1-3.17 4.74"></path>
                                <line x1="1" y1="1" x2="23" y2="23"></line>
                            </svg>
                        </button>
                    </div>
                    <c:if test="${not empty requestScope.fieldErrors['confirmation']}">
                        <span class="tf-field-error"><c:out value="${requestScope.fieldErrors['confirmation']}"/></span>
                    </c:if>
                </div>

                <div class="tf-password-rules" data-tf-pwd-guide data-pwd-id="prof-new-pwd" data-conf-id="prof-confirm-pwd" data-idle-empty="true">
                    <span class="tf-rule-item" data-tf-rule="length"><span class="tf-rule-dot" aria-hidden="true"></span>Độ dài 12 – 128 ký tự</span>
                    <span class="tf-rule-item" data-tf-rule="nonblank"><span class="tf-rule-dot" aria-hidden="true"></span>Không chỉ chứa khoảng trắng</span>
                    <span class="tf-rule-item" data-tf-rule="match"><span class="tf-rule-dot" aria-hidden="true"></span>Xác nhận khớp mật khẩu mới</span>
                </div>
            </section>
        </div>

        <div class="tf-form-actions">
            <button class="tf-btn tf-btn--primary" type="submit">Lưu hồ sơ</button>
            <a class="tf-btn tf-btn--secondary" href="<c:url value='/user/account'/>">Về tổng quan</a>
        </div>
    </form>
</tf:user-page>
