# TroFinder

TroFinder là đồ án Công nghệ Web, đề tài 14 về website tìm kiếm nhà trọ của nhóm ba thành viên tại Đại học Bách khoa – Đại học Đà Nẵng. MVP dùng JSP–Servlet MVC, cơ sở dữ liệu với Guest/User/Admin và các nghiệp vụ xem, thêm, cập nhật, xóa, tìm kiếm.

**Trạng thái** · Foundation v0.2 đã được chấp nhận trong phạm vi Foundation (`607e558`). UI Foundation V02 (`TASK-004` / `TASK-004-F`) đã được **ACCEPTED (8.8/10)** và tích hợp vào `develop`. [Bằng chứng môi trường TASK-002](qa/TASK-002/README.md) · [Bằng chứng UI Foundation TASK-004](qa/TASK-004/README.md).

**TASK-002 & TASK-005 · LOCAL SMOKE TEST ACCEPTED.** Smoke test đã PASS trên Eclipse/WTP với Tomcat 10.1.61, cổng 8082, context `/trofinder` và XAMPP MariaDB 10.4.32 (đã xác nhận UI Foundation V02 chạy live trên cổng 8082 ở TASK-005). Lỗi checksum Aria khi cấp quyền theo schema vẫn còn. Tài khoản ứng dụng đã chạy với quyền cấp trên từng bảng TroFinder. [Bằng chứng TASK-002](qa/TASK-002/README.md) · [Bằng chứng TASK-004](qa/TASK-004/README.md)

**TASK-007 · Module A đã tích hợp vào `develop`.** Checkpoint shared cập nhật contract A/B/C trên `team-baseline-v1.0`. Checkpoint public thêm Home, Search và Detail dùng MariaDB, với JSP kỹ thuật trên layout V02. TASK-007-F loại số liên hệ lặp trong tiêu đề và địa chỉ trước khi so khớp từ khóa. [Bằng chứng và lệnh chạy lại](qa/TASK-007/README.md) · [Module Contracts](docs/MODULE_CONTRACTS.md) · [A](docs/TEAM_ASSIGNMENT.md#module-a) · [B](docs/TEAM_ASSIGNMENT.md#module-b) · [C](docs/TEAM_ASSIGNMENT.md#module-c)

**TASK-008 · Giao diện công khai thương mại (`feature/public-ui`).** Nâng cấp Home, Search, Room Detail, card và phân trang theo hướng Search-First trên dữ liệu thật của Module A (`public.css`, `public.js`, navigation `Tìm phòng trọ`, drawer lọc mobile có focus trap và che/mở SĐT theo role). [Bằng chứng TASK-008](qa/TASK-008/README.md)

**TASK-009 / TASK-009-F · Module B đã tích hợp.** Có hồ sơ, quản lý tin, ảnh JPEG/PNG local và Favorite với view kỹ thuật. [Bàn giao Module B](docs/TEAM_HANDOVER.md#module-b--task-010) · [Bằng chứng TASK-009-F](qa/TASK-009-F/README.md)

**TASK-010A · Backend Favorite công khai đã tích hợp.** Home, Search và Detail lấy trạng thái lưu theo lô cho User ACTIVE. [Contract bàn giao TASK-010B](docs/TEAM_HANDOVER.md#favorite-công-khai--task-010b) · [Kiểm thử TASK-010A](qa/TASK-010A/README.md)

**TASK-010B / TASK-010B-F · Giao diện khu vực User & tích hợp công khai đã vào `develop`.** Kích hoạt `publicFavoriteForms=true` trong `web.xml`, hiển thị ảnh thật `/media?id=…` kèm gallery/lightbox và nút Lưu tin trên Home/Search/Detail, và hoàn thiện giao diện thương mại cho `/user/rooms`, `/user/rooms/create`, `/user/rooms/edit`, `/user/favorites`, `/user/profile`. [Bằng chứng TASK-010B](qa/TASK-010B/README.md)

**TASK-012A · Module C backend đã tích hợp vào `develop`.** Dashboard đọc số liệu MariaDB. Admin có thể khóa/mở tài khoản, duyệt/từ chối/xóa tin, xem ảnh qua MediaServlet và quản lý khu vực, tiện nghi. [Kiểm thử TASK-012A](qa/TASK-012A/README.md) · [Bàn giao TASK-012B](docs/TEAM_HANDOVER.md#module-c--task-012b)

**TASK-012B / TASK-012B-F · Giao diện quản trị thương mại đã tích hợp vào `develop`.** Hoàn thiện Dashboard, bảng tài khoản responsive, album ảnh và Lightbox, form kiểm duyệt và quản lý danh mục. TASK-011 dataset tiếp tục DEFERRED. [Bằng chứng TASK-012B](qa/TASK-012B/README.md)

**TASK-013 · Tích hợp A/B/C trên `feature/system-integration`.** HTTP 409 do `sendError` dùng trang lỗi TroFinder. Form từ chối sai giữ tin, tab, trang, lý do và revision đã gửi. Kiểm thử E01–E09 chạy trên MariaDB và Tomcat cô lập. [Kiểm thử và audit bàn giao](qa/TASK-013/README.md)

**TASK-015 · Hoàn thiện giao diện và UX đã tích hợp vào `develop`.** Hoàn thiện dropzone tải ảnh, album, hiển thị giá và thuật ngữ tiếng Việt. [Bằng chứng TASK-015](qa/TASK-015/README.md)

**TASK-016 · Release Candidate RC1.** Gói bàn giao dùng schema và seed minh họa, kho ảnh bắt đầu trống. [Cài đặt bằng Eclipse hoặc WAR](docs/INSTALLATION.md) · [Hướng dẫn Guest/User/Admin](docs/USER_GUIDE.md) · [Kiến trúc và chức năng](docs/SYSTEM_OVERVIEW.md) · [Clean Delivery Test](qa/TASK-016/README.md)

| Thành phần | Phiên bản dùng trong Foundation |
|---|---|
| Java | Temurin JDK 17.0.21 |
| Maven / đóng gói | Maven 3.9.16, WAR `trofinder.war` |
| Web container | Tomcat 10.1.61, Jakarta Servlet 6.0, JSP 3.1 |
| JSP taglib | Jakarta Tags API 3.0.0, GlassFish implementation 3.0.1 |
| Cơ sở dữ liệu | MariaDB 10.4.32 từ XAMPP 8.2.12 |
| JDBC | MariaDB Connector/J 3.5.3 |

HTTP request qua Filter → Servlet (Controller) → BO (nghiệp vụ) → DAO (JDBC và PreparedStatement). Bean truyền dữ liệu giữa các tầng. Servlet forward GET hoặc POST lỗi tới JSP (View), redirect sau POST thành công (PRG). PBKDF2, CSRF, JSTL và Maven là kỹ thuật bổ sung bên cạnh kiến thức JSP–Servlet/JDBC của môn học.

## Chạy nhanh trên máy khác

1. Clone bản repo được trưởng nhóm chia sẻ và mở `develop` trong thư mục chứa `pom.xml`. Dùng JDK 17, Maven, MariaDB và Tomcat 10.1.61.
2. Với schema local mới, nạp `database/schema.sql` rồi `database/seed.sql`. Tạo tài khoản ứng dụng riêng, sao chép mẫu DB config và đặt `TROFINDER_DB_CONFIG` tới file local.
3. Import **Existing Maven Projects** và thêm Tomcat trong Eclipse, hoặc chạy `mvn -B -ntp clean verify` rồi deploy `target/trofinder.war`. Mở `/trofinder/` tại cổng local. [Cách clone, cấu hình DB và chạy](docs/TEAM_HANDOVER.md#thiết-lập-local)

Khi dùng ảnh, tạo một thư mục riêng, ngoài webroot triển khai, `webapps` và `wtpwebapps`. Cấp quyền đọc/ghi cho Tomcat rồi đặt `TROFINDER_MEDIA_ROOT`. Tomcat tự ghi nhận webroot thực tế. JVM độc lập dùng API ảnh đặt thêm `-Dtrofinder.web.root` theo mẫu. Khi bàn giao, sao chép kho ảnh cùng DB tương ứng và giữ tên file. [Mẫu cấu hình](config/media.properties.example)

## Chạy kiểm thử cô lập trên Windows

Cần JDK 17, Maven, Tomcat 10.1.61 và bộ công cụ MariaDB Windows có `mysql_install_db.exe`. Từ root repository, dùng đường dẫn công cụ trên máy của bạn.

```powershell
$tomcatHome = Read-Host 'Thư mục Tomcat 10.1.61 trên máy này'
$mariaDbBin = Read-Host 'Thư mục mysql/bin của XAMPP trên máy này'
mvn -B -ntp clean verify
powershell.exe -NoProfile -ExecutionPolicy Bypass -File .\scripts\Verify-Foundation.ps1 -TomcatHome $tomcatHome -MariaDbBin $mariaDbBin
```

Thêm `-ModuleA` vào lệnh script để chạy thêm JDBC và HTTP cho Module A sau regression Foundation. Dùng `-ModuleB` để chạy Foundation, A và B trên cùng instance thử nghiệm với kho ảnh riêng. Chạy Favorite công khai với `-PublicFavorite deferred` hoặc `-PublicFavorite enabled` trong instance riêng cho từng chế độ. Fixture QA tách khỏi seed. [Lệnh kiểm thử Favorite](qa/TASK-010A/README.md)

Chọn JDK 17 cho `JAVA_HOME` và đặt Maven trên PATH hoặc gọi `mvn.cmd` bằng đường dẫn riêng. Script dùng một thư mục mới trong `runtime/task001`, MariaDB 13306 và Tomcat 18081 trên loopback. Script dừng hai tiến trình do nó tạo sau khi kiểm tra. ExecutionPolicy truyền cho tiến trình con.

Dùng `-ModuleB -PublicFavorite enabled -ModuleC` để chạy chuỗi Foundation, A, B, Storage, Public Favorite và C trên WAR tích hợp. Chạy `-SharedMedia outside` và `-SharedMedia webroot` riêng. [Lệnh và log kiểm thử](qa/TASK-012A/README.md)

Máy mới có thể dùng Maven và Tomcat sẵn có hoặc giải nén hai bản ZIP dưới đây vào `runtime/tools` để dùng nguyên lệnh mẫu. [Maven 3.9.16 ZIP](https://repo.maven.apache.org/maven2/org/apache/maven/apache-maven/3.9.16/apache-maven-3.9.16-bin.zip), [Tomcat 10.1.61 ZIP](https://repo.maven.apache.org/maven2/org/apache/tomcat/tomcat/10.1.61/tomcat-10.1.61.zip).

### Nâng cấp database v0.1 đã có dữ liệu

Với database mới, dùng schema và seed bản hiện tại. Với database `trofinder` đã tạo bằng v0.1, sao lưu trước và chạy `SHOW CREATE TABLE trofinder.room_amenities`. Nếu FK có tên `fk_room_amenities_amenity` và dùng CASCADE, chạy migration một lần bằng account quản trị trên instance TroFinder đã xác nhận. Nếu đã có FK `fk_room_amenities_amenity_restrict`, bước nâng cấp đã áp dụng.

```powershell
$mysql = Read-Host 'Đường dẫn client mysql local'
$dbAdmin = Read-Host 'Tài khoản quản trị MariaDB'
& $mysql --protocol=TCP -h 127.0.0.1 -P 3306 -u $dbAdmin -p --execute='SHOW CREATE TABLE trofinder.room_amenities'
& $mysql --protocol=TCP -h 127.0.0.1 -P 3306 -u $dbAdmin -p --execute='source database/migrations/002_restrict_amenity_delete.sql'
& $mysql --protocol=TCP -h 127.0.0.1 -P 3306 -u $dbAdmin -p --execute='SHOW CREATE TABLE trofinder.room_amenities'
```

Migration đổi FK trong một lệnh ALTER, giữ liên kết tiện nghi và revision hiện có. Kiểm thử migration dùng MariaDB 10.4.32 trên instance cô lập. [Cú pháp ALTER TABLE của MariaDB](https://mariadb.com/docs/server/reference/sql-statements/data-definition/alter/alter-table).

### Tài khoản demo

Các tài khoản local/test đều dùng mật khẩu ứng dụng công khai `TroFinder-Demo-001!`. SQL chỉ chứa hash có salt riêng cho từng account.

| Email | Role | Trạng thái |
|---|---|---|
| `admin@example.test` | ADMIN | ACTIVE |
| `an@example.test`, `binh@example.test` | USER | ACTIVE |
| `chi@example.test` | USER | LOCKED |

## Phối hợp nhóm

A phụ trách nền tảng, auth và tìm kiếm (40% dự kiến). B phụ trách User và tin phòng (30%). C phụ trách Admin và kiểm duyệt (30%). Nhánh hiện có gồm `main` (baseline `foundation-v0.2`), `develop` (đã tích hợp UI Foundation V02 từ `feature/ui-foundation`), và các nhánh module dự kiến tách từ `develop`: `feature/core-search` (A), `feature/user-room` (B) và `feature/admin` (C).

- [Thiết kế gốc](PROJECT_DESIGN.md) và [rà soát TASK-001](docs/PROJECT_DESIGN.md)
- [Contract A/B/C](docs/MODULE_CONTRACTS.md) và [WBS](docs/TEAM_ASSIGNMENT.md)
- [Cây thư mục](PROJECT_TREE.md), [quy tắc cộng tác](AGENTS.md) và [kế hoạch kiểm thử](docs/TEST_PLAN.md)
- [Bàn giao local, thứ tự tích hợp và PR](docs/TEAM_HANDOVER.md) và [bằng chứng regression](qa/TASK-001-F/README.md)
- [Bàn giao UI Foundation](docs/TEAM_HANDOVER.md#bàn-giao-ui-cho-antigravity) · [Định hướng thiết kế sản phẩm UI](docs/UI_PRODUCT_DIRECTION.md) · [Bằng chứng UI Foundation](qa/TASK-004/README.md)

**Điều kiện nộp bài.** Đối chiếu Clean Delivery Test theo đúng artifact sẽ nộp. Kết quả CLI của RC1, Eclipse/WTP và máy khác được ghi riêng. [Tiêu chí và bằng chứng](docs/TEST_PLAN.md#clean-delivery-test)
