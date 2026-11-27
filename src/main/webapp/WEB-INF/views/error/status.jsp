<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" session="false" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<!doctype html>
<html lang="vi">
<head>
    <meta charset="UTF-8">
    <title>Yêu cầu gặp lỗi | TroFinder</title>
</head>
<body data-tf-error="${requestScope['jakarta.servlet.error.status_code']}">
    <h1>Không thể hoàn tất yêu cầu</h1>
    <c:choose>
        <c:when test="${requestScope['jakarta.servlet.error.status_code'] == 403}"><p>Yêu cầu bị từ chối.</p></c:when>
        <c:when test="${requestScope['jakarta.servlet.error.status_code'] == 404}"><p>Không tìm thấy trang.</p></c:when>
        <c:when test="${requestScope['jakarta.servlet.error.status_code'] == 405}"><p>Phương thức HTTP không được hỗ trợ.</p></c:when>
        <c:otherwise><p>Hệ thống gặp lỗi. Vui lòng thử lại sau.</p></c:otherwise>
    </c:choose>
    <a href="<c:url value='/home'/>">Trang chủ</a>
</body>
</html>
