package vn.trofinder.model.dao.catalog;

import vn.trofinder.model.bean.AmenityBean;
import vn.trofinder.model.bean.AreaBean;
import vn.trofinder.util.DBUtil;

import java.sql.SQLException;
import java.util.ArrayList;
import java.util.List;

public final class CatalogDAO {
    public List<AreaBean> findAllAreas() throws SQLException {
        List<AreaBean> areas = new ArrayList<>();
        try (var connection = DBUtil.getConnection();
             var statement = connection.prepareStatement("SELECT id, name FROM areas ORDER BY name, id");
             var rows = statement.executeQuery()) {
            while (rows.next()) {
                areas.add(new AreaBean(rows.getInt("id"), rows.getString("name")));
            }
        }
        return areas;
    }

    public List<AmenityBean> findAllAmenities() throws SQLException {
        List<AmenityBean> amenities = new ArrayList<>();
        try (var connection = DBUtil.getConnection();
             var statement = connection.prepareStatement("SELECT id, name FROM amenities ORDER BY name, id");
             var rows = statement.executeQuery()) {
            while (rows.next()) {
                amenities.add(new AmenityBean(rows.getInt("id"), rows.getString("name")));
            }
        }
        return amenities;
    }
}
