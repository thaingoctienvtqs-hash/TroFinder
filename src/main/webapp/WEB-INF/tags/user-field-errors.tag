<%@ tag pageEncoding="UTF-8" body-content="empty" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<c:if test="${not empty requestScope.fieldErrors}">
    <ul class="tf-alert tf-alert--danger" role="alert">
        <c:forEach var="error" items="${requestScope.fieldErrors}">
            <li data-tf-field-error="<c:out value='${error.key}'/>"><c:out value="${error.value}"/></li>
        </c:forEach>
    </ul>
</c:if>
