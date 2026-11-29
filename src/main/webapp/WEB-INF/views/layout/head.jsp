<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" session="false" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<meta charset="UTF-8">
<meta name="viewport" content="width=device-width, initial-scale=1.0">
<title><c:out value="${not empty requestScope.pageTitle ? requestScope.pageTitle : 'TroFinder'}"/></title>
<link rel="icon" type="image/svg+xml" href="<c:url value='/assets/images/favicon.svg'/>">
<link rel="stylesheet" href="<c:url value='/assets/css/tokens.css'/>">
<link rel="stylesheet" href="<c:url value='/assets/css/common.css'/>">
<link rel="stylesheet" href="<c:url value='/assets/css/workspace.css'/>">
<c:if test="${requestScope.usePublicCss}">
    <link rel="stylesheet" href="<c:url value='/assets/css/public.css'/>">
</c:if>
<c:if test="${requestScope.useAdminCss}">
    <link rel="stylesheet" href="<c:url value='/assets/css/admin-workspace.css'/>">
</c:if>
<script src="<c:url value='/assets/js/common.js'/>" charset="UTF-8" defer></script>
<c:if test="${requestScope.useWorkspaceJs}">
    <script src="<c:url value='/assets/js/user-workspace.js'/>" charset="UTF-8" defer></script>
</c:if>
<c:if test="${requestScope.useAdminJs}">
    <script src="<c:url value='/assets/js/admin-workspace.js'/>" charset="UTF-8" defer></script>
</c:if>
