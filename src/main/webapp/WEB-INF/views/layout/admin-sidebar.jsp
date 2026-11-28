<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" session="false" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<div class="tf-sidebar-backdrop" data-tf-sidebar-backdrop aria-hidden="true"></div>
<aside id="tf-workspace-sidebar" class="tf-sidebar tf-sidebar--admin" aria-label="Menu quản trị Admin">
    <div class="tf-sidebar__head">
        <a href="<c:url value='/home'/>" class="tf-brand tf-brand--inverse" aria-label="TroFinder Trang chủ">
            <jsp:include page="/WEB-INF/views/layout/brand-logo.jsp"/>
        </a>
        <button type="button" class="tf-sidebar__close" data-tf-sidebar-close aria-label="Đóng menu quản trị">
            <svg width="20" height="20" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" aria-hidden="true">
                <line x1="18" y1="6" x2="6" y2="18"></line>
                <line x1="6" y1="6" x2="18" y2="18"></line>
            </svg>
        </button>
    </div>

    <div class="tf-side-nav">
        <span class="tf-sidebar__section-label">Quản trị hệ thống</span>
        <a href="<c:url value='/admin/dashboard'/>"
           class="tf-side-item ${requestScope.activeWorkspaceNav == 'dashboard' ? 'is-active' : ''}"
           <c:if test="${requestScope.activeWorkspaceNav == 'dashboard'}">aria-current="page"</c:if>>
            <span class="tf-side-item__label">
                <svg width="18" height="18" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" aria-hidden="true">
                    <rect x="3" y="3" width="7" height="9" rx="1"></rect>
                    <rect x="14" y="3" width="7" height="5" rx="1"></rect>
                    <rect x="14" y="12" width="7" height="9" rx="1"></rect>
                    <rect x="3" y="16" width="7" height="5" rx="1"></rect>
                </svg>
                <span>Dashboard</span>
            </span>
        </a>

        <span class="tf-sidebar__section-label tf-mt-4">Quản lý</span>
        <a href="<c:url value='/admin/users'/>"
           class="tf-side-item ${requestScope.activeWorkspaceNav == 'users' ? 'is-active' : ''}"
           <c:if test="${requestScope.activeWorkspaceNav == 'users'}">aria-current="page"</c:if>>
            <span class="tf-side-item__label">
                <svg width="18" height="18" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" aria-hidden="true">
                    <path d="M17 21v-2a4 4 0 0 0-4-4H5a4 4 0 0 0-4 4v2"></path>
                    <circle cx="9" cy="7" r="4"></circle>
                    <path d="M23 21v-2a4 4 0 0 0-3-3.87"></path>
                    <path d="M16 3.13a4 4 0 0 1 0 7.75"></path>
                </svg>
                <span>Người dùng</span>
            </span>
        </a>
        <a href="<c:url value='/admin/rooms'/>"
           class="tf-side-item ${requestScope.activeWorkspaceNav == 'rooms' ? 'is-active' : ''}"
           <c:if test="${requestScope.activeWorkspaceNav == 'rooms'}">aria-current="page"</c:if>>
            <span class="tf-side-item__label">
                <svg width="18" height="18" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" aria-hidden="true">
                    <path d="M9 11l3 3L22 4"></path>
                    <path d="M21 12v7a2 2 0 0 1-2 2H5a2 2 0 0 1-2-2V5a2 2 0 0 1 2-2h11"></path>
                </svg>
                <span>Duyệt tin phòng</span>
            </span>
        </a>
        <a href="<c:url value='/admin/catalog/areas'/>"
           class="tf-side-item ${requestScope.activeWorkspaceNav == 'catalog' ? 'is-active' : ''}"
           <c:if test="${requestScope.activeWorkspaceNav == 'catalog'}">aria-current="page"</c:if>>
            <span class="tf-side-item__label">
                <svg width="18" height="18" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" aria-hidden="true">
                    <polygon points="12 2 2 7 12 12 22 7 12 2"></polygon>
                    <polyline points="2 17 12 22 22 17"></polyline>
                    <polyline points="2 12 12 17 22 12"></polyline>
                </svg>
                <span>Khu vực &amp; Tiện nghi</span>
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
