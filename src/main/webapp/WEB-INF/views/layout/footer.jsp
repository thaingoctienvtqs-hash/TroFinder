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
                            <li><a href="<c:url value='/user/account'/>">Khu vực User</a></li>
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
                <h2 class="tf-footer__heading">Phạm vi đồ án</h2>
                <ul class="tf-footer__list">
                    <li>Đề tài 14 · Website tìm kiếm nhà trọ</li>
                    <li>Môn Công nghệ Web · ĐH Bách khoa Đà Nẵng</li>
                    <li>Kiến trúc JSP–Servlet MVC · UI Foundation</li>
                </ul>
            </div>
        </div>
        <div class="tf-footer__bottom">
            <span>TroFinder · Đà Nẵng</span>
            <span>Giao diện nền tảng phục vụ phát triển song song A / B / C</span>
        </div>
    </div>
</footer>
