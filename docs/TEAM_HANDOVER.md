# Bàn giao môi trường TroFinder

## Clone và import

1. Cài hoặc chọn JDK 17, Maven, Eclipse IDE for Enterprise Java and Web Developers có m2e/WTP, Tomcat 10.1.61 độc lập và XAMPP có MariaDB. Chọn JDK 17 trong **Window → Preferences → Java → Installed JREs**. Tomcat đi kèm XAMPP không dùng cho dự án này.
2. Sau khi trưởng nhóm tạo remote và có commit đầu tiên, chạy `git clone <URL_REPO_NHOM>` rồi mở thư mục chứa `pom.xml`. Khi remote chưa có, giải nén gói review vào thư mục local. Tools và workspace của mỗi thành viên có thể đặt ở đường dẫn riêng.
3. Trong Eclipse chọn **File → Import → Maven → Existing Maven Projects**. Chọn thư mục chứa `pom.xml`, tích project `vn.trofinder:trofinder` và bấm **Finish**. Đợi Maven resolve dependency. Nếu metadata chưa cập nhật, chọn **Maven → Update Project**. [Tài liệu Eclipse m2e](https://eclipse.dev/m2e/).
4. Mở **Window → Show View → Servers**. Chọn **New → Server → Apache → Tomcat v10.1 Server**, trỏ đến thư mục cài Tomcat 10.1.61 và chọn JDK 17. Đặt server mới trong workspace riêng. Mở **Project Properties → Web Project Settings** để kiểm tra context root `trofinder`. Trong **Servers**, dùng **Add and Remove…** để thêm TroFinder. Nếu cần, kiểm tra lại path `/trofinder` ở tab **Modules**. [Eclipse WTP](https://help.eclipse.org/latest/topic/org.eclipse.wst.server.ui.doc.user/topics/twaddprj.html).

## MariaDB local của mỗi thành viên

1. Mở XAMPP Control Panel và Start mục **MySQL** của instance local. Kiểm tra cổng liên quan trước khi dùng. Chạy các lệnh SQL từ thư mục chứa `pom.xml`. Dùng client có sẵn trong `mysql/bin` của XAMPP hoặc đường dẫn executable qua biến riêng nếu nó chưa có trên PATH.

   ```powershell
   $mysql = Read-Host 'Đường dẫn đến mysql.exe của XAMPP trên máy này'
   $port = 3306
   & $mysql --protocol=TCP -h 127.0.0.1 -P $port -u root -p --execute="SHOW DATABASES LIKE 'trofinder'"
   & $mysql --protocol=TCP -h 127.0.0.1 -P $port -u root -p --default-character-set=utf8mb4 --execute='source database/schema.sql'
   & $mysql --protocol=TCP -h 127.0.0.1 -P $port -u root -p --default-character-set=utf8mb4 --execute='source database/seed.sql'
   ```

   Chỉ import schema/seed theo trên nếu chưa có database `trofinder`. Instance MariaDB của mỗi máy là riêng, nên mọi máy có thể dùng tên schema `trofinder`. Với bản v0.1 có dữ liệu, xem [hướng dẫn migration](../README.md#nâng-cấp-database-v01-đã-có-dữ-liệu).
2. Tạo account local riêng `trofinder_app` và cấp `SELECT, INSERT, UPDATE, DELETE` trên `trofinder.*`. Dùng một mật khẩu local do bạn tự đặt. Có thể chạy hai câu SQL trong tab **SQL** của phpMyAdmin bằng account quản trị, thay chuỗi mẫu trước khi thực thi.

   ```sql
   CREATE USER 'trofinder_app'@'127.0.0.1' IDENTIFIED BY '<mật khẩu local tự đặt>';
   GRANT SELECT, INSERT, UPDATE, DELETE ON trofinder.* TO 'trofinder_app'@'127.0.0.1';
   ```

3. Sao chép `config/db.properties.example` thành `config/db.properties`. Điền cổng, database, username và mật khẩu thực tế. File này được Git ignore. Mở **Servers**, double-click server, chọn **Open launch configuration → Environment → New**. Tạo biến `TROFINDER_DB_CONFIG` có giá trị là đường dẫn tuyệt đối tới file riêng. Có thể dùng **Arguments → VM arguments** với `-Dtrofinder.db.config="<đường dẫn file config>"` thay cho biến môi trường.

## Chạy thử và phân module

1. Chọn HTTP port trống trong cấu hình server. TASK-002 dùng 8082. Start riêng server TroFinder và mở `http://localhost:<cổng>/trofinder/`.
2. Dùng tài khoản demo ở [README](../README.md#tài-khoản-demo). User đăng nhập vào `/user/account`, Admin vào `/admin/dashboard`. Tài khoản LOCKED bị từ chối. Thử logout và mở lại trang riêng để xác nhận phiên bị hủy.
3. A giữ `model.bean`, `model.*.catalog`, Filter, auth và các file dùng chung. B làm `controller.user`, `model.*.user`, profile/tin/ảnh/Favorite và BO xóa tin chung. C làm `controller.admin.DashboardServlet` hiện có, các API admin khác và ghi danh mục. A/B/C dùng `model.bo.catalog.CatalogBO` để đọc danh mục. Tra route, lỗi và HTML marker trong [Module Contracts](MODULE_CONTRACTS.md).
4. Tạo nhánh module sau khi có remote và nhánh nền chung từ trưởng nhóm, theo [Team Assignment](TEAM_ASSIGNMENT.md). Mở PR khi cần thay đổi file chung.

**Bằng chứng.** TASK-002 đã chạy trên Eclipse/WTP và XAMPP tại máy trưởng nhóm. Các máy khác tự cấu hình runtime, workspace và file DB local. Giảng viên có thể dùng luồng Maven WAR để thử mà không cần cấu hình Eclipse. [Kết quả TASK-002](../qa/TASK-002/README.md)

## Bàn giao UI cho Antigravity

Chờ ChatGPT giao việc. Khi được giao, lấy nhánh làm việc từ `develop` tại baseline `foundation-v0.2`. A review các phần giao diện dùng chung. B/C tiếp tục sở hữu nghiệp vụ của module tương ứng.

### Phạm vi

- Làm layout, HTML/JSTL, CSS và JavaScript hỗ trợ tương tác cho trang chủ, đăng nhập, đăng ký, trang User, trang Admin kỹ thuật và trang lỗi. Có thể tách fragment JSP và thêm CSS/JS tĩnh dưới `src/main/webapp/assets/`. Giữ các JSP mà Servlet đang forward trong `WEB-INF/views`.
- Giữ văn bản tiếng Việt UTF-8, label gắn với input, focus bằng bàn phím và thông báo lỗi đọc được. JavaScript hỗ trợ form HTML hiện có. Validation, quyền, session, CSRF và redirect do backend quyết định.
- Giữ Servlet, Filter, Bean/BO/DAO, SQL, cấu hình server và hợp đồng dữ liệu của A/B/C. Search, room CRUD, media/upload, Favorite, moderation và dashboard nghiệp vụ vẫn PLANNED. Nội dung giao diện chỉ gọi route đã triển khai trong baseline.

### Hợp đồng cần giữ

Mọi link, asset và form action dùng context-aware URL như `<c:url>`. Giữ form `POST` ở dạng URL-encoded với đúng một input hidden `csrfToken` lấy từ `requestScope.csrfToken`. Giữ nguyên tên field mà Servlet đọc.

| View hoặc luồng | Contract |
|---|---|
| Home `/`, `/home` | `data-tf-page="home"`. Guest có link `/login` và `/register`, User có link `/user/account`, Admin có link `/admin/dashboard`. |
| Login `/login` | POST `email`, `password`, `csrfToken`. Render `email`, `error` và `flashSuccess` từ request. Khi có flash đăng ký, giữ `data-tf-flash="registered"`. |
| Register `/register` | POST `fullName`, `email`, `phone`, `password`, `confirmation`, `csrfToken`. Giữ giá trị nhập lại được phép và lấy lỗi từ `fieldErrors`. Chỉ gắn `data-tf-field-error="<field>"` khi có thông báo tương ứng. |
| User `/user/account` và Admin `/admin/dashboard` | View chung có `data-tf-page="account"` và `data-tf-role="USER"` hoặc `"ADMIN"` theo `requestScope.loggedUser.role`. Hiển thị an toàn `accountArea`, `loggedUser.fullName` và POST `/logout` với CSRF. |
| Trang lỗi | Giữ `data-tf-error="<HTTP status>"` từ `jakarta.servlet.error.status_code` và link về `/home`. Giữ phản hồi HTTP thực tế của server. |

Giữ escape bằng `<c:out>` cho giá trị động. Giữ lỗi form 400, redirect 303 sau POST thành công, redirect 302 tới login khi Guest vào khu riêng, 403 khi sai role hoặc CSRF và 405 khi dùng GET để logout với phiên hợp lệ. Chi tiết nằm trong [Module Contracts](MODULE_CONTRACTS.md#web-contract).

### Kiểm tra khi trả giao diện

Chạy `mvn -B -ntp clean verify` và regression Foundation theo [Test Plan](TEST_PLAN.md). Trên môi trường local kiểm tra trang chủ, đăng ký và lỗi theo field, flash, đăng nhập User/Admin, 403, LOCKED, logout và UTF-8. Đính kèm log đã lọc secret. Nếu phát hiện cần đổi contract, ghi rõ route/field/marker bị ảnh hưởng và chuyển cho A/B/C review trước khi sửa. Clean Delivery Test là điều kiện nộp bài riêng. [Tiêu chí Clean Delivery Test](TEST_PLAN.md#clean-delivery-test)
