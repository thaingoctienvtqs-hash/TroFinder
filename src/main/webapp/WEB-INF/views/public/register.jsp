<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" session="false" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<!doctype html>
<html lang="vi">
<head>
    <meta charset="UTF-8">
    <title>Đăng ký | TroFinder</title>
</head>
<body>
    <h1>Đăng ký</h1>
    <form method="post" action="<c:url value='/register'/>">
        <input type="hidden" name="csrfToken" value="<c:out value='${requestScope.csrfToken}'/>">
        <p><label>Họ tên <input name="fullName" value="<c:out value='${requestScope.fullName}'/>"
                                maxlength="100" autocomplete="name" required></label>
            <c:if test="${not empty requestScope.fieldErrors.fullName}">
                <span data-tf-field-error="fullName"><c:out value="${requestScope.fieldErrors.fullName}"/></span>
            </c:if></p>
        <p><label>Email <input name="email" type="email" value="<c:out value='${requestScope.email}'/>"
                              maxlength="254" autocomplete="email" required></label>
            <c:if test="${not empty requestScope.fieldErrors.email}">
                <span data-tf-field-error="email"><c:out value="${requestScope.fieldErrors.email}"/></span>
            </c:if></p>
        <p><label>Số điện thoại <input name="phone" type="tel" value="<c:out value='${requestScope.phone}'/>"
                                       maxlength="16" autocomplete="tel"></label>
            <c:if test="${not empty requestScope.fieldErrors.phone}">
                <span data-tf-field-error="phone"><c:out value="${requestScope.fieldErrors.phone}"/></span>
            </c:if></p>
        <p><label>Mật khẩu <input name="password" type="password" minlength="12" maxlength="128"
                                  autocomplete="new-password" required></label>
            <c:if test="${not empty requestScope.fieldErrors.password}">
                <span data-tf-field-error="password"><c:out value="${requestScope.fieldErrors.password}"/></span>
            </c:if></p>
        <p><label>Xác nhận mật khẩu <input name="confirmation" type="password" minlength="12" maxlength="128"
                                           autocomplete="new-password" required></label>
            <c:if test="${not empty requestScope.fieldErrors.confirmation}">
                <span data-tf-field-error="confirmation"><c:out value="${requestScope.fieldErrors.confirmation}"/></span>
            </c:if></p>
        <button type="submit">Tạo tài khoản</button>
    </form>
    <p><a href="<c:url value='/login'/>">Đăng nhập</a> <a href="<c:url value='/home'/>">Trang chủ</a></p>
</body>
</html>
