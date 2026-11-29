<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" session="false" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%@ taglib prefix="fn" uri="jakarta.tags.functions" %>
<c:set var="errorStatus" value="${requestScope['jakarta.servlet.error.status_code']}"/>
<c:set var="pageTitle" value="Yêu cầu gặp lỗi | TroFinder" scope="request"/>
<!doctype html>
<html lang="vi">
<head>
    <jsp:include page="/WEB-INF/views/layout/head.jsp"/>
</head>
<body data-tf-error="<c:out value='${errorStatus}'/>">
    <header class="tf-header">
        <div class="tf-container tf-header__inner">
            <a href="<c:url value='/home'/>" class="tf-brand" aria-label="TroFinder Trang chủ">
                <jsp:include page="/WEB-INF/views/layout/brand-logo.jsp"/>
            </a>
            <a href="<c:url value='/home'/>" class="tf-btn tf-btn--secondary tf-btn--sm">Trang chủ</a>
        </div>
    </header>

    <main id="main-content" class="tf-error-main">
        <section class="tf-error-card" aria-labelledby="error-heading">
            <span class="tf-error-code">
                HTTP <c:out value="${not empty errorStatus ? errorStatus : 500}"/>
            </span>

            <h1 id="error-heading" class="tf-auth-card__title">Không thể hoàn tất yêu cầu</h1>

            <c:choose>
                <c:when test="${errorStatus == 403}">
                    <p class="tf-text-muted">
                        Yêu cầu bị từ chối. Tài khoản hiện tại không có quyền truy cập tài nguyên này hoặc mã bảo mật phiên đã hết hiệu lực.
                    </p>
                </c:when>
                <c:when test="${errorStatus == 404}">
                    <p class="tf-text-muted">
                        Không tìm thấy trang bạn yêu cầu. Liên kết có thể đã thay đổi hoặc không tồn tại trên hệ thống.
                    </p>
                </c:when>
                <c:when test="${errorStatus == 405}">
                    <p class="tf-text-muted">
                        Phương thức HTTP không được hỗ trợ cho đường dẫn này. Vui lòng thao tác lại từ giao diện của ứng dụng.
                    </p>
                </c:when>
                <c:when test="${errorStatus == 409}">
                    <p class="tf-text-muted">
                        Dữ liệu đã thay đổi hoặc thao tác đang xung đột với một yêu cầu khác. Hãy mở lại chức năng để xem dữ liệu mới nhất trước khi thao tác tiếp.
                    </p>
                </c:when>
                <c:otherwise>
                    <p class="tf-text-muted">
                        Hệ thống tạm thời gặp sự cố khi xử lý yêu cầu. Vui lòng thử lại sau hoặc quay về trang chủ.
                    </p>
                </c:otherwise>
            </c:choose>

            <div class="tf-cluster tf-mt-2">
                <c:if test="${errorStatus == 409}">
                    <c:set var="failedUri" value="${requestScope['jakarta.servlet.error.request_uri']}"/>
                    <c:choose>
                        <c:when test="${loggedUser.role == 'ADMIN' && fn:startsWith(failedUri, pageContext.request.contextPath.concat('/admin/rooms/'))}">
                            <a href="<c:url value='/admin/rooms'/>" class="tf-btn tf-btn--secondary">Mở lại danh sách duyệt tin</a>
                        </c:when>
                        <c:when test="${loggedUser.role == 'USER' && fn:startsWith(failedUri, pageContext.request.contextPath.concat('/user/rooms/'))}">
                            <a href="<c:url value='/user/rooms'/>" class="tf-btn tf-btn--secondary">Mở lại danh sách tin của tôi</a>
                        </c:when>
                    </c:choose>
                </c:if>
                <a href="<c:url value='/home'/>" class="tf-btn tf-btn--primary">Về trang chủ</a>
            </div>
        </section>
    </main>

    <footer class="tf-footer">
        <div class="tf-container tf-between tf-text-xs tf-text-subtle">
            <span>TroFinder · Đà Nẵng</span>
            <span>Nếu cần hỗ trợ, vui lòng quay lại <a href="<c:url value='/home'/>">Trang chủ</a></span>
        </div>
    </footer>
</body>
</html>
