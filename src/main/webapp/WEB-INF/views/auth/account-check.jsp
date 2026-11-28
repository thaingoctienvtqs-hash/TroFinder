<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" session="false" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<c:set var="pageTitle" value="${requestScope.loggedUser.role == 'ADMIN' ? 'Quản trị hệ thống' : 'Khu vực cá nhân'} | TroFinder" scope="request"/>
<!doctype html>
<html lang="vi">
<head>
    <jsp:include page="/WEB-INF/views/layout/head.jsp"/>
</head>
<body class="tf-workspace-body" data-tf-page="account" data-tf-role="<c:out value='${requestScope.loggedUser.role}'/>">
    <a href="#main-content" class="tf-skip-link">Chuyển đến nội dung chính</a>
    <div class="tf-workspace">
        <c:choose>
            <c:when test="${requestScope.loggedUser.role == 'ADMIN'}">
                <c:set var="activeWorkspaceNav" value="dashboard" scope="request"/>
                <jsp:include page="/WEB-INF/views/layout/admin-sidebar.jsp"/>
            </c:when>
            <c:otherwise>
                <c:set var="activeWorkspaceNav" value="account" scope="request"/>
                <jsp:include page="/WEB-INF/views/layout/user-sidebar.jsp"/>
            </c:otherwise>
        </c:choose>

        <div class="tf-workspace-main">
            <jsp:include page="/WEB-INF/views/layout/workspace-topbar.jsp"/>

            <main id="main-content" class="tf-workspace-content">
                <c:choose>
                    <c:when test="${requestScope.loggedUser.role == 'ADMIN'}">
                        <jsp:include page="/WEB-INF/views/layout/admin-dashboard-shell.jsp"/>
                    </c:when>
                    <c:otherwise>
                        <jsp:include page="/WEB-INF/views/layout/user-account-shell.jsp"/>
                    </c:otherwise>
                </c:choose>
            </main>
        </div>
    </div>
</body>
</html>
