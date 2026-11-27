<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" session="false" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<!doctype html>
<html lang="vi">
<head>
    <meta charset="UTF-8">
    <title>Đăng nhập | TroFinder</title>
</head>
<body>
    <h1>Đăng nhập</h1>
    <c:if test="${not empty requestScope.flashSuccess}">
        <p role="status" data-tf-flash="registered"><c:out value="${requestScope.flashSuccess}"/></p>
    </c:if>
    <c:if test="${not empty requestScope.error}">
        <p role="alert"><c:out value="${requestScope.error}"/></p>
    </c:if>
    <form method="post" action="<c:url value='/login'/>">
        <input type="hidden" name="csrfToken" value="<c:out value='${requestScope.csrfToken}'/>">
        <p><label>Email <input name="email" type="email" value="<c:out value='${requestScope.email}'/>"
                              maxlength="254" autocomplete="username" required></label></p>
        <p><label>Mật khẩu <input name="password" type="password" maxlength="128" autocomplete="current-password" required></label></p>
        <button type="submit">Đăng nhập</button>
    </form>
    <p><a href="<c:url value='/register'/>">Đăng ký</a> <a href="<c:url value='/home'/>">Trang chủ</a></p>
</body>
</html>
