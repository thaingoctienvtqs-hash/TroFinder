<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" session="false" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<c:set var="adminTitle" value="${catalog == 'areas' ? 'Quản lý khu vực' : 'Quản lý tiện nghi'}"/>
<%@ include file="layout-start.jspf" %>
<nav aria-label="Danh mục" class="tf-cluster">
    <a href="<c:url value='/admin/catalog/areas'/>" <c:if test="${catalog == 'areas'}">aria-current="page"</c:if>>Khu vực</a>
    <a href="<c:url value='/admin/catalog/amenities'/>" <c:if test="${catalog == 'amenities'}">aria-current="page"</c:if>>Tiện nghi</a>
</nav>
<c:url var="createUrl" value="/admin/catalog/${catalog}/create"/>
<c:url var="updateUrl" value="/admin/catalog/${catalog}/update"/>
<c:url var="deleteUrl" value="/admin/catalog/${catalog}/delete"/>
<form method="post" action="<c:out value='${createUrl}'/>" class="tf-card tf-cluster">
    <input type="hidden" name="csrfToken" value="<c:out value='${csrfToken}'/>">
    <label>Tên mới <input class="tf-input" name="name" maxlength="100" required></label>
    <button class="tf-btn tf-btn--primary" type="submit">Thêm</button>
</form>
<c:if test="${empty items}"><p>Danh mục chưa có mục nào.</p></c:if>
<c:forEach var="item" items="${items}">
    <article class="tf-card tf-cluster" data-tf-catalog-item="${item.id}">
        <form method="post" action="<c:out value='${updateUrl}'/>">
            <input type="hidden" name="csrfToken" value="<c:out value='${csrfToken}'/>">
            <input type="hidden" name="id" value="${item.id}">
            <label>Tên <input class="tf-input" name="name" maxlength="100" value="<c:out value='${item.name}'/>" required></label>
            <button class="tf-btn tf-btn--secondary" type="submit">Lưu</button>
        </form>
        <details><summary>Xóa</summary>
            <form method="post" action="<c:out value='${deleteUrl}'/>">
                <input type="hidden" name="csrfToken" value="<c:out value='${csrfToken}'/>">
                <input type="hidden" name="id" value="${item.id}">
                <button class="tf-btn tf-btn--danger-outline" type="submit">Xác nhận xóa</button>
            </form>
        </details>
    </article>
</c:forEach>
<%@ include file="layout-end.jspf" %>
