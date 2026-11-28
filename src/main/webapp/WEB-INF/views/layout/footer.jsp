<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" session="false" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<footer class="tf-footer">
    <div class="tf-container">
        <div class="tf-footer__grid">
            <div class="tf-stack-sm">
                <a href="<c:url value='/home'/>" class="tf-brand" aria-label="TroFinder">
                    <jsp:include page="/WEB-INF/views/layout/brand-logo.jsp"/>
                </a>
                <p class="tf-text-sm tf-text-muted">
                    Nền tảng tìm kiếm phòng trọ tại Đà Nẵng dành cho sinh viên và người đi làm.
                </p>
            </div>
            <div>
                <h2 class="tf-footer__heading">Điều hướng</h2>
                <ul class="tf-footer__list">
                    <li><a href="<c:url value='/home'/>">Trang chủ</a></li>
                    <c:choose>
                        <c:when test="${requestScope.loggedUser.role == 'USER'}">
                            <li><a href="<c:url value='/user/account'/>">Khu vực cá nhân</a></li>
                        </c:when>
                        <c:when test="${requestScope.loggedUser.role == 'ADMIN'}">
                            <li><a href="<c:url value='/admin/dashboard'/>">Khu vực Admin</a></li>
                        </c:when>
                        <c:otherwise>
                            <li><a href="<c:url value='/login'/>">Đăng nhập</a></li>
                            <li><a href="<c:url value='/register'/>">Đăng ký tài khoản</a></li>
                        </c:otherwise>
                    </c:choose>
                </ul>
            </div>
            <div>
                <h2 class="tf-footer__heading">Hỗ trợ người thuê</h2>
                <ul class="tf-footer__list">
                    <li><a href="<c:url value='/rooms'/>">Tìm phòng theo quận Đà Nẵng</a></li>
                    <li><a href="<c:url value='/rooms?sort=price_asc'/>">Phòng giá tốt đang mở</a></li>
                    <li>Khuyến nghị xem phòng trực tiếp trước khi đặt cọc</li>
                </ul>
            </div>
        </div>
        <div class="tf-footer__bottom">
            <span>TroFinder · Kênh tìm kiếm phòng trọ tại Đà Nẵng</span>
            <span>Thông tin phòng trọ minh bạch · Cập nhật liên tục</span>
        </div>
    </div>
</footer>
