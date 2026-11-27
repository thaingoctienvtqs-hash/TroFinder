<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" session="false" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<div class="tf-empty-state">
    <div class="tf-empty-state__icon" aria-hidden="true">
        <svg width="24" height="24" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round">
            <rect x="3" y="4" width="18" height="16" rx="2"></rect>
            <line x1="7" y1="9" x2="17" y2="9"></line>
            <line x1="7" y1="13" x2="13" y2="13"></line>
        </svg>
    </div>
    <c:if test="${not empty requestScope.emptyBadge}">
        <span class="tf-badge tf-badge--neutral"><c:out value="${requestScope.emptyBadge}"/></span>
    </c:if>
    <h3 class="tf-empty-state__title"><c:out value="${not empty requestScope.emptyTitle ? requestScope.emptyTitle : 'Chưa có dữ liệu hiển thị'}"/></h3>
    <p class="tf-empty-state__desc"><c:out value="${not empty requestScope.emptyDesc ? requestScope.emptyDesc : 'Nội dung sẽ hiển thị tại đây khi module tương ứng được triển khai.'}"/></p>
</div>
