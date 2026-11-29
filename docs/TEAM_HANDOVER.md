# Bàn giao TroFinder

**Baseline TASK-007** · `team-baseline-v1.0` tại `862c800938e82b516157fd2cbe6765e2b7966b4f`, đã nhận UI Foundation V02 và contract TASK-006. `main` giữ mốc `foundation-v0.2`. [Hợp đồng A/B/C](MODULE_CONTRACTS.md) · [A](TEAM_ASSIGNMENT.md#module-a) · [B](TEAM_ASSIGNMENT.md#module-b) · [C](TEAM_ASSIGNMENT.md#module-c)

## Thiết lập local

1. Dùng JDK 17, Maven, Tomcat 10.1.61 và MariaDB local. Clone repository nhóm bằng `git clone <URL_REPO_NHOM>` khi trưởng nhóm đã cấp URL. Trong bản clone mở nhánh `develop`. Khi chưa có remote, dùng bản repo có lịch sử Git mà trưởng nhóm chia sẻ và kiểm tra nó có baseline tích hợp nêu trên.
2. Khởi động MariaDB local và mở client bằng tài khoản quản trị từ thư mục có `pom.xml`. Với database mới, chạy `source database/schema.sql` rồi `source database/seed.sql`. Nếu đã có schema, kiểm tra trước. Chỉ áp dụng migration v0.1 khi FK cũ còn CASCADE. [Hướng dẫn migration](../README.md#nâng-cấp-database-v01-đã-có-dữ-liệu)
3. Tạo tài khoản local `trofinder_app` có quyền SELECT, INSERT, UPDATE, DELETE trên `trofinder.*`. Sao chép `config/db.properties.example` thành `config/db.properties` và điền URL JDBC, username, mật khẩu local. Đặt `TROFINDER_DB_CONFIG` trỏ tới file riêng này. Git chỉ giữ mẫu cấu hình.

   ```sql
   CREATE USER 'trofinder_app'@'127.0.0.1' IDENTIFIED BY '<mật khẩu local tự đặt>';
   GRANT SELECT, INSERT, UPDATE, DELETE ON trofinder.* TO 'trofinder_app'@'127.0.0.1';
   ```

### Chạy bằng Eclipse

Trong **File → Import → Maven → Existing Maven Projects**, chọn thư mục có `pom.xml` và import `vn.trofinder:trofinder`. Đặt JDK 17 cho project. Trong **Servers**, tạo Tomcat v10.1 trỏ đến bản cài Tomcat 10.1.61, chọn cổng HTTP trống và thêm project với context `trofinder`. Mở launch configuration của **server** và thêm `TROFINDER_DB_CONFIG` ở tab **Environment**. Đặt thêm `TROFINDER_MEDIA_ROOT` tới kho ảnh riêng ngoài thư mục deploy để chạy các luồng ảnh. Start và mở `http://localhost:<cổng>/trofinder/`.

### Chạy WAR

Chạy `mvn -B -ntp clean verify`. Sao chép `target/trofinder.war` vào `webapps/` của instance Tomcat local. Khởi chạy Tomcat từ tiến trình đã nhận `TROFINDER_DB_CONFIG`, rồi mở `/trofinder/` ở cổng đã cấu hình. [Tài khoản demo](../README.md#tài-khoản-demo)

TASK-002/TASK-005 xác nhận chạy local qua Eclipse/WTP trên máy trưởng nhóm. Khi nhận RC1, dùng workspace và instance DB riêng để thử cài mới. Các sự cố Aria và XML Catalog thuộc ghi chú môi trường TASK-002. [Cài đặt từng bước](INSTALLATION.md) · [Kết quả Clean Delivery Test](TEST_PLAN.md#clean-delivery-test)

## Bàn giao UI cho Antigravity

Mỗi người bàn giao route và shape dữ liệu cho Antigravity trước khi nối view. Tái sử dụng layout JSP dưới `WEB-INF/views/layout/`, `tokens.css`, `common.css`, `workspace.css` và `common.js` của V02. A review component dùng chung, B/C sở hữu view và asset riêng của module. Giữ lưu ý QA về chuyển focus khi thu hẹp viewport của sidebar. [QA UI Foundation V02](../qa/TASK-004/README.md)

- Giữ JSP ở đường dẫn Servlet forward, dùng `session="false"`, `requestScope`, `<c:url>` và escape dữ liệu động qua `<c:out>`. Giữ marker, tên input, action, phản hồi HTTP và quy tắc quyền trong [web contract](MODULE_CONTRACTS.md#web-contract).
- Mỗi form POST có đúng một `csrfToken`. Dùng URL-encoded cho logout, Favorite và thao tác thông thường. Bật multipart theo acceptance criteria của B và filter đã review. Giữ form quản lý ảnh tách khỏi form edit.
- A nối Search-First và card từ dữ liệu thật. B nối profile, tin, ảnh và Favorite vào khung User. C nối dashboard, duyệt tin và danh mục vào khung Admin, dùng CSS/SVG với nhãn giá trị. Khi từng route sẵn sàng, thay placeholder đúng phạm vi. Dùng `activeNav` hoặc `activeWorkspaceNav` để đặt `aria-current="page"`.
- Giữ đường dẫn role, flash và lỗi form khi thay bố cục. Kiểm tra bàn phím, mobile, empty state và route/backend contract. [Định hướng UI](UI_PRODUCT_DIRECTION.md) là tài liệu bố cục. Dùng [Module Contracts](MODULE_CONTRACTS.md) cho tên field, quyền và hành vi.

### Module A → TASK-008

Antigravity dùng `public/home.jsp`, `public/rooms.jsp`, `public/room-detail.jsp` và các tag kỹ thuật đang render dữ liệu thật. Duy trì `data-tf-page`, `data-tf-room-id`, `data-tf-result-total`, `data-tf-detail-id`, `data-tf-contact-phone` để chạy lại regression. Dùng `PageResult.items/pageNo/pageSize/total` để tính điều hướng. Khi phân trang, giữ tham số đã validate và từng giá trị `amenityId`; khi áp dụng bộ lọc mới thì bắt đầu lại từ trang 1. Render empty state cho danh sách, album và tiện nghi. Dùng `contactPhoneDisplay` và `showFullContactPhone` cho liên hệ. Giữ placeholder ảnh và chưa render action Favorite đến khi tích hợp B. [Getter, params và mã lỗi](MODULE_CONTRACTS.md#request-attributes-công-khai--implemented) · [Bằng chứng Module A](../qa/TASK-007/README.md)

### Module B → TASK-010

- `/user/profile` nhận `profile`, `fieldErrors`, `submittedName`, `submittedPhone`, `flashSuccess`. Form URL-encoded gửi `fullName`, `phone` và các trường mật khẩu trong contract. Chỉ render họ tên/số đã nhập trên lỗi. Giữ một token mỗi form.
- `/user/rooms` nhận `rooms: List<ManagedRoomRowBean>`. Dùng `approvalStatus`, `availability`, `rejectReason`, `contentRevision`, `coverImageId`. Create/Edit nhận `room`, `areas`, `amenities`, `selectedAmenityIds`, `images` và `fieldErrors`. Các form chính dùng multipart. Các form ảnh tách riêng và gửi `id,imageId,contentRevision,csrfToken`. Asset đi qua `/media?id=…`, dùng fallback khi thiếu hoặc 404.
- `/user/favorites` nhận `rooms` và `hiddenFavoriteRoomIds`. Dòng ẩn chỉ hiện thông báo và nút bỏ lưu. Dùng POST URL-encoded và các đích cố định trong contract. Backend dữ liệu lưu phòng công khai đã tích hợp ở TASK-010A; UI khu vực User, ảnh thật `/media` và form Favorite công khai nối ở TASK-010B (`feature/user-workspace-ui`, đang review). [Bằng chứng TASK-010B](../qa/TASK-010B/README.md)
- Giữ `data-tf-page`, lỗi `data-tf-field-error`, một form logout và `activeWorkspaceNav=profile|my-rooms|favorites`. 400 cho dữ liệu sai, 403 cho sai quyền hoặc token, 404 cho tài nguyên thiếu, 409 yêu cầu tải lại form, 413 cho upload vượt giới hạn, 303 cho thành công.

### Favorite công khai · TASK-010B

- Home (`/`, `/home`), Search (`/rooms`) và Detail (`/room?id=…`) nhận `requestScope.favoriteRoomIds` kiểu `Set<Integer>`. Chỉ có ID đang hiển thị mà User ACTIVE đã lưu. Kiểm membership bằng `requestScope.favoriteRoomIds.contains(room.id)`. Guest/Admin nhận set rỗng.
- Cùng commit thêm form công khai trên ba view, đặt servlet context init param `publicFavoriteForms=true` trong `WEB-INF/web.xml`. Khi có phòng có thể lưu, User ACTIVE nhận `requestScope.csrfToken` từ session hiện có. Chỉ render form nếu có User ACTIVE và token. Guest có thể dùng link đăng nhập. Trang rỗng và Admin bỏ qua form.
- Gửi `POST` URL-encoded tới `/user/favorites/toggle` kèm context path. Body có đúng một `csrfToken`, `roomId` là ID đang hiển thị và `returnTo=home|search|detail` tương ứng với view. Action không có query. Server trả `303` về đích đã validate. Trang danh sách Favorite của B dùng `returnTo=favorites`.
- Với Search, lấy giá trị từ `requestScope.filter` và `page.pageNo`. Giữ `keyword,areaId,minPrice,maxPrice,minArea,maxArea,sort,page,includeRented` nếu có giá trị hợp lệ. Gửi một input `amenityId` cho mỗi giá trị trong `filter.amenityIds`. Checkbox đã chọn gửi `includeRented=true`. Escape giá trị HTML và dùng đích cố định, tránh truyền URL tùy ý.

[Contract redirect và request attributes](MODULE_CONTRACTS.md#đích-303-favorite) · [Regression TASK-010A](../qa/TASK-010A/README.md)

### Module C → TASK-012B

Sau khi TASK-012A được review và tích hợp, Antigravity dùng `WEB-INF/views/admin/` và layout V02 để làm UI Admin. Giữ `data-tf-page="account"`, `data-tf-role="ADMIN"`, `data-tf-admin-view`, sidebar/topbar và `aria-current="page"` theo `activeWorkspaceNav`. `csrfToken` và `flashSuccess` đến từ request. Giữ thông báo, empty state và khả năng thao tác bằng bàn phím.

| View GET | Dữ liệu và thao tác cần giữ | Marker QA |
|---|---|---|
| `/admin/dashboard` | `stats` dùng các getter `long`, hai Map theo thứ tự và `pendingRooms` tối đa 5 tin. Dùng nhãn và số liệu văn bản cùng biểu đồ HTML/CSS/SVG. | `data-tf-stat` mang tên KPI. `data-tf-stat-area`/`data-tf-stat-month` mang nhãn và `data-tf-stat-count` mang số. `data-tf-pending-room` mang ID. |
| `/admin/users` | `users: List<UserBean>` dùng `id,fullName,email,role,status,createdAt`. `page: PageResult<UserBean>`. Giữ `keyword,status` trong phân trang. POST `/lock` hoặc `/unlock` dưới route danh sách, gửi `id`. Ẩn nút khóa với ADMIN. | `data-tf-admin-user`, `data-tf-admin-page`, `data-tf-admin-total`. |
| `/admin/rooms` | `rooms: List<ManagedRoomRowBean>` dùng `id,title,address,description,ownerName,areaName,price,areaM2,approvalStatus,availability,rejectReason,contentRevision`. `page: PageResult<ManagedRoomRowBean>`. Giữ `status` trong phân trang. `roomAmenities[room.id]`, `roomImages[room.id]` dùng `name` tiện nghi và `id` ảnh. Preview dùng `/media?id=…`. POST `/approve` và `/reject` gửi `id,contentRevision`, từ chối thêm `reason`. POST `/delete` gửi `id`. | `data-tf-admin-room`, `data-tf-admin-image`, marker phân trang như Users. |
| `/admin/catalog/areas` và `/admin/catalog/amenities` | `catalog` là `areas` hoặc `amenities`, `items` có `id,name`. POST `/create` gửi `name`, `/update` gửi `id,name`, `/delete` gửi `id`. Các action nằm dưới route tương ứng. | `data-tf-catalog-item` mang ID. |

Form POST dùng URL-encoded, mỗi form có một `csrfToken` trong body. Giữ HTTP 400/403/404/409 ở các phản hồi lỗi. Trùng tên và xóa danh mục đang dùng trả 409 với marker lỗi `name` hoặc `id`. Thành công trả 303 về danh sách và hiển thị flash một lần. Khi thay View chạy lại Foundation và các ca C01–C06. [Contract Admin](MODULE_CONTRACTS.md#dashboard-và-dữ-liệu-quản-trị--implemented-c) · [QA TASK-012A](../qa/TASK-012A/README.md) · [QA TASK-012B](../qa/TASK-012B/README.md)

**Tích hợp TASK-013.** Giữ `listStatus,listPage` trên form từ chối, cùng `id,contentRevision,reason,csrfToken`. Khi HTTP 400 do lý do sai, giữ `details[open]`, nội dung textarea đã escape, `aria-describedby` và `data-tf-field-error="reason"` ngay trong card lỗi. HTTP 409 do form cũ có marker `data-tf-error="409"` và liên kết GET để mở lại danh sách. [Kiểm thử trước/sau và E01–E09](../qa/TASK-013/README.md)

### Bàn giao kho ảnh và chuẩn bị demo

Tạo thư mục riêng có quyền đọc/ghi cho Tomcat và đặt `TROFINDER_MEDIA_ROOT` tới đường dẫn tuyệt đối trên máy đang dùng. Có thể dùng JVM property `trofinder.media.root`. Kho phải nằm ngoài webroot thực tế, `webapps` và `wtpwebapps`. Với JVM độc lập gọi BO thao tác ảnh, đặt thêm `-Dtrofinder.web.root` tới webroot đã triển khai hoặc thư mục chứa WAR đang deploy. Kho ảnh kiểm tra cùng quy tắc khi đọc, ghi, publish và dọn file. DB chỉ lưu basename UUID. Khi chuyển máy, ngừng ghi vào bản demo, sao chép DB demo tương ứng cùng các file đã commit sang môi trường demo riêng, giữ tên file và cấu hình lại root. `.staging` dùng tạm và có thể tạo lại. [Mẫu cấu hình](../config/media.properties.example) · [Kiểm thử TASK-009-F](../qa/TASK-009-F/README.md)

Bước tạo demo chạy sau nghiệm thu B. Dùng `MyRoomBO.create` hoặc form thật để tái sử dụng validation, transaction và kho ảnh. Tra ID khu vực và tiện nghi từ danh mục tại đích. Dùng mô hình review của C để có đủ trạng thái và cập nhật `RENTED` qua action availability. Giữ dữ liệu minh họa và manifest nguồn ảnh riêng với seed và fixture QA. Manifest ghi file hoặc khóa tin, nguồn, tác giả/công cụ tạo, giấy phép hoặc quyền sử dụng. Chỉ dùng ảnh tạo riêng, ảnh nhóm chụp hoặc có quyền sử dụng. Giữ dữ liệu người dùng hiện tại ngoài quy trình import demo.

RC1 dùng seed minh họa, kho ảnh trống. Bộ demo có ảnh sẽ đi kèm SQL và manifest riêng khi trưởng nhóm duyệt dữ liệu. [Quy trình xuất và xác minh bộ demo](DEMO_DATA.md)

## Thứ tự tích hợp

1. **A và C có thể bắt đầu cùng B.** A bàn giao `RoomCardBean`, `ManagedRoomRowBean` và API đọc card theo ID qua PR `contract-change` để B/C review sớm. A làm Home/Search/Detail từ schema và seed. C làm dashboard, danh mục và danh sách duyệt từ dữ liệu hiện có. UI dùng ảnh thay thế và giữ thao tác phụ thuộc ở trạng thái chờ.
2. **B ưu tiên MediaServlet và API chung.** B tích hợp `/media?id=…` kèm test quyền trước khi A hiển thị ảnh thật hoặc C bật preview. B cung cấp `MyRoomBO.delete` trước khi C tích hợp nút xóa. B kiểm thử form multipart tối đa trên Connector mặc định và Favorite bằng POST/303 theo mã đích và đưa `FavoriteBO.findSavedRoomIds` vào nhánh tích hợp trước khi A bật nút lưu. A dùng cùng route ảnh của B.
3. **Tích hợp cả ba luồng.** B tạo tin PENDING và kiểm tra quyền xem ảnh. C duyệt revision hiện tại. A kiểm tin lên Home/Search/Detail và B kiểm ảnh công khai theo cùng điều kiện. B sửa tin về PENDING, cả ba kiểm dữ liệu công khai bị ẩn, revision cũ bị 409 và xóa tin dọn ảnh sau commit. Đính kèm kết quả kiểm thử vào PR.

## Nhánh và Pull Request

Khi nhận baseline đã chia sẻ, mỗi người tạo nhánh từ `develop`. A dùng `feature/core-search`, B dùng `feature/user-room`, C dùng `feature/admin`. Ví dụ cho A:

```powershell
git switch develop
git switch -c feature/core-search
```

Khi có remote theo quyết định trưởng nhóm, mở PR từ nhánh tính năng vào `develop`. Ghi phạm vi, route/API thay đổi, dependency đã tích hợp, cách kiểm thử và log đã lọc secret. Có ít nhất một thành viên khác review và chạy `mvn -B -ntp clean verify`. Đánh dấu `contract-change` và xin review A/B/C khi sửa schema, Bean chung, filter hoặc hợp đồng route. Với TASK-007, review shared trước rồi đổi base PR public về `develop` sau khi shared được tích hợp. Nhánh `main` chỉ nhận mốc đã nghiệm thu. TASK-006 giữ Git local. [Nhiệm vụ theo module](TEAM_ASSIGNMENT.md)
