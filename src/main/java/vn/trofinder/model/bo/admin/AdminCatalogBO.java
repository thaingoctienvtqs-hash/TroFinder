package vn.trofinder.model.bo.admin;

import vn.trofinder.model.bean.UserBean;
import vn.trofinder.model.dao.admin.AdminCatalogDAO;
import vn.trofinder.model.dao.admin.AdminCatalogDAO.Catalog;

import java.sql.SQLException;

public final class AdminCatalogBO {
    private final AdminCatalogDAO dao = new AdminCatalogDAO();

    public void create(UserBean actor, Catalog catalog, String input) throws SQLException, AdminException {
        String name = validName(input);
        run(actor, db -> dao.create(db, catalog, name));
    }

    public void update(UserBean actor, Catalog catalog, int id, String input) throws SQLException, AdminException {
        String name = validName(input);
        run(actor, db -> {
            if (!dao.update(db, catalog, id, name)) {
                throw new AdminException(404);
            }
        });
    }

    public void delete(UserBean actor, Catalog catalog, int id) throws SQLException, AdminException {
        run(actor, db -> {
            if (!dao.delete(db, catalog, id)) {
                throw new AdminException(404);
            }
        });
    }

    private static String validName(String input) throws AdminException {
        String name = input == null ? "" : input.strip();
        if (name.isEmpty() || name.codePointCount(0, name.length()) > 100) {
            throw new AdminException(400, "name", "Nhập tên từ 1 đến 100 ký tự.");
        }
        return name;
    }

    private static void run(UserBean actor, AdminWrite.Change action) throws SQLException, AdminException {
        try {
            AdminWrite.run(actor, action);
        } catch (SQLException error) {
            if ("23000".equals(error.getSQLState()) && error.getErrorCode() == 1062) {
                throw new AdminException(409, "name", "Tên này đã tồn tại.");
            }
            if ("23000".equals(error.getSQLState()) && error.getErrorCode() == 1451) {
                throw new AdminException(409, "id", "Mục này đang được tin phòng sử dụng.");
            }
            throw error;
        }
    }
}
