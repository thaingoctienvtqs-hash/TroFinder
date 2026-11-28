<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" session="false" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%@ taglib prefix="tf" tagdir="/WEB-INF/tags" %>
<tf:user-page title="Hồ sơ cá nhân" marker="profile">
    <tf:user-field-errors/>
    <form method="post" action="<c:url value='/user/profile'/>" class="tf-card tf-stack-md">
        <input type="hidden" name="csrfToken" value="<c:out value='${requestScope.csrfToken}'/>">
        <label class="tf-field">Họ tên
            <input class="tf-input" name="fullName" maxlength="100"
                   value="<c:out value='${submittedName != null ? submittedName : profile.fullName}'/>" required>
        </label>
        <p>Email đăng nhập · <c:out value="${profile.email}"/></p>
        <label class="tf-field">Số điện thoại
            <input class="tf-input" type="tel" name="phone" maxlength="16"
                   value="<c:out value='${submittedPhone != null ? submittedPhone : profile.phone}'/>">
        </label>
        <fieldset class="tf-stack-sm">
            <legend>Đổi mật khẩu (tùy chọn)</legend>
            <label class="tf-field">Mật khẩu hiện tại
                <input class="tf-input" type="password" name="currentPassword" maxlength="128" autocomplete="current-password">
            </label>
            <label class="tf-field">Mật khẩu mới
                <input class="tf-input" type="password" name="newPassword" minlength="12" maxlength="128" autocomplete="new-password">
            </label>
            <label class="tf-field">Xác nhận mật khẩu mới
                <input class="tf-input" type="password" name="confirmation" minlength="12" maxlength="128" autocomplete="new-password">
            </label>
        </fieldset>
        <button class="tf-btn tf-btn--primary" type="submit">Lưu hồ sơ</button>
    </form>
</tf:user-page>
