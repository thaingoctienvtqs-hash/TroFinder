<%@ tag pageEncoding="UTF-8" body-content="scriptless" %>
<%@ attribute name="title" required="true" %>
<%@ attribute name="marker" required="true" %>
<%@ attribute name="subtitle" required="false" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<c:set var="pageTitle" value="${title} | TroFinder" scope="request"/>
<!doctype html>
<html lang="vi">
<head><jsp:include page="/WEB-INF/views/layout/head.jsp"/></head>
<body class="tf-workspace-body" data-tf-page="${marker}" data-tf-role="USER">
    <a href="#main-content" class="tf-skip-link">Chuyển đến nội dung chính</a>
    <div class="tf-workspace">
        <jsp:include page="/WEB-INF/views/layout/user-sidebar.jsp"/>
        <div class="tf-workspace-main">
            <jsp:include page="/WEB-INF/views/layout/workspace-topbar.jsp"/>
            <main id="main-content" class="tf-workspace-content">
                <div class="tf-ws-header">
                    <div>
                        <h2 class="tf-ws-header__title"><c:out value="${title}"/></h2>
                        <c:if test="${not empty subtitle}">
                            <p class="tf-ws-header__sub"><c:out value="${subtitle}"/></p>
                        </c:if>
                    </div>
                </div>
                <c:if test="${not empty requestScope.flashSuccess}">
                    <p role="status" class="tf-alert tf-alert--success"><c:out value="${requestScope.flashSuccess}"/></p>
                </c:if>
                <jsp:doBody/>
            </main>
        </div>
    </div>
</body>
</html>
