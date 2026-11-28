<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" session="false" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%@ taglib prefix="tf" tagdir="/WEB-INF/tags" %>
<tf:user-page title="Phòng đã lưu" marker="favorites">
    <c:if test="${empty rooms and empty hiddenFavoriteRoomIds}"><p>Chưa lưu tin nào.</p></c:if>
    <c:forEach var="room" items="${rooms}">
        <section class="tf-stack-sm">
            <tf:room-card card="${room}"/>
            <form method="post" action="<c:url value='/user/favorites/toggle'/>">
                <input type="hidden" name="csrfToken" value="<c:out value='${requestScope.csrfToken}'/>">
                <input type="hidden" name="roomId" value="${room.id}">
                <input type="hidden" name="returnTo" value="favorites">
                <button type="submit" class="tf-btn tf-btn--secondary">Bỏ lưu</button>
            </form>
        </section>
    </c:forEach>
    <c:forEach var="hiddenId" items="${hiddenFavoriteRoomIds}">
        <section class="tf-card" data-tf-hidden-favorite="${hiddenId}">
            <p>Tin này hiện không còn hiển thị công khai.</p>
            <form method="post" action="<c:url value='/user/favorites/toggle'/>">
                <input type="hidden" name="csrfToken" value="<c:out value='${requestScope.csrfToken}'/>">
                <input type="hidden" name="roomId" value="${hiddenId}">
                <input type="hidden" name="returnTo" value="favorites">
                <button type="submit" class="tf-btn tf-btn--secondary">Bỏ lưu</button>
            </form>
        </section>
    </c:forEach>
</tf:user-page>
