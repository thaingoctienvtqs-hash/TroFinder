<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" session="false" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%@ taglib prefix="fn" uri="jakarta.tags.functions" %>
<c:set var="isAreas" value="${catalog == 'areas'}"/>
<c:set var="basePath" value="${isAreas ? '/admin/catalog/areas' : '/admin/catalog/amenities'}"/>
<c:set var="createUrl" value="${basePath}/create"/>
<c:set var="updateUrl" value="${basePath}/update"/>
<c:set var="deleteUrl" value="${basePath}/delete"/>
<c:set var="adminTitle" value="${isAreas ? 'Quản lý khu vực' : 'Quản lý tiện nghi'}" scope="request"/>
<c:set var="adminSubtitle" value="${isAreas ? 'Quản lý danh sách quận/huyện phục vụ bộ lọc tìm kiếm và đăng tin phòng trọ.' : 'Quản lý danh sách tiện nghi phòng trọ hiển thị cho chủ tin và người thuê.'}" scope="request"/>
<c:set var="itemCount" value="${empty items ? 0 : fn:length(items)}"/>
<%@ include file="/WEB-INF/views/admin/layout-start.jspf" %>

<nav class="tf-admin-tabs" aria-label="Chuyển đổi danh mục">
    <a class="tf-admin-tab ${isAreas ? 'is-active' : ''}" href="<c:url value='/admin/catalog/areas'/>"
       <c:if test="${isAreas}">aria-current="page"</c:if>>
        <span>Khu vực</span>
        <c:if test="${isAreas}"><span class="tf-admin-tab__count">${itemCount}</span></c:if>
    </a>
    <a class="tf-admin-tab ${!isAreas ? 'is-active' : ''}" href="<c:url value='/admin/catalog/amenities'/>"
       <c:if test="${!isAreas}">aria-current="page"</c:if>>
        <span>Tiện nghi</span>
        <c:if test="${!isAreas}"><span class="tf-admin-tab__count">${itemCount}</span></c:if>
    </a>
</nav>

<section class="tf-admin-panel" aria-label="Thêm mục mới">
    <div class="tf-admin-panel__head">
        <div>
            <h3 class="tf-admin-panel__title"><c:out value="${isAreas ? 'Thêm khu vực mới' : 'Thêm tiện nghi mới'}"/></h3>
            <p class="tf-admin-panel__sub">Tên không được trùng với mục hiện có và tối đa 100 ký tự.</p>
        </div>
    </div>
    <form class="tf-admin-catalog-create" method="post" action="<c:url value='${createUrl}'/>">
        <input type="hidden" name="csrfToken" value="<c:out value='${requestScope.csrfToken}'/>">
        <div class="tf-field tf-admin-catalog-create__field">
            <div class="tf-between">
                <label class="tf-label" for="catalog-new-name"><c:out value="${isAreas ? 'Tên khu vực mới' : 'Tên tiện nghi mới'}"/></label>
                <span class="tf-admin-char-counter" data-tf-char-count>0 / 100 ký tự</span>
            </div>
            <input id="catalog-new-name" class="tf-input" type="text" name="name" maxlength="100" data-tf-char-input
                   placeholder="<c:out value='${isAreas ? "Ví dụ: Hòa Vang" : "Ví dụ: Ban công riêng"}'/>">
        </div>
        <button type="submit" class="tf-btn tf-btn--primary">
            <svg width="16" height="16" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2.2" aria-hidden="true">
                <line x1="12" y1="5" x2="12" y2="19"></line>
                <line x1="5" y1="12" x2="19" y2="12"></line>
            </svg>
            <c:out value="${isAreas ? 'Thêm khu vực' : 'Thêm tiện nghi'}"/>
        </button>
    </form>
</section>

<c:choose>
    <c:when test="${empty items}">
        <div class="tf-empty-state tf-card">
            <div class="tf-empty-state__icon" aria-hidden="true">
                <svg width="24" height="24" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2">
                    <rect x="3" y="4" width="18" height="16" rx="2"></rect>
                    <line x1="7" y1="9" x2="17" y2="9"></line>
                    <line x1="7" y1="14" x2="13" y2="14"></line>
                </svg>
            </div>
            <h3 class="tf-empty-state__title"><c:out value="${isAreas ? 'Chưa có khu vực nào' : 'Chưa có tiện nghi nào'}"/></h3>
            <p class="tf-empty-state__desc">Sử dụng biểu mẫu phía trên để tạo mục đầu tiên trong danh mục.</p>
        </div>
    </c:when>
    <c:otherwise>
        <section class="tf-card tf-card--padded tf-stack-sm" aria-label="Danh sách danh mục">
            <div class="tf-between">
                <h3 class="tf-admin-panel__title"><c:out value="${isAreas ? 'Danh sách khu vực' : 'Danh sách tiện nghi'}"/></h3>
                <span class="tf-text-xs tf-text-muted"><strong><c:out value="${itemCount}"/></strong> mục hiện có</span>
            </div>
            <ul class="tf-admin-catalog-list">
                <c:forEach var="item" items="${items}">
                    <li class="tf-admin-catalog-row" data-tf-catalog-item="${item.id}">
                        <form class="tf-admin-catalog-edit" method="post" action="<c:url value='${updateUrl}'/>">
                            <input type="hidden" name="csrfToken" value="<c:out value='${requestScope.csrfToken}'/>">
                            <input type="hidden" name="id" value="${item.id}">
                            <label class="tf-sr-only" for="catalog-item-${item.id}">Tên <c:out value="${item.name}"/></label>
                            <input id="catalog-item-${item.id}" class="tf-input" type="text" name="name" maxlength="100"
                                   value="<c:out value='${item.name}'/>" aria-label="Tên <c:out value='${isAreas ? "khu vực" : "tiện nghi"}'/>">
                            <button type="submit" class="tf-btn tf-btn--secondary tf-btn--sm">Lưu tên</button>
                        </form>

                        <details class="tf-confirm-disclosure" data-tf-confirm-disclosure>
                            <summary class="tf-btn tf-btn--danger-outline tf-btn--sm">Xóa</summary>
                            <div class="tf-confirm-disclosure__panel" role="group" aria-label="Xác nhận xóa mục danh mục">
                                <p class="tf-confirm-disclosure__text">
                                    Xóa <strong><c:out value="${item.name}"/></strong>? Hệ thống sẽ từ chối nếu đang có tin phòng tham chiếu mục này.
                                </p>
                                <div class="tf-confirm-disclosure__btns">
                                    <form method="post" action="<c:url value='${deleteUrl}'/>">
                                        <input type="hidden" name="csrfToken" value="<c:out value='${requestScope.csrfToken}'/>">
                                        <input type="hidden" name="id" value="${item.id}">
                                        <button type="submit" class="tf-btn tf-btn--danger-outline tf-btn--sm">Xác nhận xóa</button>
                                    </form>
                                    <button type="button" class="tf-btn tf-btn--ghost tf-btn--sm" data-tf-confirm-cancel>Hủy</button>
                                </div>
                            </div>
                        </details>
                    </li>
                </c:forEach>
            </ul>
        </section>
    </c:otherwise>
</c:choose>

<%@ include file="/WEB-INF/views/admin/layout-end.jspf" %>
