<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" session="false" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<a href="#main-content" class="tf-skip-link">Chuyển đến nội dung chính</a>
<header class="tf-header">
    <div class="tf-container tf-header__inner">
        <a href="<c:url value='/home'/>" class="tf-brand" aria-label="TroFinder Trang chủ">
            <jsp:include page="/WEB-INF/views/layout/brand-logo.jsp"/>
        </a>
        <button type="button" class="tf-nav-toggle" data-tf-nav-toggle aria-expanded="false" aria-controls="tf-primary-nav" aria-label="Mở menu điều hướng">
            <svg width="20" height="20" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" aria-hidden="true">
                <line x1="3" y1="6" x2="21" y2="6"></line>
                <line x1="3" y1="12" x2="21" y2="12"></line>
                <line x1="3" y1="18" x2="21" y2="18"></line>
            </svg>
            <span class="tf-text-sm">Menu</span>
        </button>
        <nav id="tf-primary-nav" class="tf-nav" aria-label="Điều hướng chính">
            <div class="tf-nav__links">
                <a href="<c:url value='/home'/>" class="tf-nav__link ${requestScope.activeNav == 'home' ? 'is-active' : ''}" <c:if test="${requestScope.activeNav == 'home'}">aria-current="page"</c:if>>Trang chủ</a>
                <a href="<c:url value='/rooms'/>" class="tf-nav__link ${requestScope.activeNav == 'rooms' ? 'is-active' : ''}" <c:if test="${requestScope.activeNav == 'rooms'}">aria-current="page"</c:if>>Tìm phòng trọ</a>
            </div>
            <div class="tf-nav__actions">
                <c:choose>
                    <c:when test="${requestScope.loggedUser.role == 'USER'}">
                        <span class="tf-nav__user" title="<c:out value='${requestScope.loggedUser.fullName}'/>">
                            <span class="tf-badge tf-badge--primary">Thành viên</span>
                            <span class="tf-nav__user-name"><c:out value="${requestScope.loggedUser.fullName}"/></span>
                        </span>
                        <a href="<c:url value='/user/account'/>" class="tf-btn tf-btn--primary tf-btn--sm">Khu vực cá nhân</a>
                    </c:when>
                    <c:when test="${requestScope.loggedUser.role == 'ADMIN'}">
                        <span class="tf-nav__user" title="<c:out value='${requestScope.loggedUser.fullName}'/>">
                            <span class="tf-badge tf-badge--accent">ADMIN</span>
                            <span class="tf-nav__user-name"><c:out value="${requestScope.loggedUser.fullName}"/></span>
                        </span>
                        <a href="<c:url value='/admin/dashboard'/>" class="tf-btn tf-btn--primary tf-btn--sm">Khu vực Admin</a>
                    </c:when>
                    <c:otherwise>
                        <a href="<c:url value='/login'/>" class="tf-btn tf-btn--secondary tf-btn--sm">Đăng nhập</a>
                        <a href="<c:url value='/register'/>" class="tf-btn tf-btn--primary tf-btn--sm">Đăng ký</a>
                    </c:otherwise>
                </c:choose>
            </div>
        </nav>
    </div>
</header>
