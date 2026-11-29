# Kế hoạch và bằng chứng kiểm thử

Chủ trì Foundation là A. Chạy Maven và harness theo [README.md](../README.md). Harness dùng MariaDB và Tomcat mới trên loopback. Kiểm tra SQL trong một transaction rồi rollback. Tài khoản đăng ký kiểm thử thuộc riêng instance đó.

| ID | Chức năng / điều kiện | Các bước và kết quả mong đợi | Trạng thái | Bằng chứng | Owner |
|---|---|---|---|---|---|
| BUILD-01 | JDK 17, Maven | `clean verify`: resolve dependency, compile, chạy 4 unit test và tạo WAR | PASS | [build.txt](../qa/TASK-001/build.txt) | A |
| BUILD-02 | WAR đã build | `jar tf` xác nhận Servlet, JSP, JDBC/JSTL và scope dependencies | PASS | [runtime.txt](../qa/TASK-001/runtime.txt) | A |
| DB-00, DB-01 | MariaDB cô lập | Xác nhận schema mới, import schema và seed hai lần, mở JDBC vào đúng instance | PASS | [runtime.txt](../qa/TASK-001/runtime.txt) | A |
| DB-02, DB-03 | Schema và seed | Kiểm tra bảy bảng InnoDB utf8mb4, PK, số lượng seed và điều kiện SQL công khai | PASS | [runtime.txt](../qa/TASK-001/runtime.txt) | A |
| DB-04, DB-05 | Ràng buộc và UTF-8 | Thử bản ghi trùng, FK lỗi, cascade, RESTRICT, giá/diện tích/lý do lỗi. Đăng ký Unicode rồi đọc lại bằng JDBC | PASS | [runtime.txt](../qa/TASK-001/runtime.txt) | A |
| AU-01–04 | Đăng ký từ Guest | Gửi form lỗi, gửi form hợp lệ, theo PRG, thử email trùng khác hoa thường | PASS | [runtime.txt](../qa/TASK-001/runtime.txt) | A |
| AU-05–06 | Đăng nhập | Sai mật khẩu/email sai định dạng bị từ chối. Đúng mật khẩu đổi session, cookie cũ mất quyền | PASS | [runtime.txt](../qa/TASK-001/runtime.txt) | A |
| AU-07–08 | Đăng xuất | GET trả 405, token cũ trả 403, POST hợp lệ hủy session | PASS | [runtime.txt](../qa/TASK-001/runtime.txt) | A |
| AU-09–10 | Tài khoản seed và session | Hai User seed đăng nhập được. User khóa bị từ chối. Tạo phiên trước khi đổi trạng thái bằng JDBC | PASS | [runtime.txt](../qa/TASK-001/runtime.txt) | A |
| AZ-01–03 | Guest, User, Admin | Guest chuyển login, User gửi role/userId vẫn nhận 403, Admin vào Admin | PASS | [runtime.txt](../qa/TASK-001/runtime.txt) | A |
| AZ-04–05 | Khóa khi vẫn có phiên | Khóa qua JDBC, request tiếp theo mất quyền, cookie cũ tiếp tục vô hiệu sau mở khóa | PASS | [runtime.txt](../qa/TASK-001/runtime.txt) | A |
| SEC-01–02 | Cookie/CSRF | Kiểm tra HttpOnly và từ chối token thiếu/sai/đến từ query | PASS | [runtime.txt](../qa/TASK-001/runtime.txt) | A |
| SEC-03 | Escape, PreparedStatement, dữ liệu session | Kiểm tra ký tự quote và Unicode qua JDBC, dấu ngoặc hiển thị dưới dạng text. Kiểm tra UserBean và HTML không có trường hash hay mật khẩu | PASS | [runtime.txt](../qa/TASK-001/runtime.txt), [AuthDAO.java](../src/main/java/vn/trofinder/model/dao/auth/AuthDAO.java) | A |
| SEC-04 | Lỗi kết nối/cấu hình | Tạm đổi tên config test, nhận 500 thân thiện, kiểm tra log đã lọc | PASS | [runtime.txt](../qa/TASK-001/runtime.txt) | A |
| SEC-05 | Secret Git | Liệt kê tracked và candidate, kiểm tra các pattern cấu hình/secret, xác nhận local config và runtime bị ignore | PASS | [git.txt](../qa/TASK-001/git.txt) | A |
| RT-01–04 | Deploy Tomcat 10.1 | GET context, kiểm tra JSTL/UTF-8, JSP dưới WEB-INF, trang 404 và log Tomcat | PASS | [runtime.txt](../qa/TASK-001/runtime.txt) | A |
| FUT-01 | Search và hiển thị công khai | Thử giá/lọc/sort/page, tin chưa duyệt/tài khoản khóa bị ẩn | NOT TESTED · PLANNED | [Contract](MODULE_CONTRACTS.md) | A |
| FUT-02 | Ownership, upload/media, yêu thích | Sửa/xóa tin người khác bị chặn. Tệp loại sai/quá hạn mức bị từ chối. Kiểm tra quyền media và dọn tệp | NOT TESTED · PLANNED | [Contract](MODULE_CONTRACTS.md) | B |
| FUT-03 | Kiểm duyệt, khóa và catalog | Thử revision cũ, từ chối có lý do, khóa User, chặn xóa area đang dùng | PASS · TASK-012A | [runtime.txt](../qa/TASK-012A/runtime.txt) | C |
| FUT-04 | Responsive và máy thứ hai | Kiểm tra 360/768/1280 và lặp build/deploy trên máy thành viên | NOT TESTED | [Thiết kế](../PROJECT_DESIGN.md) | A/B/C |

PASS nghĩa là đã chạy và đạt, FAIL là đã chạy và chưa đạt, NOT TESTED là chưa chạy, BLOCKED là thiếu điều kiện cụ thể.

## Regression TASK-001-F

Log mới dùng [Maven clean verify](../qa/TASK-001-F/build.txt) và [Verify-Foundation](../qa/TASK-001-F/runtime.txt). Bộ baseline gồm 4 unit test và 30 mã harness trong TASK-001. BUILD-01 là phiên Maven và SEC-05 là quét package/Git riêng, ngoài 30 mã harness.

| Mã | Kiểm tra bổ sung | Kết quả | Bằng chứng |
|---|---|---|---|
| F01-01 | Tomcat deploy và route Admin riêng đúng role. Script kiểm class dashboard trong WAR và log deploy. | PASS | Runtime |
| F02-01 | Form URL-encoded trùng CSRF và multipart có token trên route Foundation đều trả 403. | PASS | Runtime |
| F02-FUT | Multipart hợp lệ ở hai route upload, token sai/trùng/query, giới hạn parse và dọn file tạm. | Xem TASK-009 | [Acceptance criteria](MODULE_CONTRACTS.md#csrf-multipart) |
| F03-01 | FK schema mới và migration đều RESTRICT. Link, trạng thái duyệt và revision giữ nguyên sau migration. | PASS | Runtime |
| F03-02 | Tiện nghi đã gán bị chặn xóa. Xóa fixture chưa dùng thành công và rollback, giữ link/revision. | PASS | Runtime |
| F04-01 | Session vẫn hợp lệ khi khóa rồi mở trước lần đọc trạng thái tiếp theo. AZ-04/05 kiểm riêng phiên đã thấy LOCKED. | PASS | Runtime |
| F05-01 | CatalogBO đọc hai danh mục đúng thứ tự, dùng ID thật của MariaDB. | PASS | Runtime |
| F05-U1/F05-U2 | JavaBean properties, default filter, phân trang và danh sách chỉ đọc. | PASS | Maven Surefire |
| F06-01 | Build và chạy từ đường dẫn thứ hai, với công cụ ngoài project. | PASS | [Portability](../qa/TASK-001-F/portability.txt) |
| F06-GUI | Eclipse WTP import/publish và XAMPP Control Panel trên máy thành viên. | NOT TESTED | [Quy trình bàn giao](TEAM_HANDOVER.md) |
| F07-01 | Kiểm tra action POST, tên field và token hidden ở form login/register/logout. Các ca baseline giữ kiểm tra status, redirect, marker và escaping. | PASS | Runtime |
| F07-02 | Bản sao thay nội dung hiển thị và thứ tự thuộc tính form, chạy lại toàn bộ bộ HTTP/SQL. | PASS | [UI compatibility](../qa/TASK-001-F/ui-compatibility.txt) |

Xem [tóm tắt regression và giới hạn](../qa/TASK-001-F/README.md).

## Smoke test TASK-002

**ACCEPTED — LOCAL SMOKE TEST.** Kiểm thử trên Tomcat do Eclipse/WTP khởi chạy và MariaDB của XAMPP. [Bằng chứng môi trường và kết quả](../qa/TASK-002/README.md).

| Mã | Kiểm tra | Trạng thái |
|---|---|---|
| LD-DB | Kết nối JDBC bằng tài khoản TroFinder trên XAMPP và đối chiếu role/trạng thái demo | PASS |
| LD-01 | Eclipse publish `/trofinder` và trang chủ trả HTTP 200 | PASS |
| LD-02 | Đăng ký và đọc lại bản ghi bằng JDBC | PASS |
| LD-03 | User vào khu riêng và nhận HTTP 403 ở dashboard Admin | PASS |
| LD-04 | Admin đăng nhập và mở được dashboard | PASS |
| LD-05 | Tài khoản LOCKED bị từ chối | PASS |
| LD-06 | Phiên User/Admin sau logout bị chuyển về login khi mở lại trang riêng | PASS |
| LD-07 | Tiếng Việt hiển thị và round-trip đúng | PASS |

Lần deploy đầu thất bại ở form đăng ký vì JSP tắt session ngầm và token từ session scope bị rỗng. Servlet hiện đưa token vào request scope, sau đó harness chạy lại toàn bộ. Cảnh báo JDBC 1062, 1451, 1452 và 4025 trong output của ca DB-04 là phản hồi mong đợi khi thử vi phạm ràng buộc.

## Clean Delivery Test

**Bắt buộc trước khi nộp bài · NOT TESTED.** A lấy đúng gói dự kiến nộp hoặc checkout commit sẽ nộp vào thư mục mới trên môi trường sạch, ưu tiên máy của thành viên khác. Cài JDK 17, Maven, MariaDB và Tomcat từ nguồn riêng. Tạo DB local mới, nạp schema và seed, tạo tài khoản ứng dụng và config từ mẫu. Chạy `mvn -B -ntp clean verify`, deploy WAR và kiểm tra trang chủ, đăng ký, User/Admin, 403, LOCKED, logout, JDBC và tiếng Việt. Ghi commit hoặc SHA-256 gói, môi trường, lệnh thực thi và log đã lọc dữ liệu nhạy cảm. Chỉ ghi PASS khi chạy thành công toàn bộ trên bản sạch.

## TASK-007 · Module A và điều kiện tích hợp

| ID | Kiểm thử | Trạng thái |
|---|---|---|
| A07-01–06 | API theo thứ tự đầu vào, bỏ ID thiếu/ẩn, gồm RENTED, batch ảnh/tiện nghi và cover fallback. | PASS JDBC MariaDB |
| A07-07–22 | Home, Search, bộ lọc, sort, phân trang và mã HTTP của các route. | PASS HTTP Tomcat + MariaDB |
| A07-23–26 | Che số nguyên dạng và biến thể có dấu phân cách, +84/0 tương đương cho Guest/Admin. Số khác hoặc cách viết tự do có thể không được nhận diện. | PASS HTTP Tomcat + MariaDB |
| A07-27 | Phòng cũ lặp số liên hệ không khớp từ khóa theo số hoặc đoạn số trong title/address. Số nhà thông thường vẫn khớp. | PASS HTTP Tomcat + MariaDB |
| A07-28 | Keyword chứa dấu câu SQL được bind literal, sort và tham số số lỗi trả 400, visibility và checksum 7 bảng giữ nguyên. | PASS HTTP Tomcat + MariaDB |
| A07-29 | Kiểm tiêu đề và địa chỉ của 6 phòng seed trên instance cô lập. | PASS JDBC MariaDB |
| TASK-007-F · DB local | Kiểm dữ liệu đang có trong XAMPP. Cổng 3306 không lắng nghe lúc chạy. | NOT TESTED |
| A07-CONTACT-WRITE | B từ chối title/address lặp số liên hệ sẽ lưu khi tạo/sửa, kể cả khi chỉ đổi số liên hệ. Số nhà thông thường còn hợp lệ. | PLANNED B |
| A07-UPLOAD | B thử form lớn nhất với 5 ảnh và toàn bộ tiện nghi trên Connector mặc định Tomcat 10.1.61. | PLANNED B |
| A07-CLEAN | B kiểm dọn idempotent sau commit và đối chiếu thủ công có khoảng chờ. | PLANNED B |
| A07-FAV | B kiểm POST/CSRF/303 cho bốn mã đích, giữ Search hợp lệ và fallback đích sai. | PLANNED B |
| A07-ADMIN | C kiểm khóa ADMIN trả 403 và thống kê đủ 6 tháng, tháng trống là 0. | PASS · C02-01, C06-01 |

Kiểm thử với payload khai thác SQL có thể thực thi là NOT TESTED. Chạy Clean Delivery Test tại mốc tích hợp A/B/C và trên ZIP cuối cùng trước khi nộp. [Bằng chứng TASK-007](../qa/TASK-007/README.md)

## TASK-009 · Module B

Chạy `Verify-Foundation.ps1 -ModuleB` sau Maven để kiểm lại Foundation và Module A rồi chạy B. Fixture Java tạo ảnh tổng hợp. Fixture SQL tạo lỗi ghi metadata có kiểm soát trên MariaDB cô lập để kiểm tra rollback. [Lệnh chạy và phạm vi](../qa/TASK-009/README.md)

| Phạm vi | Trường hợp |
|---|---|
| Hồ sơ và tin của User | Role, phiên, mật khẩu, ownership, trạng thái, revision đồng thời, FK, dữ liệu liên hệ, xóa CASCADE. |
| Kho ảnh và multipart | 5 ảnh và toàn bộ tiện nghi, JPEG/PNG, type và kích thước, CSRF, lỗi body, file tạm, cover/fallback, cleanup sau rollback hoặc commit. |
| Media và Favorite | Quyền đọc theo DB, file thiếu, chuyển kho, cache, API xóa chung, trang Favorite ẩn dữ liệu tin ẩn và redirect cố định. |
| TASK-010B · UI User & công khai | `publicFavoriteForms=true`, gallery/lightbox `/media?id=…`, preview/upload/edit/delete 5 ảnh, `409` revision, Favorite công khai và chế độ No-JS đều PASS trên instance cô lập. [Bằng chứng TASK-010B](../qa/TASK-010B/README.md) |
| Chờ mốc tiếp theo | Review Module C, bộ demo hoàn chỉnh, Eclipse/WTP sau tích hợp và Clean Delivery Test. |

## TASK-012A · Module C

| ID | Kiểm thử trên Tomcat + MariaDB cô lập | Trạng thái |
|---|---|---|
| C01-01 | Guest/User/Admin, bảo vệ route ghi và CSRF thiếu/sai/lặp/query. | PASS |
| C02-01–02 | Tìm literal, lọc/phân trang, khóa ADMIN 403, khóa/mở User, phiên cũ, Search/Detail/Media/Favorite. | PASS |
| C03-01–02 | Duyệt/từ chối, preview Admin, visibility, lý do, revision và trạng thái cũ, hai Admin và chủ tin cạnh tranh. | PASS |
| C04-01 | Dùng BO xóa chung, CASCADE, dọn ảnh sau commit, giữ tệp ngoài kho, sửa/xóa cạnh tranh. | PASS |
| C05-01–02 | Ghi hai danh mục, ràng buộc UNIQUE/FK, trùng tên đồng thời, gán/xóa cạnh tranh và đồng bộ view A/B. | PASS |
| C06-01 | Đối chiếu 7 KPI, biểu đồ theo khu vực, đủ 6 tháng có tháng 0 và 5 tin PENDING mới nhất với SQL độc lập. | PASS |

Regression Foundation, A, B, Storage, Shared Media và Public Favorite ở chế độ enabled đều PASS. [Lệnh chạy và log TASK-012A](../qa/TASK-012A/README.md)

## TASK-012B · Giao diện quản trị (Module C UI)

| Hạng mục | Kiểm thử trên Tomcat 10.1.61 + MariaDB 10.4.32 cô lập | Trạng thái |
|---|---|---|
| Build & JS syntax | `node --check` cho 4 tệp JS + `mvn -B -ntp clean verify` (8 unit test, đóng gói WAR) | PASS · [build.txt](../qa/TASK-012B/build.txt) |
| Full Regression + Shared Media | `Verify-Foundation` (`-ModuleB -PublicFavorite enabled -ModuleC`, `-SharedMedia outside`, `-SharedMedia webroot`): 189 dòng `PASS` | PASS · [runtime.txt](../qa/TASK-012B/runtime.txt) |
| Browser E2E (`E2E-C01..E2E-C07`) | Dashboard KPI/charts 0-fill, User filter/pagination/ADMIN guard/cảnh báo khóa (F04), Room album/Lightbox tách khỏi `inert` với click chuột & `Tab`/`Shift+Tab`/`Escape`/backdrop thật trên desktop & mobile cho album 1/nhiều ảnh (F01)/approve/reject 400/stale 409/delete, gallery Module A & `/user/rooms`, Catalog CRUD/409, responsive `360..1440px` & chế độ No-JS | PASS · [runtime.txt](../qa/TASK-012B/runtime.txt) |
| Finding ngoài phạm vi Frontend | F02 (mapping `409`), F03 (ngữ cảnh form từ chối khi `400`) | Xử lý ở TASK-013 · [bằng chứng](../qa/TASK-013/README.md) |
| Eclipse/WTP Admin & Clean Delivery | Kiểm thử deploy Eclipse/WTP bản Admin và Clean Delivery Test trên máy khác | NOT TESTED |

[Tài liệu và bằng chứng TASK-012B](../qa/TASK-012B/README.md) · [Ảnh chụp](../qa/TASK-012B/screenshots/)

## TASK-013 · Tích hợp hệ thống

E01–E09 chạy trên WAR với MariaDB và Tomcat cô lập, từ đăng ký tài khoản qua vòng đời của hai tin đến xóa và đối chiếu dashboard. Kiểm lại Foundation/A/B/C, Storage, Shared Media, Public Favorite và Chrome TASK-010B/TASK-012B. Kiểm tra F02/F03 gồm mã HTTP, marker, cách khôi phục thao tác và trường hợp tắt JavaScript. [Ma trận và kết quả chạy](../qa/TASK-013/README.md)

## TASK-015 · Hoàn thiện giao diện & UX thương mại (`feature/final-ui-polish` — PENDING REVIEW)

Nâng cấp khu vực tải ảnh phòng trọ (`room-form.jsp`, `workspace.css`, `user-workspace.js`), bố cục lưới 3 cột cân đối cho thẻ xem trước và album ảnh đã lưu, chuẩn hóa văn phong tiếng Việt trên `login.jsp` / `register.jsp`, căn lại sidebar trang đăng ký và chống ngắt dòng giá/diện tích trong `my-rooms.jsp`:

- JS/MJS syntax (`node --check` 6 tệp), `mvn -B -ntp clean verify` (8 unit test PASS, đóng gói WAR), `Verify-Foundation.ps1` (`-ModuleB -PublicFavorite enabled -ModuleC`: 104 `PASS`; `-SharedMedia outside`: 44 `PASS`; `-SharedMedia webroot`: 41 `PASS`), `TASK-010B` (`ALL_BROWSER_E2E_CHECKS_PASSED_OK`), `TASK-012B` (`ALL_TASK012B_E2E_PASS`), `TASK-013` integration (`E01–E09`, `F02-ADMIN`, `F03-REJECT`, `F02-USER`), và Browser QA `TASK-015` (`T01–T05`: drag-over/drop, 1..5 ảnh, MIME/size/`>5` reject, fallback `DataTransfer`, No-JS upload, giới hạn `5 / 5`, responsive `360..1440px`, zero console/page/Tomcat errors): tổng cộng `236` dòng `PASS`, `0` FAIL, `0` SKIP.
- Chưa kiểm tra trong lượt này (`NOT TESTED`): chạy trực tiếp trên Eclipse/WTP và Clean Delivery Test trên máy khác. Hạng mục `TASK-011` Demo Dataset giữ trạng thái `DEFERRED`. [Bằng chứng và hướng dẫn chạy lại](../qa/TASK-015/README.md)
