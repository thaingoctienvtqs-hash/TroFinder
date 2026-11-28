package vn.trofinder.controller.admin;

import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import vn.trofinder.model.bean.UserBean;
import vn.trofinder.model.bo.admin.AdminException;
import vn.trofinder.model.bo.admin.AdminUserBO;
import vn.trofinder.util.WebUtil;

import java.io.IOException;
import java.sql.SQLException;

@WebServlet({"/admin/users", "/admin/users/lock", "/admin/users/unlock"})
public final class AdminUserServlet extends HttpServlet {
    private static final String LIST = "/admin/users";
    private final AdminUserBO users = new AdminUserBO();

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response) throws IOException, ServletException {
        if (!LIST.equals(request.getServletPath())) {
            response.sendError(405);
            return;
        }
        try {
            String keyword = AdminView.text(request, "keyword");
            if (keyword.length() > 255) {
                throw new IllegalArgumentException("keyword");
            }
            String input = AdminView.text(request, "status");
            UserBean.Status status = input.isEmpty() || "ALL".equals(input) ? null : UserBean.Status.valueOf(input);
            var page = users.search(keyword, status, AdminView.page(request));
            request.setAttribute("users", page.getItems());
            request.setAttribute("page", page);
            request.setAttribute("keyword", keyword);
            request.setAttribute("status", status == null ? "ALL" : status.name());
            AdminView.forward(request, response, "users", "users");
        } catch (IllegalArgumentException error) {
            response.sendError(400);
        } catch (SQLException error) {
            WebUtil.databaseError(response, error);
        }
    }

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response) throws IOException {
        if (LIST.equals(request.getServletPath())) {
            response.sendError(405);
            return;
        }
        try {
            int id = AdminView.positive(AdminView.single(request, "id"));
            boolean lock = "/admin/users/lock".equals(request.getServletPath());
            users.changeStatus(AdminView.actor(request), id, lock ? UserBean.Status.LOCKED : UserBean.Status.ACTIVE);
            AdminView.success(request, response, LIST, lock ? "Đã khóa tài khoản." : "Đã mở khóa tài khoản.");
        } catch (IllegalArgumentException error) {
            response.sendError(400);
        } catch (AdminException error) {
            response.sendError(error.getStatus());
        } catch (SQLException error) {
            WebUtil.databaseError(response, error);
        }
    }
}
