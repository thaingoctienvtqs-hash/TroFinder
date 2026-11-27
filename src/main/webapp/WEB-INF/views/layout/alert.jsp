<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" session="false" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<c:if test="${not empty requestScope.alertMessage}">
    <c:set var="tfAlertVariant" value="${not empty requestScope.alertType ? requestScope.alertType : 'info'}"/>
    <c:set var="tfAlertRole" value="${tfAlertVariant == 'danger' ? 'alert' : 'status'}"/>
    <div class="tf-alert tf-alert--<c:out value='${tfAlertVariant}'/>" role="<c:out value='${tfAlertRole}'/>">
        <svg class="tf-alert__icon" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true">
            <circle cx="12" cy="12" r="10"></circle>
            <line x1="12" y1="8" x2="12" y2="12"></line>
            <line x1="12" y1="16" x2="12.01" y2="16"></line>
        </svg>
        <div class="tf-alert__body">
            <c:if test="${not empty requestScope.alertTitle}">
                <span class="tf-alert__title"><c:out value="${requestScope.alertTitle}"/></span>
            </c:if>
            <span><c:out value="${requestScope.alertMessage}"/></span>
        </div>
    </div>
</c:if>
