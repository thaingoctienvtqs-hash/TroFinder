package vn.trofinder.controller.admin;

import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import vn.trofinder.model.bo.admin.AdminCatalogBO;
import vn.trofinder.model.bo.admin.AdminException;
import vn.trofinder.model.bo.catalog.CatalogBO;
import vn.trofinder.model.dao.admin.AdminCatalogDAO.Catalog;
import vn.trofinder.util.WebUtil;

import java.io.IOException;
import java.sql.SQLException;
import java.util.Map;

@WebServlet({"/admin/catalog/areas", "/admin/catalog/areas/create", "/admin/catalog/areas/update",
        "/admin/catalog/areas/delete", "/admin/catalog/amenities", "/admin/catalog/amenities/create",
        "/admin/catalog/amenities/update", "/admin/catalog/amenities/delete"})
public final class AdminCatalogServlet extends HttpServlet {
    private static final String AREAS = "/admin/catalog/areas";
    private static final String AMENITIES = "/admin/catalog/amenities";
    private final CatalogBO catalogRead = new CatalogBO();
    private final AdminCatalogBO catalogWrite = new AdminCatalogBO();

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response) throws IOException, ServletException {
        String path = request.getServletPath();
        if (!AREAS.equals(path) && !AMENITIES.equals(path)) {
            response.sendError(405);
            return;
        }
        try {
            render(request, response, AREAS.equals(path) ? Catalog.AREAS : Catalog.AMENITIES);
        } catch (SQLException error) {
            WebUtil.databaseError(response, error);
        }
    }

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response) throws IOException, ServletException {
        String path = request.getServletPath();
        if (AREAS.equals(path) || AMENITIES.equals(path)) {
            response.sendError(405);
            return;
        }
        Catalog catalog = path.startsWith(AREAS + "/") ? Catalog.AREAS : Catalog.AMENITIES;
        try {
            var actor = AdminView.actor(request);
            switch (path.substring(path.lastIndexOf('/') + 1)) {
                case "create" -> catalogWrite.create(actor, catalog, AdminView.text(request, "name"));
                case "update" -> catalogWrite.update(actor, catalog, AdminView.positive(AdminView.single(request, "id")),
                        AdminView.text(request, "name"));
                case "delete" -> catalogWrite.delete(actor, catalog, AdminView.positive(AdminView.single(request, "id")));
                default -> throw new IllegalArgumentException("operation");
            }
            AdminView.success(request, response, catalog == Catalog.AREAS ? AREAS : AMENITIES, "Đã cập nhật danh mục.");
        } catch (IllegalArgumentException error) {
            response.sendError(400);
        } catch (AdminException error) {
            if (error.getField() == null) {
                response.sendError(error.getStatus());
            } else {
                AdminView.fieldError(request, response, error);
                try {
                    render(request, response, catalog);
                } catch (SQLException failure) {
                    WebUtil.databaseError(response, failure);
                }
            }
        } catch (SQLException error) {
            WebUtil.databaseError(response, error);
        }
    }

    private void render(HttpServletRequest request, HttpServletResponse response, Catalog catalog)
            throws IOException, ServletException, SQLException {
        boolean areas = catalog == Catalog.AREAS;
        request.setAttribute("catalog", areas ? "areas" : "amenities");
        request.setAttribute("items", areas ? catalogRead.findAllAreas() : catalogRead.findAllAmenities());
        if (request.getAttribute("fieldErrors") == null) {
            request.setAttribute("fieldErrors", Map.of());
        }
        AdminView.forward(request, response, "catalog", "catalog");
    }
}
