# TASK-002 · Local development smoke test

Foundation v0.2 đã được chấp nhận trong phạm vi Foundation theo kết quả review V02 do trưởng nhóm cung cấp. Smoke test trên môi trường phát triển chính thức được ghi riêng bên dưới.

**TASK-002 · ACCEPTED — LOCAL SMOKE TEST.** ChatGPT đã chấp nhận kết quả dựa trên ảnh/video từ trưởng nhóm và bằng chứng Codex. Phạm vi chấp nhận là môi trường local đã kiểm thử.

## Kiểm tra môi trường

| Hạng mục | Bằng chứng |
|---|---|
| Foundation | SHA-256 ZIP V02 `BAA4D791EFD37273D920D9522FEF77104992B8747F9813D71ADFD99442062769`. Đã đối chiếu byte của 40 file source, SQL, script, POM, thiết kế gốc và mẫu config với ZIP. |
| Eclipse | Enterprise Java and Web Developers 4.41.0. Có m2e, m2e-WTP, WTP Server và adapter Tomcat v10.1. Eclipse dùng JRE đi kèm để chạy IDE. Project và Tomcat dùng Temurin JDK 17.0.21. |
| Maven | Maven CLI 3.9.16 đã chạy lệnh version với JDK 17. Eclipse có Maven 3.9.16 tích hợp. |
| Tomcat | Eclipse/WTP đã publish context `/trofinder` trên Tomcat 10.1.61, HTTP 8082. Listener dùng `javaw` của JDK 17. Năm JSP publish khớp SHA-256 với source. Workspace Eclipse đặt ngoài checkout. [WTP evidence](eclipse-wtp.txt). |
| MariaDB | Đã xác minh XAMPP MariaDB 10.4.32 lắng nghe cổng 3306. Kiểm tra trước khi tạo cho thấy chưa có schema `trofinder` và tài khoản `trofinder_app`. |
| Schema và seed | Tạo riêng `trofinder`, nạp schema và seed. Đối chiếu 7 bảng, FK tiện nghi `RESTRICT`, 2 User ACTIVE, 1 User LOCKED và 1 Admin ACTIVE. Các database có sẵn giữ nguyên. |
| Cấu hình DB | `trofinder_app@127.0.0.1` có SELECT, INSERT, UPDATE, DELETE trên từng bảng trong 7 bảng TroFinder. Lần cấp quyền theo schema gặp lỗi checksum Aria. Sau đó đã cấp quyền từng bảng thành công. `config/db.properties` được Git ignore. Chỉ commit mẫu cấu hình. |
| JDBC | **PASS LD-DB.** Dùng tài khoản ứng dụng trên chính XAMPP cổng 3306 và xác minh role cùng trạng thái của các tài khoản demo. [JDBC evidence](jdbc.txt). |

## Smoke test môi trường chính thức

**PASS LD-DB và LD-01–LD-07.** Script gọi trực tiếp Tomcat đang chạy từ Eclipse ở `http://127.0.0.1:8082/trofinder`. Trang chủ và dashboard Admin trả HTTP 200, User vào Admin nhận 403, tài khoản LOCKED bị từ chối và cả hai phiên mất quyền sau logout. JDBC đọc được bản ghi đăng ký, xác minh role USER, trạng thái ACTIVE, hash PBKDF2 và tên tiếng Việt khớp dữ liệu gửi. [HTTP evidence](http-smoke.txt) · [SQL evidence](sql.txt).

Trưởng nhóm báo cáo Eclipse có 0 errors và 8 warnings. Review ảnh/video do trưởng nhóm cung cấp xác nhận thêm validation mật khẩu. Script HTTP kiểm tra độc lập các ca LD-DB và LD-01–LD-07. Các dịch vụ giữ nguyên trong lượt kiểm tra.

`LocalSmoke.java --db-only` chỉ đọc bằng JDBC. Lượt chạy HTTP tạo một tài khoản tổng hợp trong database `trofinder` thông qua form đăng ký. Truy vấn SQL xác nhận 7 bảng, FK `RESTRICT`, 4 tài khoản seed, 1 đăng ký smoke và 28 quyền cấp trên 7 bảng. Bằng chứng chỉ ghi số lượng, role và trạng thái. Mã smoke dùng tên thử nghiệm phi cá nhân cho các lượt chạy tiếp theo.

## Lỗi môi trường

- **XAMPP khởi động lại thành công.** Theo trưởng nhóm, `multi-master.info` có replication metadata không hợp lệ. Đã sao lưu 161 file và cách ly metadata lỗi trước khi TASK-002 tiếp tục. Các database dự án cũ và SQL Server PBL4 giữ nguyên.
- **Checksum Aria còn tồn tại.** Lệnh cấp quyền theo schema gặp MariaDB 1030, Aria 176. Cấp quyền theo từng bảng TroFinder thành công và đủ cho JDBC/smoke test. Chưa sửa tận gốc và không sửa bảng quyền hệ thống theo cách ảnh hưởng database cũ.
- **Bằng chứng bàn giao.** Đường dẫn riêng được thay bằng placeholder trong 8 file QA lịch sử. Bản gốc được lưu trong vùng `runtime/` đã ignore. ZIP V02 và mã, SQL, script Foundation giữ nguyên.

## Baseline

[Danh sách 68 file baseline](baseline-files.txt) được đối chiếu trong TASK-003. Clean Delivery Test bắt buộc trước khi nộp bài và đang **NOT TESTED**. Các module tương lai vẫn PLANNED. [Tiêu chí Clean Delivery Test](../../docs/TEST_PLAN.md#clean-delivery-test)
