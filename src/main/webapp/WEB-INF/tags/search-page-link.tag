<%@ tag language="java" pageEncoding="UTF-8" body-content="empty" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%@ attribute name="filter" required="true" type="vn.trofinder.model.bean.RoomFilterBean" %>
<%@ attribute name="target" required="true" type="java.lang.Integer" %>
<%@ attribute name="label" required="true" type="java.lang.String" %>
<%@ attribute name="cssClass" required="false" type="java.lang.String" %>
<%@ attribute name="current" required="false" type="java.lang.Boolean" %>
<%@ attribute name="ariaLabel" required="false" type="java.lang.String" %>
<c:url value="/rooms" var="pageUrl">
    <c:param name="page" value="${target}"/>
    <c:if test="${not empty filter.keyword}"><c:param name="keyword" value="${filter.keyword}"/></c:if>
    <c:if test="${filter.areaId != null}"><c:param name="areaId" value="${filter.areaId}"/></c:if>
    <c:if test="${filter.minPrice != null}"><c:param name="minPrice" value="${filter.minPrice}"/></c:if>
    <c:if test="${filter.maxPrice != null}"><c:param name="maxPrice" value="${filter.maxPrice}"/></c:if>
    <c:if test="${filter.minArea != null}"><c:param name="minArea" value="${filter.minArea}"/></c:if>
    <c:if test="${filter.maxArea != null}"><c:param name="maxArea" value="${filter.maxArea}"/></c:if>
    <c:if test="${filter.includeRented}"><c:param name="includeRented" value="true"/></c:if>
    <c:forEach items="${filter.amenityIds}" var="aid">
        <c:param name="amenityId" value="${aid}"/>
    </c:forEach>
    <c:if test="${not empty filter.sort}"><c:param name="sort" value="${filter.sort}"/></c:if>
</c:url>
<a href="${pageUrl}"
   class="${empty cssClass ? 'tf-page-btn' : cssClass}${current ? ' is-current' : ''}"
   <c:if test="${current}">aria-current="page"</c:if>
   <c:if test="${not empty ariaLabel}">aria-label="<c:out value='${ariaLabel}'/>"</c:if>><c:out value="${label}"/></a>
