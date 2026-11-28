<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" session="false" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<header class="tf-topbar">
    <div class="tf-topbar__left">
        <button type="button" class="tf-nav-toggle tf-topbar__menu-btn" data-tf-sidebar-toggle aria-expanded="false" aria-controls="tf-workspace-sidebar" aria-label="Mở menu điều hướng">
            <svg width="18" height="18" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" aria-hidden="true">
                <line x1="3" y1="6" x2="21" y2="6"></line>
                <line x1="3" y1="12" x2="21" y2="12"></line>
                <line x1="3" y1="18" x2="21" y2="18"></line>
            </svg>
        </button>
        <div>
            <h1 class="tf-topbar__title"><c:out value="${requestScope.loggedUser.role == 'USER' ? 'Khu vực cá nhân' : (requestScope.loggedUser.role == 'ADMIN' ? 'Bảng điều khiển quản trị' : requestScope.accountArea)}"/></h1>
        </div>
    </div>

    <div class="tf-topbar__right">
        <span class="tf-user-pill">
            <span class="tf-badge ${requestScope.loggedUser.role == 'ADMIN' ? 'tf-badge--accent' : 'tf-badge--primary'}">
                <c:out value="${requestScope.loggedUser.role == 'USER' ? 'Thành viên' : (requestScope.loggedUser.role == 'ADMIN' ? 'Quản trị viên' : requestScope.loggedUser.role)}"/>
            </span>
            <span class="tf-user-pill__name"><c:out value="${requestScope.loggedUser.fullName}"/></span>
        </span>
        <form method="post" action="<c:url value='/logout'/>">
            <input type="hidden" name="csrfToken" value="<c:out value='${requestScope.csrfToken}'/>">
            <button type="submit" class="tf-btn tf-btn--danger-outline tf-btn--sm">Đăng xuất</button>
        </form>
    </div>
</header>
