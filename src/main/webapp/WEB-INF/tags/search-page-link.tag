<%@ tag pageEncoding="UTF-8" body-content="empty" %>
<%@ attribute name="filter" required="true" type="vn.trofinder.model.bean.RoomFilterBean" %>
<%@ attribute name="target" required="true" type="java.lang.Integer" %>
<%@ attribute name="label" required="true" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<c:url var="pageUrl" value="/rooms">
    <c:param name="page" value="${target}"/>
    <c:param name="sort" value="${filter.sort}"/>
    <c:if test="${not empty filter.keyword}"><c:param name="keyword" value="${filter.keyword}"/></c:if>
    <c:if test="${not empty filter.areaId}"><c:param name="areaId" value="${filter.areaId}"/></c:if>
    <c:if test="${not empty filter.minPrice}"><c:param name="minPrice" value="${filter.minPrice}"/></c:if>
    <c:if test="${not empty filter.maxPrice}"><c:param name="maxPrice" value="${filter.maxPrice}"/></c:if>
    <c:if test="${not empty filter.minArea}"><c:param name="minArea" value="${filter.minArea}"/></c:if>
    <c:if test="${not empty filter.maxArea}"><c:param name="maxArea" value="${filter.maxArea}"/></c:if>
    <c:if test="${filter.includeRented}"><c:param name="includeRented" value="true"/></c:if>
    <c:forEach var="id" items="${filter.amenityIds}"><c:param name="amenityId" value="${id}"/></c:forEach>
</c:url>
<a class="tf-btn tf-btn--secondary" href="<c:out value='${pageUrl}'/>"><c:out value="${label}"/></a>
