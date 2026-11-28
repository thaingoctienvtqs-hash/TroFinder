<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" session="false" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<div class="tf-sidebar-backdrop" data-tf-sidebar-backdrop aria-hidden="true"></div>
<aside id="tf-workspace-sidebar" class="tf-sidebar tf-sidebar--user" aria-label="Menu tài khoản thành viên">
    <div class="tf-sidebar__head">
        <a href="<c:url value='/home'/>" class="tf-brand" aria-label="TroFinder Trang chủ">
            <jsp:include page="/WEB-INF/views/layout/brand-logo.jsp"/>
        </a>
        <button type="button" class="tf-sidebar__close" data-tf-sidebar-close aria-label="Đóng menu tài khoản">
            <svg width="20" height="20" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" aria-hidden="true">
                <line x1="18" y1="6" x2="6" y2="18"></line>
                <line x1="6" y1="6" x2="18" y2="18"></line>
            </svg>
        </button>
    </div>

    <div class="tf-side-nav">
        <span class="tf-sidebar__section-label">Tài khoản</span>
        <a href="<c:url value='/user/account'/>"
           class="tf-side-item ${requestScope.activeWorkspaceNav == 'account' ? 'is-active' : ''}"
           <c:if test="${requestScope.activeWorkspaceNav == 'account'}">aria-current="page"</c:if>>
            <span class="tf-side-item__label">
                <svg width="18" height="18" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" aria-hidden="true">
                    <path d="M20 21v-2a4 4 0 0 0-4-4H8a4 4 0 0 0-4 4v2"></path>
                    <circle cx="12" cy="7" r="4"></circle>
                </svg>
                <span>Tổng quan tài khoản</span>
            </span>
        </a>

        <span class="tf-sidebar__section-label tf-mt-4">Quản lý phòng</span>
        <a href="<c:url value='/user/profile'/>"
           class="tf-side-item ${requestScope.activeWorkspaceNav == 'profile' ? 'is-active' : ''}"
           <c:if test="${requestScope.activeWorkspaceNav == 'profile'}">aria-current="page"</c:if>>
            <span class="tf-side-item__label">
                <svg width="18" height="18" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" aria-hidden="true">
                    <path d="M12 20h9"></path>
                    <path d="M16.5 3.5a2.121 2.121 0 0 1 3 3L7 19l-4 1 1-4L16.5 3.5z"></path>
                </svg>
                <span>Hồ sơ cá nhân</span>
            </span>
        </a>
        <a href="<c:url value='/user/rooms'/>"
           class="tf-side-item ${requestScope.activeWorkspaceNav == 'my-rooms' ? 'is-active' : ''}"
           <c:if test="${requestScope.activeWorkspaceNav == 'my-rooms'}">aria-current="page"</c:if>>
            <span class="tf-side-item__label">
                <svg width="18" height="18" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" aria-hidden="true">
                    <path d="M3 9l9-7 9 7v11a2 2 0 0 1-2 2H5a2 2 0 0 1-2-2z"></path>
                </svg>
                <span>Tin phòng của tôi</span>
            </span>
        </a>
        <a href="<c:url value='/user/favorites'/>"
           class="tf-side-item ${requestScope.activeWorkspaceNav == 'favorites' ? 'is-active' : ''}"
           <c:if test="${requestScope.activeWorkspaceNav == 'favorites'}">aria-current="page"</c:if>>
            <span class="tf-side-item__label">
                <svg width="18" height="18" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" aria-hidden="true">
                    <path d="M20.84 4.61a5.5 5.5 0 0 0-7.78 0L12 5.67l-1.06-1.06a5.5 5.5 0 0 0-7.78 7.78l1.06 1.06L12 21.23l7.78-7.78 1.06-1.06a5.5 5.5 0 0 0 0-7.78z"></path>
                </svg>
                <span>Phòng đã lưu</span>
            </span>
        </a>
    </div>

    <div class="tf-sidebar__footer">
        <a href="<c:url value='/home'/>" class="tf-side-item">
            <span class="tf-side-item__label">
                <svg width="18" height="18" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" aria-hidden="true">
                    <polyline points="15 18 9 12 15 6"></polyline>
                </svg>
                <span>Trang chủ</span>
            </span>
        </a>
    </div>
</aside>
