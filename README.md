# TroFinder

TroFinder là đồ án Công nghệ Web, đề tài 14 về website tìm kiếm nhà trọ của nhóm ba thành viên tại Đại học Bách khoa – Đại học Đà Nẵng. MVP dùng JSP–Servlet MVC, cơ sở dữ liệu với Guest/User/Admin và các nghiệp vụ xem, thêm, cập nhật, xóa, tìm kiếm.

**Trạng thái** · Foundation v0.2 đã được chấp nhận trong phạm vi Foundation (`607e558`). UI Foundation V02 (`TASK-004` / `TASK-004-F`) đã được **ACCEPTED (8.8/10)** và tích hợp vào `develop`, giữ nguyên toàn bộ backend Foundation, schema/seed, Bean dùng chung, API đọc danh mục và servlet placeholder của C. Search, quản lý tin, multipart upload, media, yêu thích, moderation, dashboard nghiệp vụ và giao diện thương mại chi tiết theo [định hướng UI Search-First](docs/UI_PRODUCT_DIRECTION.md) là PLANNED. [Bằng chứng môi trường TASK-002](qa/TASK-002/README.md) · [Bằng chứng UI Foundation TASK-004](qa/TASK-004/README.md).

**TASK-002 & TASK-005 · LOCAL SMOKE TEST ACCEPTED.** Smoke test đã PASS trên Eclipse/WTP với Tomcat 10.1.61, cổng 8082, context `/trofinder` và XAMPP MariaDB 10.4.32 (đã xác nhận UI Foundation V02 chạy live trên cổng 8082 ở TASK-005). Lỗi checksum Aria khi cấp quyền theo schema vẫn còn. Tài khoản ứng dụng đã chạy với quyền cấp trên từng bảng TroFinder. [Bằng chứng TASK-002](qa/TASK-002/README.md) · [Bằng chứng TASK-004](qa/TASK-004/README.md)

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

1. Mở source ở thư mục bất kỳ có `pom.xml`. Dùng JDK 17 và Maven. Chạy `mvn -B -ntp clean verify` để kiểm thử và tạo `target/trofinder.war`.
2. Trên MariaDB local của bạn, kiểm tra schema `trofinder`. Với schema mới, nạp `database/schema.sql` và `database/seed.sql` theo hướng dẫn ở dưới. Tạo tài khoản ứng dụng local rồi sao chép `config/db.properties.example` thành `config/db.properties` và điền thông tin trên máy bạn.
3. Trỏ `TROFINDER_DB_CONFIG` tới file local vừa tạo. Chọn một trong hai cách chạy với Tomcat 10.1.61. Dùng Eclipse/WTP theo [Team Handover](docs/TEAM_HANDOVER.md), hoặc deploy WAR vào Tomcat theo phần PowerShell bên dưới.
4. Mở `http://localhost:<cổng>/trofinder/` và thử tài khoản demo. Source bàn giao dùng chung mẫu config, SQL và tài liệu. Mỗi máy tự tạo workspace Eclipse, cấu hình server và thông tin kết nối.

## Chạy kiểm thử cô lập trên Windows

Cần JDK 17, Maven, Tomcat 10.1.61 và bộ công cụ MariaDB Windows có `mysql_install_db.exe`. Từ root repository, dùng đường dẫn công cụ trên máy của bạn.

```powershell
$tomcatHome = Read-Host 'Thư mục Tomcat 10.1.61 trên máy này'
$mariaDbBin = Read-Host 'Thư mục mysql/bin của XAMPP trên máy này'
mvn -B -ntp clean verify
powershell.exe -NoProfile -ExecutionPolicy Bypass -File .\scripts\Verify-Foundation.ps1 -TomcatHome $tomcatHome -MariaDbBin $mariaDbBin
```

Chọn JDK 17 cho `JAVA_HOME` và đặt Maven trên PATH hoặc gọi `mvn.cmd` bằng đường dẫn riêng. Script dùng một thư mục mới trong `runtime/task001`, MariaDB 13306 và Tomcat 18081 trên loopback. Script dừng hai tiến trình do nó tạo sau khi kiểm tra. ExecutionPolicy truyền cho tiến trình con.

Máy mới có thể dùng Maven và Tomcat sẵn có hoặc giải nén hai bản ZIP dưới đây vào `runtime/tools` để dùng nguyên lệnh mẫu. [Maven 3.9.16 ZIP](https://repo.maven.apache.org/maven2/org/apache/maven/apache-maven/3.9.16/apache-maven-3.9.16-bin.zip), [Tomcat 10.1.61 ZIP](https://repo.maven.apache.org/maven2/org/apache/tomcat/tomcat/10.1.61/tomcat-10.1.61.zip).

## Cài đặt chạy thử trên instance local của nhóm

Xem từng bước clone, import Maven, cấu hình Eclipse WTP và XAMPP trong [Team Handover](docs/TEAM_HANDOVER.md). Các bước dưới đây triển khai qua PowerShell.

1. Chạy MariaDB local do bạn quản lý. Với XAMPP, dùng module MySQL. Dùng account quản trị chỉ để kiểm tra và import. Nếu đã có schema `trofinder`, kiểm tra cấu trúc trước để xác định cách nâng cấp.
2. Từ root repository, import schema nếu chưa có. Chỉ import seed demo vào instance local/test của nhóm.

   ```powershell
   $mysql = Read-Host 'Đường dẫn đến mysql.exe của XAMPP trên máy này'
   $dbAdmin = 'root'
   & $mysql --protocol=TCP -h 127.0.0.1 -P 3306 -u $dbAdmin -p --execute="SELECT SCHEMA_NAME FROM INFORMATION_SCHEMA.SCHEMATA WHERE SCHEMA_NAME='trofinder';"
   & $mysql --protocol=TCP -h 127.0.0.1 -P 3306 -u $dbAdmin -p --default-character-set=utf8mb4 --execute='source database/schema.sql'
   & $mysql --protocol=TCP -h 127.0.0.1 -P 3306 -u $dbAdmin -p --default-character-set=utf8mb4 --execute='source database/seed.sql'
   ```

3. Tạo account MariaDB riêng `trofinder_app` cho host local với mật khẩu riêng và quyền `SELECT, INSERT, UPDATE, DELETE` trên `trofinder.*`. Sao chép cấu hình mẫu, sửa file bằng editor và đặt biến môi trường cho tiến trình Tomcat.

   ```powershell
   if (!(Test-Path -LiteralPath .\config\db.properties)) {
       Copy-Item -LiteralPath .\config\db.properties.example -Destination .\config\db.properties
   }
   notepad.exe .\config\db.properties
   $env:TROFINDER_DB_CONFIG = (Resolve-Path -LiteralPath .\config\db.properties).Path
   ```

   Dùng đường dẫn tuyệt đối đến file local. DBUtil cũng nhận JVM property `trofinder.db.config` với độ ưu tiên cao hơn biến môi trường. Cấu hình được đọc dưới dạng Java Properties UTF-8, nên ghi `\\` nếu mật khẩu chứa một dấu gạch ngược. Mật khẩu ứng dụng chỉ ở file local được Git ignore. Đường dẫn config nằm ngoài WAR.
4. Build như bước kiểm thử. Tạo một `CATALINA_BASE` riêng cho Tomcat 10.1.61 như dưới đây. Kiểm tra HTTP port mặc định 8080 và shutdown port 8005 trước khi chạy. Nếu trùng, đổi cổng trong `server.xml` của base local.

   ```powershell
   $env:CATALINA_HOME = (Resolve-Path -LiteralPath (Read-Host 'Thư mục Tomcat 10.1.61 trên máy này')).Path
   $env:CATALINA_BASE = Join-Path (Get-Location).Path 'runtime\local-tomcat'
   New-Item -ItemType Directory -Force -Path "$env:CATALINA_BASE\conf","$env:CATALINA_BASE\webapps","$env:CATALINA_BASE\logs","$env:CATALINA_BASE\temp" | Out-Null
   Copy-Item "$env:CATALINA_HOME\conf\*" "$env:CATALINA_BASE\conf"
   Copy-Item -LiteralPath .\target\trofinder.war -Destination "$env:CATALINA_BASE\webapps\trofinder.war"
   & "$env:CATALINA_HOME\bin\catalina.bat" run
   ```

5. Mở `http://localhost:8080/trofinder/` hoặc chạy `curl.exe -i http://localhost:8080/trofinder/home` trong cửa sổ PowerShell khác. Giữ tên WAR `trofinder.war` để context mặc định là `/trofinder`.

### Nâng cấp database v0.1 đã có dữ liệu

Với database mới, dùng schema và seed bản hiện tại. Với database `trofinder` đã tạo bằng v0.1, sao lưu trước và chạy `SHOW CREATE TABLE trofinder.room_amenities`. Nếu FK có tên `fk_room_amenities_amenity` và dùng CASCADE, chạy migration một lần bằng account quản trị trên instance TroFinder đã xác nhận. Nếu đã có FK `fk_room_amenities_amenity_restrict`, bước nâng cấp đã áp dụng.

```powershell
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
- [Bàn giao Eclipse + XAMPP + GitHub](docs/TEAM_HANDOVER.md) và [bằng chứng regression](qa/TASK-001-F/README.md)
- [Bàn giao UI Foundation](docs/TEAM_HANDOVER.md#bàn-giao-ui-cho-antigravity) · [Định hướng thiết kế sản phẩm UI](docs/UI_PRODUCT_DIRECTION.md) · [Bằng chứng UI Foundation](qa/TASK-004/README.md)

**Điều kiện nộp bài.** Clean Delivery Test là bắt buộc trên một bản checkout hoặc giải nén sạch, ưu tiên máy khác. Hiện **NOT TESTED**. [Tiêu chí và bằng chứng cần thu thập](docs/TEST_PLAN.md#clean-delivery-test)
