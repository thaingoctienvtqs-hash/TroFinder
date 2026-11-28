<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" session="false" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%@ taglib prefix="fn" uri="jakarta.tags.functions" %>
<%@ taglib prefix="tf" tagdir="/WEB-INF/tags" %>
<c:set var="usePublicCss" value="true" scope="request"/>
<c:set var="savedCount" value="${empty rooms ? 0 : fn:length(rooms)}"/>
<tf:user-page title="Phòng đã lưu" marker="favorites" subtitle="Các phòng trọ bạn đã đánh dấu để tiện theo dõi và so sánh.">
    <div class="tf-between">
        <p class="tf-text-sm tf-text-muted">
            Đang hiển thị: <strong><c:out value="${savedCount}"/></strong> phòng khả dụng
        </p>
        <a class="tf-btn tf-btn--secondary tf-btn--sm" href="<c:url value='/rooms'/>">Tìm thêm phòng</a>
    </div>

    <c:choose>
        <c:when test="${empty rooms and empty hiddenFavoriteRoomIds}">
            <div class="tf-empty-state tf-card">
                <div class="tf-empty-state__icon" aria-hidden="true">
                    <svg width="24" height="24" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2">
                        <path d="M20.84 4.61a5.5 5.5 0 0 0-7.78 0L12 5.67l-1.06-1.06a5.5 5.5 0 0 0-7.78 7.78l1.06 1.06L12 21.23l7.78-7.78 1.06-1.06a5.5 5.5 0 0 0 0-7.78z"></path>
                    </svg>
                </div>
                <h3 class="tf-empty-state__title">Bạn chưa lưu tin phòng nào</h3>
                <p class="tf-empty-state__desc">
                    Nhấn nút Lưu tin trên trang chủ, kết quả tìm kiếm hoặc chi tiết phòng để giữ lại những lựa chọn ưng ý nhất.
                </p>
                <a class="tf-btn tf-btn--primary" href="<c:url value='/rooms'/>">Khám phá phòng trọ</a>
            </div>
        </c:when>
        <c:otherwise>
            <c:if test="${not empty rooms}">
                <div class="tf-grid tf-grid--3">
                    <c:forEach var="room" items="${rooms}">
                        <tf:room-card card="${room}" layout="grid" returnTo="favorites" favorited="true"/>
                    </c:forEach>
                </div>
            </c:if>

            <c:if test="${not empty hiddenFavoriteRoomIds}">
                <section class="tf-stack-md tf-mt-4" aria-label="Tin không còn khả dụng">
                    <h3 class="tf-card__title">Tin không còn hiển thị công khai</h3>
                    <div class="tf-grid tf-grid--3">
                        <c:forEach var="hiddenId" items="${hiddenFavoriteRoomIds}">
                            <section class="tf-hidden-fav-card" data-tf-hidden-favorite="${hiddenId}">
                                <div class="tf-hidden-fav-card__head">
                                    <svg width="20" height="20" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" aria-hidden="true" style="flex-shrink: 0; margin-top: 2px;">
                                        <circle cx="12" cy="12" r="10"></circle>
                                        <line x1="12" y1="8" x2="12" y2="12"></line>
                                        <line x1="12" y1="16" x2="12.01" y2="16"></line>
                                    </svg>
                                    <p>Tin này hiện không còn hiển thị công khai hoặc đang tạm ẩn.</p>
                                </div>
                                <form method="post" action="<c:url value='/user/favorites/toggle'/>">
                                    <input type="hidden" name="csrfToken" value="<c:out value='${requestScope.csrfToken}'/>">
                                    <input type="hidden" name="roomId" value="${hiddenId}">
                                    <input type="hidden" name="returnTo" value="favorites">
                                    <button type="submit" class="tf-btn tf-btn--secondary tf-btn--sm">Bỏ lưu</button>
                                </form>
                            </section>
                        </c:forEach>
                    </div>
                </section>
            </c:if>
        </c:otherwise>
    </c:choose>
</tf:user-page>
