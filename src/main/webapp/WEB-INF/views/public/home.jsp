<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" session="false" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<!doctype html>
<html lang="vi">
<head>
    <meta charset="UTF-8">
    <title>TroFinder</title>
</head>
<body data-tf-page="home">
    <h1>TroFinder</h1>
    <p>Trang chủ kỹ thuật để kiểm thử đăng ký, đăng nhập và phân quyền.</p>
    <c:choose>
        <c:when test="${requestScope.loggedUser.role == 'USER'}">
            <a href="<c:url value='/user/account'/>">Khu vực User</a>
        </c:when>
        <c:when test="${requestScope.loggedUser.role == 'ADMIN'}">
            <a href="<c:url value='/admin/dashboard'/>">Khu vực Admin</a>
        </c:when>
        <c:otherwise>
            <a href="<c:url value='/login'/>">Đăng nhập</a>
            <a href="<c:url value='/register'/>">Đăng ký</a>
        </c:otherwise>
    </c:choose>
</body>
</html>
