<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" session="false" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<!doctype html>
<html lang="vi">
<head>
    <meta charset="UTF-8">
    <title>Kiểm thử tài khoản | TroFinder</title>
</head>
<body data-tf-page="account" data-tf-role="${requestScope.loggedUser.role}">
    <h1>Khu vực <c:out value="${requestScope.accountArea}"/></h1>
    <p>Trang kỹ thuật xác nhận đăng nhập và quyền truy cập.</p>
    <p>Xin chào, <c:out value="${requestScope.loggedUser.fullName}"/>.</p>
    <form method="post" action="<c:url value='/logout'/>">
        <input type="hidden" name="csrfToken" value="<c:out value='${requestScope.csrfToken}'/>">
        <button type="submit">Đăng xuất</button>
    </form>
    <p><a href="<c:url value='/home'/>">Trang chủ</a></p>
</body>
</html>
