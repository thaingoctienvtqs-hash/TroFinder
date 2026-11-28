# TASK-007 · Kiểm thử Module A

Baseline là `team-baseline-v1.0` (`862c800938e82b516157fd2cbe6765e2b7966b4f`). Chạy ngày 2026-11-28 (UTC+07:00) với Java 17, Maven 3.9.16, MariaDB 10.4.32 và Tomcat 10.1.61.

## Chạy lại

```powershell
$tomcatHome = Read-Host 'Thư mục Tomcat 10.1.61'
$mariaDbBin = Read-Host 'Thư mục MariaDB bin có mysql_install_db.exe'
mvn -B -ntp clean verify
powershell.exe -NoProfile -ExecutionPolicy Bypass -File scripts/Verify-Foundation.ps1 -TomcatHome $tomcatHome -MariaDbBin $mariaDbBin -ModuleA
```

Script tạo MariaDB riêng trên loopback 13306 và Tomcat riêng trên 18081 với context `/trofinder`. Sau regression Foundation, script nạp [fixture của Module A](fixture.sql) rồi chạy [PublicRoomCheck.java](PublicRoomCheck.java). Fixture dùng dữ liệu tổng hợp, seed đã có và metadata ảnh. Script dừng các tiến trình thử nghiệm sau khi chạy. Lần chạy đã dùng bước sửa chỉ mục Aria có sẵn trong script, giới hạn ở DB quyền của instance dùng một lần.

## Kết quả

| Nhóm | PASS | FAIL | SKIP |
|---|---:|---:|---:|
| Maven unit test, build riêng PR #1 tại `7cd86d4` | 8 | 0 | 0 |
| Maven unit test, build bản sửa PR #2 | 8 | 0 | 0 |
| Foundation, các dòng kiểm tra của script | 39 | 0 | 0 |
| Module A, các nhóm assertion A07-01 đến A07-29 | 29 | 0 | 0 |

Foundation có 38 mã riêng. Mã AZ-01 chạy trên hai route. A07-01 đến A07-06 và A07-29 dùng JDBC/MariaDB thật. A07-07 đến A07-28 dùng HTTP/Tomcat thật trên cùng DB. A07-05 đo `Com_select` trực tiếp trên đường DAO đọc card dùng chung: 3 SELECT cho 1 phòng và 3 SELECT cho 4 phòng. Phần Search có count ngoài ba lượt đọc khi trang có kết quả. [Kết quả đã lọc](runtime.txt)

### TASK-007-F

- **F01 · PASS.** Chạy lại checkpoint `0ab07bc` đã tái hiện finding qua assertion A07-11 cũ. Dùng một phần số tổng hợp trong địa chỉ làm từ khóa vẫn trả về phòng. A07-27 sau sửa kiểm count và list đều loại số lặp đã lưu, kể cả đoạn số, dấu phân cách và dạng quốc tế trong tiêu đề. A07-11 và A07-27 vẫn tìm được địa chỉ có số nhà. A07-29 xác nhận cả 6 phòng seed có tiêu đề và địa chỉ không chứa chữ số. DB XAMPP local cổng 3306 không lắng nghe trong lần kiểm tra, nên nội dung hiện có của DB đó là **NOT TESTED**.
- **F02 · PASS trong phạm vi regression phòng thủ.** A07-28 gửi dấu nháy và các mảnh cú pháp SQL không hoàn chỉnh qua HTTP. Keyword được xử lý như chuỗi literal, sort và tham số số sai trả 400. Tin PENDING, REJECTED và owner LOCKED vẫn bị ẩn. Checksum cả 7 bảng thử nghiệm giống nhau trước và sau. `PreparedStatement` và whitelist sort giữ nguyên. Payload khai thác SQL có thể thực thi vẫn **NOT TESTED**.
- **Các lần chạy trung gian.** Một lần bị lỗi ghi Aria lúc cấp quyền, trước khi chạy Module A. Lần tiếp theo ghi nhận A07-27 FAIL do escape khoảng trắng trong regex SQL. Sau sửa, lần chạy cuối đạt toàn bộ số liệu ở bảng. MariaDB và Tomcat của script đã dừng. Dữ liệu XAMPP hiện có giữ nguyên.
- **Git.** PR #2 đã nhận commit contract từ nhánh shared bằng merge commit trên nhánh feature. Sau khi trưởng nhóm tích hợp PR #1 bằng merge commit, kiểm tra shared HEAD là tổ tiên của `origin/develop` trước khi đổi base PR #2. Sau đó so lại diff với `origin/develop` để xác nhận phần shared đã duyệt nằm ngoài diff public.

Kiểm thử Detail bao gồm 400/404, album theo metadata, cờ hiển thị liên hệ, Guest/Admin đã che số và User ACTIVE xem đủ. Cơ chế che xử lý số đã lưu, dạng lặp nguyên và biến thể thông dụng đã nêu trong contract. Số khác hoặc cách viết tự do có thể không được nhận diện. [Hợp đồng liên hệ](../../docs/MODULE_CONTRACTS.md#request-attributes-công-khai--implemented)

Bytecode của `Connector` trong bản Tomcat cài local khởi tạo `maxPartCount` bằng 50. Form multipart lớn nhất, MediaServlet, Favorite, các luồng B/C và Clean Delivery Test vẫn chờ mốc tương ứng. HTTP dùng WAR và JSP kỹ thuật trên Tomcat riêng. Eclipse/WTP, QA giao diện TASK-008 và máy khác chưa chạy cho checkpoint này. [Mã Connector Tomcat 10.1.61](https://raw.githubusercontent.com/apache/tomcat/10.1.61/java/org/apache/catalina/connector/Connector.java)
