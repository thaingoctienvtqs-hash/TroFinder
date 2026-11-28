<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" session="false" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<c:set var="adminTitle" value="Quản lý người dùng"/>
<%@ include file="layout-start.jspf" %>
<form method="get" action="<c:url value='/admin/users'/>" class="tf-card tf-cluster">
    <label>Tên hoặc email <input class="tf-input" name="keyword" maxlength="255" value="<c:out value='${keyword}'/>"></label>
    <label>Trạng thái
        <select class="tf-select" name="status">
            <option value="ALL" ${status == 'ALL' ? 'selected' : ''}>Tất cả</option>
            <option value="ACTIVE" ${status == 'ACTIVE' ? 'selected' : ''}>Hoạt động</option>
            <option value="LOCKED" ${status == 'LOCKED' ? 'selected' : ''}>Đã khóa</option>
        </select>
    </label>
    <button class="tf-btn tf-btn--primary" type="submit">Lọc</button>
</form>
<c:if test="${empty users}"><p>Không có tài khoản phù hợp.</p></c:if>
<c:if test="${not empty users}">
    <div class="tf-table-wrap">
        <table class="tf-table">
            <caption>Danh sách tài khoản</caption>
            <thead><tr><th scope="col">Họ tên</th><th scope="col">Email</th><th scope="col">Điện thoại</th>
                <th scope="col">Vai trò</th><th scope="col">Trạng thái</th><th scope="col">Ngày tạo</th><th scope="col">Thao tác</th></tr></thead>
            <tbody>
            <c:forEach var="user" items="${users}">
                <tr data-tf-admin-user="${user.id}">
                    <td><c:out value="${user.fullName}"/></td><td><c:out value="${user.email}"/></td>
                    <td><c:out value="${user.phone}"/></td><td><c:out value="${user.role}"/></td>
                    <td><c:out value="${user.status}"/></td><td><c:out value="${user.createdAt}"/></td>
                    <td>
                        <c:if test="${user.role == 'USER' or user.status == 'LOCKED'}">
                            <c:url var="action" value="${user.status == 'LOCKED' ? '/admin/users/unlock' : '/admin/users/lock'}"/>
                            <form method="post" action="<c:out value='${action}'/>">
                                <input type="hidden" name="csrfToken" value="<c:out value='${csrfToken}'/>">
                                <input type="hidden" name="id" value="${user.id}">
                                <button class="tf-btn tf-btn--secondary" type="submit">
                                    <c:out value="${user.status == 'LOCKED' ? 'Mở khóa' : 'Khóa'}"/>
                                </button>
                            </form>
                        </c:if>
                    </td>
                </tr>
            </c:forEach>
            </tbody>
        </table>
    </div>
</c:if>
<c:set var="listRoute" value="/admin/users"/>
<%@ include file="pagination.jspf" %>
<%@ include file="layout-end.jspf" %>
