# Contract tích hợp A/B/C

**TASK-006 · Contract A/B/C đã chốt** trên baseline UI Foundation V02 tại `develop` (`2e35f066c0cf588d7470c6afb478bc7c051ad863`). IMPLEMENTED chỉ phần đã có mã. PLANNED là hợp đồng đã thống nhất cho phần sẽ triển khai. Thay đổi hợp đồng đi qua review A/B/C với PR `contract-change`.

**TASK-013.** Baseline `develop` đã tích hợp A/B/C, gồm UI Admin TASK-012B-F. TASK-013 bổ sung trang lỗi 409 và trạng thái form từ chối khi validation thất bại.

## Database · schema IMPLEMENTED

Bản chuẩn có đủ nullability, defaults, khóa và chỉ mục tại [schema.sql](../database/schema.sql). Mọi bảng dùng InnoDB và utf8mb4. ID là `INT`, các PK đơn tự tăng. Mọi timestamp là `DATETIME(6)`; lưu theo timezone đã thống nhất của instance. Dấu `?` trong bảng dưới biểu thị cột nullable.

| Bảng | Cột và kiểu | Khóa, ràng buộc |
|---|---|---|
| `users` | `id INT`, `full_name VARCHAR(100)`, `email VARCHAR(254)`, `password_hash VARCHAR(255)` ASCII, `phone VARCHAR(16)?`, `role ENUM(USER,ADMIN)`, `status ENUM(ACTIVE,LOCKED)`, `created_at DATETIME(6)` | PK id, UNIQUE email (case-insensitive), mặc định USER và ACTIVE |
| `areas` | `id INT`, `name VARCHAR(100)` | PK id, UNIQUE name |
| `amenities` | `id INT`, `name VARCHAR(100)` | PK id, UNIQUE name |
| `rooms` | `id INT`, `owner_id INT`, `area_id INT`, `title VARCHAR(150)`, `description TEXT`, `price INT` VND/tháng, `area_m2 DECIMAL(5,1)`, `address VARCHAR(255)`, `contact_phone VARCHAR(16)`, `approval_status ENUM(PENDING,APPROVED,REJECTED)`, `reject_reason VARCHAR(500)?`, `availability ENUM(AVAILABLE,RENTED)`, `content_revision INT`, `created_at DATETIME(6)`, `updated_at DATETIME(6)` | PK id; FK owner → users, area → areas, cả hai RESTRICT. Giá, diện tích, revision dương. REJECTED có lý do, PENDING/APPROVED có lý do NULL. Mặc định PENDING, AVAILABLE, revision 1. |
| `room_images` | `id INT`, `room_id INT`, `file_name VARCHAR(64)` ASCII, `is_cover BOOLEAN`, `sort_order INT` | PK id, UNIQUE file_name, FK room → rooms CASCADE. Cover mặc định false. Thứ tự không âm. |
| `favorites` | `user_id INT`, `room_id INT`, `created_at DATETIME(6)` | PK (user_id,room_id), hai FK CASCADE |
| `room_amenities` | `room_id INT`, `amenity_id INT` | PK (room_id,amenity_id), FK room CASCADE, FK amenity RESTRICT |

### Trạng thái, ownership và công khai

- **B → C → A.** User ACTIVE tạo tin với owner lấy từ `loggedUser.id` và trạng thái PENDING. Admin ACTIVE duyệt revision đã xem. A chỉ trả nội dung công khai khi tin APPROVED và owner ACTIVE. Danh sách mặc định thêm AVAILABLE. Chi tiết công khai cho phép tin RENTED. Media công khai theo điều kiện của chi tiết.
- B chỉnh sửa nội dung, liên hệ, khu vực, giá, tiện nghi, ảnh, ảnh bìa hoặc thứ tự ảnh phải cùng transaction đặt PENDING, xóa lý do cũ, tăng revision. Sửa từ REJECTED hoặc sửa tin PENDING cũng tăng revision. Thay availability độc lập với duyệt. Khi thay nội dung, kiểm tra revision hiện tại để từ chối form cũ với 409.
- **B · Validation IMPLEMENTED.** Khi tạo/sửa tin, kiểm tra `title` và `address` ở server với số liên hệ sẽ lưu, gồm cả khi chỉ thay `contactPhone`. Từ chối lặp nguyên số hoặc biến thể có khoảng trắng ngang, dấu phân cách phổ biến và dạng `+84`/`0084`/`0` tương đương. Trả lỗi theo trường để chủ tin chuyển số vào ô liên hệ. Giữ số nhà thông thường. Tin cũ giữ dữ liệu gốc và áp dụng quy tắc đọc công khai của A. Khi chủ tin chỉnh sửa, áp dụng validation này trước khi ghi.
- C duyệt/từ chối chỉ từ PENDING, theo `id` và `content_revision` đã hiển thị. Từ chối bắt buộc lý do đã trim. UPDATE tác động 0 dòng do revision hoặc trạng thái đổi thì trả 409. Khóa hàng phòng theo cùng thứ tự trước khi sửa dữ liệu liên quan.
- Các thao tác của B luôn xác thực User ACTIVE và ownership. Cập nhật/xóa dùng `WHERE id=? AND owner_id=?` hoặc SELECT FOR UPDATE cùng điều kiện trước khi ghi. ID phòng do client chọn. ID tác nhân và role lấy từ phiên đã được filter xác minh. Phòng không tồn tại trả 404. Tin thuộc người khác ở khu User trả 403.
- Filter đọc role và trạng thái hiện tại ở mỗi request khi có phiên, trừ `/logout` để vẫn thoát được khi DB lỗi. Khi thấy LOCKED, filter hủy phiên. Phiên đã bị hủy không khôi phục khi mở khóa. Nếu khóa và mở khóa giữa hai lần đọc DB, phiên cũ vẫn dùng được. Chỉ Admin ACTIVE có quyền khóa/mở tài khoản. Action khóa nhắm bất kỳ ADMIN nào trả 403 và giữ nguyên trạng thái.
- Xóa khu vực hoặc tiện nghi đang sử dụng trả 409. FK RESTRICT ngăn xóa tiện nghi làm đổi ngầm nội dung đã duyệt. Muốn bỏ gán tiện nghi, B sửa tin theo quy tắc PENDING và tăng revision. Schema mới đã có RESTRICT. DB v0.1 cần chạy migration riêng sau khi đối chiếu FK.
- Danh sách Favorite hiển thị thông tin phòng chỉ với tin APPROVED có owner ACTIVE, gồm cả RENTED. Khi tin mất điều kiện công khai, giữ liên kết và hiển thị một dòng trạng thái chung kèm nút bỏ lưu với ID đã lưu. Dòng này không có tiêu đề, ảnh, giá, liên hệ hoặc link chi tiết. Toggle xóa được liên kết đã tồn tại của chính User. Toggle thêm mới chỉ khi tin công khai, trả 404 khi tin không tồn tại hoặc không công khai. Xóa phòng vật lý xóa liên kết Favorite qua FK CASCADE.

### Ảnh · IMPLEMENTED B

- B sở hữu `MediaServlet` và xử lý file. URL `GET /media?id=<room_images.id>` tra metadata và quyền qua DB. Ảnh ngoài điều kiện công khai chỉ cho owner User ACTIVE hoặc Admin ACTIVE. Thiếu quyền, DB row không có hoặc file không có thì 404. Dùng chính sách cache `private, no-store` để việc ẩn/khóa cập nhật ở request tiếp theo. MIME nhị phân là `image/jpeg` hoặc `image/png`.
- Kho ảnh kiểm tra đường dẫn thật trước thao tác filesystem. Tomcat cung cấp webroot thực tế khi khởi tạo ứng dụng. Khi gọi BO từ JVM riêng, cấu hình thêm `-Dtrofinder.web.root` trỏ tới thư mục webroot triển khai hoặc thư mục chứa WAR đang deploy. Kho đặt ngoài các thư mục này, `webapps` chuẩn và `wtpwebapps` của Eclipse.
- Kho ảnh ngoài WAR/webroot, cấu hình riêng theo máy. Tên tệp UUID với phần mở rộng suy ra từ loại đã xác minh. Giới hạn tối đa 5 ảnh/tin, 5 MiB/ảnh, kích cỡ ảnh và tổng request. Kiểm tra nội dung thật, decode có giới hạn. Chấp nhận JPEG/PNG qua kiểm tra định dạng và giải mã theo nội dung. Kích thước tối đa 6000 px mỗi chiều và 16 triệu pixel. Giữ byte ảnh đã kiểm tra để giữ chất lượng và dung lượng đầu vào. Phản hồi ảnh có Content-Type rõ ràng và `X-Content-Type-Options: nosniff`.
- Multipart theo mục riêng bên dưới. Kho ảnh chính chỉ nhận file sau khi request vượt qua kiểm tra quyền, CSRF và validation file.
- Khi thêm/đổi ảnh, validate và stage bên ngoài kho phục vụ. Trong transaction lấy khóa phòng, ghi metadata và chuyển file mới sang tên cuối cùng trước commit. Rollback đã xác nhận thì dọn file mới. Khi kết quả commit chưa rõ, đối chiếu DB trước khi xóa. Media chỉ truy cập ảnh qua metadata đã commit.
- Xóa tin B/C dùng cùng BO do B sở hữu. Khóa phòng, xác thực vai trò/ownership, lấy danh sách file, xóa row phòng và commit. Chỉ dọn file sau khi xác nhận commit thành công, kể cả khi xóa hoặc thay ảnh. Dọn best-effort và idempotent: file vắng coi như đã dọn, lỗi ghi log theo ID. Khi kết quả commit chưa rõ, giữ file. Khi đối chiếu thủ công, lập danh sách file không có metadata, chờ tối thiểu 24 giờ, loại staging và file mới/đang ghi. Kiểm tra DB lần nữa trong cửa sổ tạm ngừng ghi kho. Chỉ xóa file còn mồ côi sau khi xác minh không có transaction upload đang chạy. Không có background job.
- B khóa row phòng khi thêm/xóa/đổi cover để giữ tối đa một cover. Nếu chưa chọn ảnh bìa thì dùng thứ tự `sort_order,id`.
- Card dùng `coverImageId` là ID ảnh bìa, hoặc ID ảnh đầu theo `sort_order ASC, id ASC` nếu chưa chọn bìa. `imageCount` là số ảnh của tin. Album trả bìa trước, các ảnh còn lại theo `sort_order ASC, id ASC`. Tin không có ảnh trả cover `null`, count `0`, album rỗng. JSP dùng URL tương đối context `/media?id=<id>` sau khi B đưa route vào tích hợp và hiển thị khung thay thế nếu thiếu ảnh hoặc ảnh trả 404. Không dùng `fileName` để tạo URL.

### CSRF multipart

1. Chỉ allowlist hai mapping POST chính xác `/user/rooms/create` và `/user/rooms/edit` trong checkpoint B. Thay đổi `CsrfFilter` cần A review. Auth chạy trước. Filter từ chối multipart ngoài allowlist và request có query string. Form gửi một part text `csrfToken` trong body. Header token không tham gia xác thực.
2. Servlet upload khai báo `@MultipartConfig` với tối đa 5 MiB mỗi part file, 26 MiB toàn request và vùng tạm ngoài webroot/kho chính. Tomcat 10.1.61 mặc định `maxPartCount=50`, đã đối chiếu mã nguồn và bytecode local. Xem kết quả chạy form 5 ảnh và toàn bộ tiện nghi trên Connector mặc định ở [QA TASK-009](../qa/TASK-009/README.md). Giữ form hiện tại và cấu hình `server.xml` mặc định. Nếu vượt giới hạn, đề xuất PR `contract-change` trước khi bật upload. Với giới hạn parser, xem [Tomcat Connector](https://tomcat.apache.org/tomcat-10.1-doc/config/http.html).
3. Filter dùng `getParts()` một lần để parse có giới hạn. Đếm part tên `csrfToken`, yêu cầu đúng một part text không có `filename`, kích thước đúng 43 byte ASCII và kiểm bằng `CsrfUtil.isValid` với session hiện có. Token thiếu, trùng, sai, dạng file, chỉ có trên query/header hoặc session thiếu trả 403. Multipart hỏng trả 400, quá size trả 413. Filter chuyển các part đã parse qua request attribute và sở hữu dọn part tạm trong `finally`, kể cả khi từ chối sau parse. Servlet chỉ đọc các part đã xác thực, validate nội dung rồi mới gọi BO/ghi file.

**Acceptance criteria.** Hai route đã đăng nhập và có một token đúng trên body đi tới Servlet. Thiếu/trùng/sai token, token từ query/header hay part dạng file đều không đi tới Servlet và không ghi kho chính. Request sai định dạng hoặc quá hạn mức trả mã đã quy định, dọn dữ liệu tạm khi kết thúc. Các route khác tiếp tục trả 403 khi nhận multipart. Hãy chứng minh số part/kích thước và dọn file tạm bằng test trên Tomcat trước khi bật route. Regression Foundation tiếp tục kiểm từ chối multipart ngoài allowlist và token trùng của form URL-encoded.

## Java contract

Base package `vn.trofinder`. A đón nhận thay đổi contract qua review. Các class trong module dùng nhánh package `controller.*`, `model.bo.*`, `model.dao.*` với `auth`, `publicroom`, `user` và `admin`.

| Trạng thái | API | Quy ước |
|---|---|---|
| IMPLEMENTED | `DBUtil.getConnection(): Connection throws SQLException` | DAO chịu trách nhiệm đóng connection. Dùng PreparedStatement và try-with-resources. DAO/BO phối hợp truyền một Connection khi có transaction nhiều bảng. |
| IMPLEMENTED | `UserBean` constructor với `int id, String fullName, String email, String phone, Role role, Status status, LocalDateTime createdAt` | Bất biến, getter `getId/getFullName/getEmail/getPhone/getRole/getStatus/getCreatedAt`. `Role` và `Status` là enum lồng. Cập nhật hồ sơ đọc lại từ DB. Session chỉ lưu đối tượng này. |
| IMPLEMENTED | `AuthBO.login(String email, String password): Optional<UserBean>`, `findActiveUser(int id): Optional<UserBean>`, `register(String fullName, String email, String password, String confirmation, String phone): Map<String,String>` | Các hàm có thể ném SQLException. Map đăng ký rỗng biểu thị thành công. `AuthDAO.Credentials` chỉ dùng trong flow auth. |
| IMPLEMENTED | `PasswordUtil.hash(char[]): String`, `verify(char[],String): boolean`; `CsrfUtil.ensureToken(HttpSession): String`, `isValid(HttpSession,String): boolean` | Định dạng `pbkdf2-sha256$iterations$salt-base64$hash-base64`, 600.000 vòng, salt 16 byte, kết quả 32 byte. |
| IMPLEMENTED | `vn.trofinder.model.bo.catalog.CatalogBO.findAllAreas(): List<AreaBean>`, `findAllAmenities(): List<AmenityBean>` | Hai hàm ném SQLException, trả danh mục theo name rồi id. A/B/C gọi BO. A giữ API và DAO đọc chung trong package catalog. C sở hữu nghiệp vụ ghi trong module admin, tái sử dụng API đọc khi hiển thị form và danh sách. |
| IMPLEMENTED | `PublicRoomBO.search(RoomFilterBean): PageResult<RoomCardBean>`, `findPublicById(int): Optional<RoomBean>`, `latest(int): List<RoomCardBean>` | A dùng cùng điều kiện cho count và list. `findPublicById` trả RoomBean công khai đã che và bỏ số gốc. Servlet chi tiết dùng `findPublicDetail(int, UserBean): Optional<PublicRoomBO.RoomDetail>` để lấy cùng bản chiếu, metadata, tên và số theo quyền. Order by dùng hằng số theo whitelist `newest → created_at DESC`, `price_asc → price ASC`, `price_desc → price DESC`, `area_desc → area_m2 DESC`. Thêm `id DESC` làm tie-break. |
| IMPLEMENTED | `PublicRoomBO.findPublicCardsByIds(List<Integer> roomIds): List<RoomCardBean>` | A cung cấp cho B dùng ở Favorite. Nạp theo lô, giữ thứ tự đầu vào và bỏ qua tin thiếu hoặc không công khai. Bao gồm tin RENTED nếu còn công khai. Đầu vào rỗng trả list rỗng. |
| IMPLEMENTED B · checkpoint shared | `FavoriteBO.findSavedRoomIds(int userId, List<Integer> roomIds): Set<Integer>` | B đọc một lượt theo User ACTIVE và các ID đang hiển thị. Caller lấy ID User từ phiên đã xác minh. Kết quả chỉ chứa ID thuộc danh sách đầu vào. Danh sách rỗng trả set rỗng. |
| IMPLEMENTED B · checkpoint shared | `MyRoomBO.delete(UserBean actor, int roomId): void` | B sở hữu xóa tin dùng chung. Actor lấy từ phiên đã xác minh và được đọc lại trong transaction. Admin ACTIVE dùng cùng API. Sai quyền trả 403, phòng thiếu trả 404 qua `UserRoomException.getStatus()`. |
| IMPLEMENTED B | `MyRoomBO.create(UserBean actor, RoomBean room, int[] amenityIds, List<RoomImageStore.RoomUpload> images): int` | Dùng cho Servlet hoặc importer trong tương lai. Chủ tin lấy từ actor. `RoomUpload(InputStream input, long size)` nhận stream do caller đóng. |
| IMPLEMENTED C | `AdminRoomBO.approve(UserBean actor, int id, int revision)`, `reject(UserBean actor, int id, int revision, String reason)`, `delete(UserBean actor, int id)` | Đọc lại Admin ACTIVE trong transaction trước khi khóa hàng phòng. Duyệt/từ chối kiểm tra PENDING và revision đã xem. Xóa gọi `MyRoomBO.delete`. `AdminException.getStatus()` chuyển lỗi nghiệp vụ an toàn thành HTTP 400/403/404/409. |
| IMPLEMENTED C | `AdminUserBO.changeStatus(UserBean actor, int targetId, UserBean.Status status)`, `AdminCatalogBO.create/update/delete` | Đổi trạng thái khóa tài khoản đọc lại quyền và khóa các hàng user theo ID tăng dần. Ghi danh mục dùng UNIQUE và FK RESTRICT của MariaDB. Trang quản trị đọc bằng `CatalogBO` chung. |

Các Bean sau đã có implementation trong `vn.trofinder.model.bean`. Getter/setter theo tên trường camelCase, boolean dùng `isX/setX`. `PageResult(List<T>, int pageNo, int pageSize, long total)` dùng getter, sao chép danh sách và trả danh sách chỉ đọc.

| Bean | Trường và kiểu |
|---|---|
| `AreaBean`, `AmenityBean` | `int id`, `String name` |
| `RoomBean` | `int id, ownerId, areaId, price, contentRevision`; `String title, description, address, contactPhone, rejectReason`; `BigDecimal areaM2`; enum `ApprovalStatus approvalStatus`, `Availability availability`; `LocalDateTime createdAt, updatedAt` |
| `RoomImageBean` | `int id, roomId, sortOrder`, `String fileName`, `boolean cover` |
| `RoomFilterBean` | `String keyword, sort`; `Integer areaId, minPrice, maxPrice`; `BigDecimal minArea, maxArea`; `int[] amenityIds`; `int page`; `boolean includeRented`. Mặc định sort newest, page 1, không tiện nghi và không gồm RENTED. |
| `PageResult<T>` | `List<T> items`, `int pageNo, pageSize`, `long total` |

### Bean dùng chung và nạp dữ liệu theo lô · IMPLEMENTED

- A cung cấp một `vn.trofinder.model.bean.RoomCardBean` với getter JavaBean cho `int id, price, imageCount`, `BigDecimal areaM2`, `String title, areaName, address, descriptionPreview`, `RoomBean.Availability availability`, `LocalDateTime createdAt, updatedAt`, `Integer coverImageId` có thể null và `List<AmenityBean> amenities`. Tái sử dụng kiểu từ Bean sẵn có và `PageResult<T>`. Card dùng cho Home, Search và Favorite, chỉ có dữ liệu hiển thị. Danh sách quản lý và preview có quyền của B/C dùng `ManagedRoomRowBean`. A giữ Bean, B/C giữ DAO/BO tương ứng. Getter theo camelCase: `int id, ownerId, areaId, price, contentRevision`, `String ownerName, areaName, title, address, description, rejectReason`, `BigDecimal areaM2`, `RoomBean.ApprovalStatus approvalStatus`, `RoomBean.Availability availability`, `Integer coverImageId`, `LocalDateTime updatedAt`. Bean không mang hash, email, số liên hệ hoặc tên file kho.
- A lấy danh sách phòng theo trang trước. Nạp ảnh và tiện nghi bằng truy vấn theo tập ID của trang, theo tối đa một lượt cho mỗi tập quan hệ. Ghép theo `roomId` trước khi forward, giữ thứ tự card từ query chính và bỏ qua batch khi trang rỗng. Servlet công khai gọi API đọc Favorite của B sau khi tích hợp. Trang Favorite của B dùng API card theo ID của A. Vì PublicRoomBO chỉ đọc phòng, hai BO không cần gọi vòng qua nhau. Tiêu chí QA là tăng số card trong một trang không làm tăng truy vấn theo từng phòng.

## Web contract

Mọi path tương đối với context. Filter chạy **Encoding → Auth → CSRF** trên REQUEST. JSP trong `WEB-INF/views`. `loggedUser` là UserBean trong session. AuthFilter đưa nó qua request scope cho View. Token `csrfToken` lưu trong session và được Servlet đưa qua request scope khi render form. Trình duyệt gửi token đúng một lần trong body form URL-encoded. POST Foundation dùng URL không query. PRG dùng 303. Login tạo session và token mới. Logout hủy session. Guest vào khu riêng chuyển 302 đến login, sai role nhận 403. Lỗi 500 hiển thị thông báo chung.

| Trạng thái / owner | Method và route | Tham số hợp đồng | Attribute và kết quả |
|---|---|---|---|
| IMPLEMENTED A | GET `/`, `/home` | — | Danh mục thật và tối đa 6 phòng mới nhất. Giữ layout V02. |
| IMPLEMENTED A | GET/POST `/login` | POST `email,password,csrfToken` | GET forward login JSP; lỗi form 400 với `email,error`. POST hợp lệ 303 tới `/user/account` hay `/admin/dashboard`. Đọc/xóa `flashSuccess` nếu có. |
| IMPLEMENTED A | GET/POST `/register` | POST `fullName,email,phone,password,confirmation,csrfToken` | Lỗi form 400 với `fullName,email,phone,fieldErrors`; thành công 303 login và `flashSuccess`. GET login/register khi đã đăng nhập chuyển về khu vực tương ứng. |
| IMPLEMENTED A | POST `/logout` | `csrfToken` | 303 tới home. GET khi có phiên hợp lệ trả 405. |
| IMPLEMENTED A | GET `/user/account` | — | `AccountCheckServlet` mở trang User. Chỉ USER ở `/user/*`. |
| IMPLEMENTED C | GET `/admin/dashboard` | — | Mapping duy nhất ở `controller.admin.DashboardServlet`, chỉ Admin ACTIVE. Forward `admin/dashboard.jsp` với `stats,pendingRooms`. |
| IMPLEMENTED A | GET `/rooms` | `keyword,areaId,minPrice,maxPrice,minArea,maxArea,amenityId` lặp, `sort,page,includeRented` | Forward tới `public/rooms.jsp`. Xem attribute ở mục dưới. |
| IMPLEMENTED A | GET `/room` | `id` | Forward tới `public/room-detail.jsp`. ID không hợp lệ trả 400. Tin thiếu hoặc không công khai trả 404. |
| IMPLEMENTED B · checkpoint shared | GET `/media` | `id` ảnh | Stream hoặc 404 theo quy tắc ảnh. Kho local qua `TROFINDER_MEDIA_ROOT` hoặc JVM property `trofinder.media.root`. |
| IMPLEMENTED B | GET/POST `/user/profile` | POST `fullName,phone,currentPassword,newPassword,confirmation` và token | `profile,fieldErrors`, POST hợp lệ 303 về profile. Đổi mật khẩu cần mật khẩu hiện tại. |
| IMPLEMENTED B | GET `/user/rooms`; GET/POST `/user/rooms/create`, `/user/rooms/edit` | GET edit có query `id`. POST edit có `id,contentRevision` trong body. Form `title,description,areaId,price,areaM2,address,contactPhone,amenityId` lặp, `images` lặp, token | List có `rooms: List<ManagedRoomRowBean>`; form có `room,fieldErrors,areas,amenities,images,selectedAmenityIds`; thành công 303 về danh sách. |
| IMPLEMENTED B | POST `/user/rooms/delete`, `/user/rooms/availability` | `id` phòng, `availability` cho đổi tình trạng, `csrfToken` | 303 về danh sách. |
| IMPLEMENTED B | POST `/user/rooms/images/delete`, `/user/rooms/images/cover` | Body URL-encoded `id,imageId,contentRevision,csrfToken` | 303 về form sửa. Revision cũ trả 409. |
| IMPLEMENTED B | GET `/user/favorites`; POST `/user/favorites/toggle` | POST `roomId,csrfToken,returnTo` và tham số Search nếu cần trong body URL-encoded, action không có query | GET `rooms: List<RoomCardBean>` và `hiddenFavoriteRoomIds: List<Integer>`. Thành công 303 theo mệnh đề Favorite bên dưới. AJAX là cải tiến tùy chọn và giữ form POST làm fallback. |
| IMPLEMENTED C | GET `/admin/users`. POST `/admin/users/lock`, `/admin/users/unlock` | GET `keyword,status,page`. POST `id,csrfToken` | `users: List<UserBean>`, `page: PageResult<UserBean>`, `keyword,status`. Đổi trạng thái thành công trả 303 về danh sách. Khóa ADMIN trả 403. |
| IMPLEMENTED C | GET `/admin/rooms`. POST `/admin/rooms/approve`, `/admin/rooms/reject`, `/admin/rooms/delete` | GET `status,page`. POST `id,csrfToken`, thêm `contentRevision` khi duyệt/từ chối và `reason` khi từ chối. Form từ chối gửi thêm `listStatus,listPage`. | `rooms: List<ManagedRoomRowBean>`, `page: PageResult<ManagedRoomRowBean>`, `status,roomAmenities,roomImages`. Thành công 303 về danh sách. Trạng thái hoặc revision cũ trả 409. |
| IMPLEMENTED C | GET `/admin/catalog/areas`, `/admin/catalog/amenities`. POST `/create`, `/update`, `/delete` dưới từng route catalog | POST `name` khi tạo/sửa, `id` khi sửa/xóa và `csrfToken` | `catalog=areas` hoặc `amenities`, `items: List<AreaBean>` hoặc `List<AmenityBean>`, `fieldErrors: Map<String,String>`. Thành công 303 về catalog tương ứng. |

Các POST PLANNED dùng `fieldErrors` khi forward lỗi form. Redirect có thể dùng flash `flashSuccess` hoặc `flashError` đọc và xóa đúng một lần. JavaScript validation có thể bổ sung cho UI, validation phía server là bắt buộc.

### Đích 303 Favorite

B nhận mã cố định `returnTo=home|search|detail|favorites` trong body. Server dựng URL tương đối context cho `/home`, `/rooms`, `/room?id=<roomId>` hoặc `/user/favorites`. `detail` dùng `roomId` đã validate. `search` giữ bộ lọc, sort và page hợp lệ theo contract Search, mã hóa từng giá trị. Thiếu mã đích, sai mã, sai tham số đích, URL ngoài hoặc dạng `//…` đều fallback `/user/favorites`. Route chỉ nhận mã đích. Kết quả toggle và kiểm CSRF/ownership giữ nguyên.

### Request attributes công khai · IMPLEMENTED

| Route | Attributes riêng |
|---|---|
| GET `/`, `/home` | `areas: List<AreaBean>`, `latestRooms: List<RoomCardBean>` tối đa 6 tin APPROVED, owner ACTIVE, AVAILABLE theo sort newest. Form Home gửi GET tới `/rooms` với `keyword,areaId,minPrice,maxPrice`. |
| GET `/rooms` | `page: PageResult<RoomCardBean>`, `rooms: List<RoomCardBean>` lấy từ `page.items`, `filter: RoomFilterBean`, `areas: List<AreaBean>`, `amenities: List<AmenityBean>` cho bộ lọc. |
| GET `/room?id=…` | `room: RoomBean` bản chiếu công khai với `contactPhone` luôn null, `areaName: String`, `ownerName: String` từ `users.full_name`, `images: List<RoomImageBean>` với `fileName` luôn null, `amenities: List<AmenityBean>`, `contactPhoneDisplay: String` có thể null, `showFullContactPhone: boolean`. |

- Cả ba view nhận `requestScope.loggedUser` do AuthFilter cung cấp và `favoriteRoomIds: Set<Integer>`. Dùng set rỗng khi không có User ACTIVE hoặc Favorite chưa tích hợp. Chỉ đưa `csrfToken` lên request khi có form Favorite cho User ACTIVE. Danh sách, album và set rỗng được truyền dưới dạng collection rỗng. JSP render empty state theo dữ liệu thật.
- Search mặc định `sort=newest`, `page=1`, 9 card mỗi trang, `includeRented=false`. Checkbox dùng `includeRented=true` khi chọn. Lọc đủ tất cả `amenityId` đã chọn, bỏ ID lặp. LIKE trên title/address dùng bind và escape wildcard cho tìm theo chuỗi literal. Query count và list dùng cùng bộ lọc. Giữ filter khi chuyển trang. Keyword tối đa 255 ký tự. ID/page là số nguyên dương, giá là số nguyên không âm, diện tích từ 0 đến 9999.9 với tối đa một chữ số lẻ. Filter tùy chọn `areaId,minPrice,maxPrice,minArea,maxArea` có thể để trống. `includeRented` chỉ nhận `true` hoặc `false`. Giá trị sai, sort ngoài whitelist, scalar lặp và khoảng có min lớn hơn max trả 400. Trang vượt kết quả trả 200, `items` rỗng và `total` giữ nguyên.
- Số liên hệ lấy từ `rooms.contact_phone`. Trên trang công khai chỉ role USER đang ACTIVE có `showFullContactPhone=true` khi số hợp lệ. Guest và Admin ở trang công khai nhận tối đa 3 chữ số đầu và `****`. Số thiếu hoặc sai định dạng trả `contactPhoneDisplay=null` và cờ false. Server che trước khi tạo request attributes và response, kể cả khi nội dung người đăng lặp nguyên số hoặc biến thể có khoảng trắng, dấu phân cách phổ biến và dạng +84/0 tương đương. Quy tắc nhận diện số liên hệ đã lưu và các biến thể đã định nghĩa. Số khác hoặc cách viết tự do có thể không được nhận diện. Số đầy đủ chỉ dùng cho hiển thị, `tel:` hoặc sao chép khi cờ là true. Detail trả `Cache-Control: private, no-store`. Card không mang trường số liên hệ. Tiêu đề, địa chỉ, mô tả, tên khu vực và tên chủ tin trong bản chiếu được che số liên hệ đã lưu; số đầy đủ nếu có chỉ lấy từ `contactPhoneDisplay` theo cờ quyền. Với Guest và Admin, không đưa số gốc vào markup, hidden input, URL, script hoặc dữ liệu nhúng.

### Từ khóa với dữ liệu cũ · TASK-007-F

Search loại số liên hệ đã lưu và các biến thể theo contract khỏi tiêu đề/địa chỉ ngay trong biểu thức SQL trước khi so khớp từ khóa. Cả count và list dùng cùng biểu thức. Search giữ phần tên đường và số nhà không trùng số liên hệ, áp dụng cùng quy tắc cho mọi role. Số bị loại không còn khớp dù truy vấn chỉ dùng một đoạn của số trong lần lặp đó. Dữ liệu gốc được giữ nguyên. Hình thức ngoài các biến thể đã nêu và số khác trong nội dung nằm ngoài phạm vi xử lý.

### Dashboard và dữ liệu quản trị · IMPLEMENTED C

`DashboardServlet` của C là mapping duy nhất. View `admin/dashboard.jsp` nhận `stats: AdminStatsBean` có các getter `getUserCount`, `getActiveUserCount`, `getLockedUserCount`, `getPendingRoomCount`, `getApprovedRoomCount`, `getAreaCount`, `getAmenityCount` kiểu `long`, và `getRoomsByArea`, `getRoomsByMonth` kiểu `Map<String,Long>` có thứ tự. Ba chỉ số tài khoản chỉ đếm role USER. Hai chỉ số tin đếm theo approval status, gồm mọi availability và trạng thái chủ tin. Hai biểu đồ đếm các phòng hiện có ở mọi trạng thái. Khu vực theo tên rồi ID, kể cả nơi có 0 phòng. Sáu tháng lấy tháng hiện tại theo MariaDB và đếm theo `created_at`, nhãn `YYYY-MM` tăng dần, giá trị 0 cho tháng trống. `pendingRooms: List<ManagedRoomRowBean>` có tối đa 5 tin PENDING mới nhất theo `created_at DESC, id DESC`. View kỹ thuật dùng `meter` và nhãn, số liệu bằng văn bản.

- **Danh sách.** Mỗi trang tối đa 10 dòng, mặc định trang 1. Tài khoản tìm literal theo tên hoặc email, `status=ALL|ACTIVE|LOCKED` mặc định ALL. Danh sách tin nhận `status=ALL|PENDING|APPROVED|REJECTED`, mặc định PENDING khi thiếu tham số. `roomAmenities: Map<Integer,List<AmenityBean>>` và `roomImages: Map<Integer,List<RoomImageBean>>` theo ID tin được nạp theo lô, không chứa đường dẫn ảnh. Preview PENDING/REJECTED nằm trong Admin và dùng `/media?id=…`. Route chi tiết công khai tiếp tục trả 404 cho các tin này.
- **Action.** Mỗi POST nhận đúng một `csrfToken` trong body. Scalar lặp hoặc dữ liệu sai trả 400, quyền hoặc CSRF sai trả 403, ID hợp lệ nhưng thiếu trả 404, revision/trạng thái cũ hoặc xung đột dữ liệu trả 409. Lý do từ chối được bỏ khoảng trắng hai đầu, tối đa 500 ký tự. Duyệt đặt lý do về NULL. Duyệt/từ chối giữ nguyên availability và revision. Tên danh mục tối đa 100 ký tự; trùng tên theo collation và FK RESTRICT trả 409. Khi thành công, 303 về route danh sách và `flashSuccess` hiển thị một lần.
- **Form từ chối.** `listStatus` nhận `PENDING` hoặc `ALL`, `listPage` là số nguyên dương. Có thể bỏ hai trường để dùng tab PENDING và trang 1. HTTP 400 do lý do sai cung cấp `rejectedRoomId,rejectRevision,rejectReasonInput,rejectReasonLength,rejectReasonError`. JSP mở đúng form, escape lý do tối đa 500 Unicode code point và giữ revision đã gửi. Nếu phân trang dịch do tin khác thay đổi, card lỗi được bổ sung ở đầu trang đã gửi. Tin thay đổi nội dung hoặc trạng thái nhận 409, tin đã bị xóa trả 404.
- **Layout.** Request dùng `activeWorkspaceNav=dashboard|users|rooms|catalog`, `accountArea`, `loggedUser` và `csrfToken`. Lỗi catalog dùng `fieldErrors` với khóa `name` hoặc `id`. Lỗi lý do từ chối dùng marker `data-tf-field-error="reason"` cạnh trường nhập. `sendError(409)` dùng trang lỗi chung có marker `data-tf-error="409"` và liên kết GET quay về danh sách phù hợp cho User/Admin. [Marker và bàn giao UI](TEAM_HANDOVER.md#module-c--task-012b)

| HTTP | Quy ước nghiệp vụ |
|---|---|
| 400 | ID, dữ liệu form, giá trị enum hoặc multipart không hợp lệ. Forward lỗi field với dữ liệu đã escape khi phù hợp. |
| 403 | Role không hợp lệ, thao tác User nhắm tin có owner khác hoặc CSRF thất bại. Guest vào khu riêng theo redirect login. |
| 404 | Resource thiếu hoặc không công khai tại route công khai. Riêng media trả 404 cả khi thiếu quyền đọc. |
| 409 | Revision cũ, trạng thái duyệt đã đổi hoặc danh mục còn tham chiếu. Giữ nguyên bản ghi và hiển thị yêu cầu tải lại. |

### Contract HTML cho UI Foundation

- Giữ form POST action có context path và một input hidden `csrfToken` nằm trong form. Login có input `email,password`. Register có input `fullName,email,phone,password,confirmation`. Hai trang tài khoản có form POST `/logout`. Giữ href theo vai trò và link về home trên trang lỗi.
- Giữ các marker `data-tf-page="home"`, `data-tf-page="account"`, `data-tf-role="USER|ADMIN"`, `data-tf-error="<HTTP status>"`, `data-tf-flash="registered"` và `data-tf-field-error="<field>"`. Marker flash và validation chỉ xuất hiện cùng thông báo tương ứng. UI được đổi copy, bố cục, class CSS và thứ tự thuộc tính. Giá trị User hiển thị phải tiếp tục được escape.

## Sở hữu và tích hợp

A sở hữu `pom.xml`, schema/seed/migration, Filter, util, Bean, auth, API đọc catalog và contract. B sở hữu profile, tin của mình, upload, MediaServlet, Favorite và BO xóa tin dùng chung. C sở hữu mapping/Servlet dashboard, moderation, user và nghiệp vụ ghi catalog. Thay đổi schema, shared Bean hoặc route chung đi qua PR `contract-change` để cả nhóm duyệt. B đưa MediaServlet lên trước khi A/C bật ảnh thật. C gắn xóa tin sau API xóa của B. A gắn trạng thái lưu sau API đọc Favorite của B. [Thứ tự tích hợp và PR](TEAM_HANDOVER.md#thứ-tự-tích-hợp) · [WBS và nhiệm vụ từng thành viên](TEAM_ASSIGNMENT.md)
