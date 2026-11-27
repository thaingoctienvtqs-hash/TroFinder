package vn.trofinder.model.bo.catalog;

import vn.trofinder.model.bean.AmenityBean;
import vn.trofinder.model.bean.AreaBean;
import vn.trofinder.model.dao.catalog.CatalogDAO;

import java.sql.SQLException;
import java.util.List;

public final class CatalogBO {
    private final CatalogDAO dao = new CatalogDAO();

    public List<AreaBean> findAllAreas() throws SQLException {
        return dao.findAllAreas();
    }

    public List<AmenityBean> findAllAmenities() throws SQLException {
        return dao.findAllAmenities();
    }
}
