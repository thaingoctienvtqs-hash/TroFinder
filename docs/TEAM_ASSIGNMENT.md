# Phân công và WBS TroFinder

A là trưởng nhóm, chịu trách nhiệm review thiết kế, quản lý repository, tích hợp, đóng gói và đại diện nộp bài. B và C là đầu mối module tương ứng. Mỗi người bàn giao Servlet, BO, DAO, JSP, test, báo cáo và phần bảo vệ của module mình.

| ID | Chủ | Deliverable | SP |
|---|---|---|---:|
| A1 | A | Maven, Tomcat, DBUtil và config | 5 |
| A2 | A | Schema, seed, script kiểm thử tái lập | 5 |
| A3 | A | Đăng ký, đăng nhập, đăng xuất, PBKDF2, session | 8 |
| A4 | A | Filter encoding, xác thực/quyền/trạng thái và CSRF | 5 |
| A5 | A | JSP layout, CSS nền | 5 |
| A6 | A | Tìm kiếm, lọc, sắp xếp và phân trang | 13 |
| A7 | A | Trang chủ, danh sách và card | 5 |
| A8 | A | Chi tiết phòng, che số điện thoại với Guest | 5 |
| A9 | A | Tích hợp, GitHub, WAR và thử deploy máy khác | 5 |
| A10 | A | Kiểm thử, báo cáo A | 4 |
| B1 | B | Hồ sơ và đổi mật khẩu | 5 |
| B2 | B | Đăng tin, validate form, gán tiện nghi | 8 |
| B3 | B | Sửa/xóa theo ownership và trả tin về PENDING | 8 |
| B4 | B | Danh sách tin của mình, trạng thái và availability | 5 |
| B5 | B | Upload, kiểm tra và phục vụ ảnh | 10 |
| B6 | B | Yêu thích, AJAX nếu đủ thời gian | 5 |
| B7 | B | Kiểm thử, báo cáo B | 4 |
| C1 | C | Admin layout, dashboard và biểu đồ CSS/SVG thuần | 8 |
| C2 | C | Tìm, khóa và mở khóa người dùng | 8 |
| C3 | C | Duyệt, từ chối có lý do, xóa tin | 10 |
| C4 | C | CRUD khu vực, chặn xóa khi đang dùng | 5 |
| C5 | C | CRUD tiện nghi | 3 |
| C6 | C | Thống kê GROUP BY | 5 |
| C7 | C | Kiểm thử, báo cáo C | 6 |

**150 SP dự kiến** · A 60 (40%), B 45 (30%), C 45 (30%). SP ước lượng độ phức tạp. Đóng góp thực tế được xác định từ deliverable, review và bằng chứng test.

## Nhánh và bàn giao

| Nhánh dự kiến | Mục đích |
|---|---|
| `main` | Bản ổn định đã review |
| `develop` | Tích hợp và kiểm thử |
| `feature/core-search` | A |
| `feature/user-room` | B |
| `feature/admin` | C |

Các nhiệm vụ dưới đây dùng [Module Contracts](MODULE_CONTRACTS.md) làm nguồn chuẩn. [Tạo nhánh và mở PR](TEAM_HANDOVER.md#nhánh-và-pull-request) · [Thứ tự tích hợp](TEAM_HANDOVER.md#thứ-tự-tích-hợp)

### Module A

- **Phạm vi và sở hữu.** Hoàn thiện Home, tìm kiếm, lọc, phân trang và chi tiết phòng công khai. Sửa `HomeServlet`, tạo `RoomSearchServlet`, `RoomDetailServlet` trong `controller.publicroom` cùng `model.bo.publicroom`, `model.dao.publicroom`, `model.bean.RoomCardBean` và JSP tương ứng dưới `views/public`. A quản lý auth, filter, Bean chung, catalog đọc, schema, layout và assets dùng chung.
- **Route và attributes.** GET `/` hoặc `/home` có `areas,latestRooms`. GET `/rooms` có `page,rooms,filter,areas,amenities`. GET `/room?id=…` có `room,areaName,ownerName,images,amenities,contactPhoneDisplay,showFullContactPhone`. Cả ba nhận `loggedUser,favoriteRoomIds` và `csrfToken` khi có form lưu cho User đã xác thực.
- **API chung.** Gọi `CatalogBO.findAllAreas/findAllAmenities`. Cung cấp `PublicRoomBO.search/latest/findPublicById/findPublicCardsByIds` cùng RoomCardBean. A sở hữu thêm ManagedRoomRowBean cho danh sách quản lý và preview của B/C. A lấy ID ảnh từ metadata để dùng `/media?id=…` do B cung cấp và lấy trạng thái lưu từ `FavoriteBO.findSavedRoomIds`.
- **Phối hợp frontend.** Giao shape Bean, empty state, bộ lọc và link phân trang cho Antigravity trước khi nối view. Dùng layout và tokens V02. Mở form tìm thật khi route đã có, bật ảnh và Favorite theo thứ tự tích hợp.
- **Nghiệm thu.** Guest và Admin nhận số đã che ở trang công khai, User ACTIVE xem đầy đủ. Kiểm nguồn HTML, URL và dữ liệu nhúng. Tin PENDING/REJECTED hoặc của owner bị khóa bị ẩn, kể cả ở URL chi tiết. Filter và count khớp, sort theo whitelist, phân trang giữ query, ảnh/tiện nghi được nạp theo lô. Có fixture phòng không ảnh và kết quả rỗng.
- **Nhánh và PR.** Gửi PR `contract-change` từ `feature/core-search-shared` tới `develop` trước để B/C dùng Bean và API. PR `feature/core-search` đặt base là nhánh shared khi hai PR đang review, rồi đổi base về `develop` sau khi shared được tích hợp.

### Module B

- **Phạm vi và sở hữu.** Profile và đổi mật khẩu, quản lý tin của mình, availability, ảnh/upload, media, Favorite và BO xóa tin chung. Sở hữu `controller.user`, `model.bo.user`, `model.dao.user`, `views/user/` và asset riêng của module. `MediaServlet` của B map `/media`. A review mọi thay đổi filter và Bean chung.
- **Route và attributes.** GET/POST `/user/profile` dùng `profile,fieldErrors`. GET `/user/rooms` dùng `rooms: List<ManagedRoomRowBean>`. Form `/user/rooms/create` và `/user/rooms/edit` dùng `room,areas,amenities,images,selectedAmenityIds,fieldErrors`. Các action `delete`, `availability`, `images/delete` và `images/cover` dưới `/user/rooms` dùng POST. GET `/user/favorites` dùng `rooms,hiddenFavoriteRoomIds`, POST `/user/favorites/toggle` trả 303 theo mã đích cố định, fallback về Favorite. Dùng `activeWorkspaceNav` là `profile`, `my-rooms` hoặc `favorites`.
- **API chung.** Dùng CatalogBO đọc và `PublicRoomBO.findPublicCardsByIds`. Cung cấp `FavoriteBO.findSavedRoomIds` cho A và `MyRoomBO.delete(UserBean,int)` cho C. Dùng cùng `/media?id=…` cho ảnh công khai và preview theo quyền. Đọc actor từ phiên đã xác minh.
- **Phối hợp frontend.** Nối view User vào khung V02, giữ một token mỗi form và tách form ảnh khỏi form edit. Chỉ bật multipart khi kiểm token, dọn file tạm và form gồm 5 ảnh + toàn bộ tiện nghi đạt trên Connector mặc định của Tomcat 10.1.61. Favorite hoạt động với POST/303 trước khi xem xét AJAX. Dòng tin ẩn chỉ có thông báo chung và nút bỏ lưu.
- **Nghiệm thu.** User khác bị 403 khi thao tác tin. Form tạo/sửa báo lỗi theo trường khi tiêu đề hoặc địa chỉ lặp số liên hệ sẽ lưu, gồm các biến thể theo contract. Số nhà thông thường tiếp tục hợp lệ. Sửa nội dung tăng revision và trả về PENDING, đổi availability giữ revision. Media kiểm riêng Guest, owner, Admin và User không phải owner. Xóa tin chỉ dọn file sau commit. Favorite chặn thêm tin ẩn, cho bỏ liên kết đã lưu, từ chối token sai và redirect 303.
- **Nhánh và PR.** Tạo `feature/user-room` từ `develop`. Gửi MediaServlet và API dùng chung thành PR nhỏ trước khi A/C bật phần phụ thuộc. Gửi PR nghiệp vụ cùng test về `develop`.

### Module C

- **Phạm vi và sở hữu.** Quản lý tài khoản, duyệt/từ chối/xóa tin, ghi danh mục và thống kê. Sở hữu `controller.admin`, `model.bo.admin`, `model.dao.admin`, `views/admin/` và asset riêng của module. Mở rộng `DashboardServlet` hiện có để giữ một mapping.
- **Route và attributes.** GET `/admin/dashboard` nhận `stats,pendingRooms`. GET `/admin/users` nhận `users,page,keyword,status` và có POST `lock/unlock`. GET `/admin/rooms` nhận `rooms,page,status,roomAmenities,roomImages` và có POST `approve/reject/delete`. GET `/admin/catalog/areas` hoặc `/admin/catalog/amenities` nhận `catalog,items,fieldErrors` và có POST `create/update/delete`. [Kiểu dữ liệu và hợp đồng HTTP](MODULE_CONTRACTS.md#dashboard-và-dữ-liệu-quản-trị--implemented-c)
- **API chung.** Dùng CatalogBO đọc ở module A và bổ sung BO ghi ở package Admin. Dùng `MyRoomBO.delete(UserBean,int)` của B cho action xóa, và MediaServlet của B để preview ảnh. Duyệt/từ chối đi qua AdminRoomBO với revision đã hiển thị.
- **Phối hợp frontend.** C bàn giao JSP chức năng dùng sidebar, topbar và marker role V02. TASK-012B dùng đúng contract khi thiết kế bảng, form và biểu đồ có nhãn từ `stats`. Form duyệt/từ chối gửi `id,contentRevision,csrfToken` và `reason` cho từ chối. [Bàn giao marker TASK-012B](TEAM_HANDOVER.md#module-c--task-012b)
- **Nghiệm thu.** Guest chuyển login, User bị 403, Admin xem được dashboard. Duyệt chỉ từ PENDING, revision cũ trả 409, từ chối thiếu lý do trả 400, xóa danh mục đang dùng trả 409. Khóa ADMIN trả 403. Kiểm số liệu biểu đồ đối chiếu DB và đủ 6 tháng gồm tháng trống có giá trị 0. Xóa tin qua BO của B sau khi API đã vào nhánh tích hợp.
- **Nhánh và PR.** TASK-012A gửi một Draft PR từ `feature/admin` vào `develop`. Baseline đã có API Media và xóa tin của B. Review backend trước khi tích hợp và giao TASK-012B. [Bằng chứng TASK-012A](../qa/TASK-012A/README.md)
