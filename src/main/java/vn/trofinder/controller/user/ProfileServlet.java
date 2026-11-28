package vn.trofinder.controller.user;

import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import vn.trofinder.model.bo.user.ProfileBO;
import vn.trofinder.model.bo.user.UserRoomException;
import vn.trofinder.util.WebUtil;

import java.io.IOException;
import java.sql.SQLException;

@WebServlet("/user/profile")
public final class ProfileServlet extends HttpServlet {
    private final ProfileBO profiles = new ProfileBO();

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response) throws IOException, ServletException {
        request.setAttribute("profile", UserView.actor(request));
        UserView.forward(request, response, "profile", "profile");
    }

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response) throws IOException, ServletException {
        request.setAttribute("profile", UserView.actor(request));
        try {
            String name = UserView.parameter(request, "fullName");
            String phone = UserView.parameter(request, "phone");
            request.setAttribute("submittedName", name);
            request.setAttribute("submittedPhone", phone);
            var updated = profiles.update(UserView.actor(request), name, phone,
                    UserView.parameter(request, "currentPassword"), UserView.parameter(request, "newPassword"),
                    UserView.parameter(request, "confirmation"));
            request.getSession(false).setAttribute(WebUtil.LOGGED_USER, updated);
            UserView.success(request, response, "/user/profile", "Đã cập nhật hồ sơ.");
        } catch (IllegalArgumentException error) {
            response.sendError(400);
        } catch (UserRoomException error) {
            if (error.getStatus() != 400) {
                response.sendError(error.getStatus());
                return;
            }
            response.setStatus(400);
            request.setAttribute("fieldErrors", error.getFieldErrors());
            UserView.forward(request, response, "profile", "profile");
        } catch (SQLException error) {
            WebUtil.databaseError(response, error);
        }
    }
}
