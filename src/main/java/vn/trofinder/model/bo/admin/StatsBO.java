package vn.trofinder.model.bo.admin;

import vn.trofinder.model.bean.AdminStatsBean;
import vn.trofinder.model.bean.ManagedRoomRowBean;
import vn.trofinder.model.bean.RoomBean;
import vn.trofinder.model.dao.admin.AdminRoomDAO;
import vn.trofinder.model.dao.admin.AdminStatsDAO;
import vn.trofinder.util.DBUtil;

import java.sql.Connection;
import java.sql.SQLException;
import java.util.List;

public final class StatsBO {
    public record Dashboard(AdminStatsBean stats, List<ManagedRoomRowBean> pendingRooms) { }

    public Dashboard load() throws SQLException {
        try (var db = DBUtil.getConnection()) {
            db.setTransactionIsolation(Connection.TRANSACTION_REPEATABLE_READ);
            db.setAutoCommit(false);
            var result = new Dashboard(new AdminStatsDAO().load(db),
                    new AdminRoomDAO().list(db, RoomBean.ApprovalStatus.PENDING, 5, 0));
            db.commit();
            return result;
        }
    }
}
