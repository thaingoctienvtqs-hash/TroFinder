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
| Maven unit test | 8 | 0 | 0 |
| Foundation, các dòng kiểm tra của script | 39 | 0 | 0 |
| Module A, các nhóm assertion A07-01 đến A07-26 | 26 | 0 | 0 |

Foundation có 38 mã riêng. Mã AZ-01 chạy trên hai route. A07-01 đến A07-06 dùng JDBC/MariaDB thật. A07-07 đến A07-26 dùng HTTP/Tomcat thật trên cùng DB. A07-05 đo `Com_select` trực tiếp trên đường DAO đọc card dùng chung: 3 SELECT cho 1 phòng và 3 SELECT cho 4 phòng. Phần Search có count ngoài ba lượt đọc khi trang có kết quả. [Kết quả đã lọc](runtime.txt)

Search đã chạy chuỗi tiếng Việt, dấu nháy đơn, wildcard literal `%`, `_`, `!`, bộ lọc riêng/kết hợp, sort và phân trang. Kiểm tra mã xác nhận `PreparedStatement` và sort theo hằng số. Kiểm thử chủ động bằng payload khai thác SQL **NOT TESTED**.

Kiểm thử Detail bao gồm 400/404, album theo metadata, cờ hiển thị liên hệ, Guest/Admin đã che số và User ACTIVE xem đủ. Cơ chế che xử lý số đã lưu, dạng lặp nguyên và biến thể thông dụng đã nêu trong contract. Số khác hoặc cách viết tự do có thể không được nhận diện. [Hợp đồng liên hệ](../../docs/MODULE_CONTRACTS.md#request-attributes-công-khai--implemented)

Bytecode của `Connector` trong bản Tomcat cài local khởi tạo `maxPartCount` bằng 50. Form multipart lớn nhất, MediaServlet, Favorite, các luồng B/C và Clean Delivery Test vẫn chờ mốc tương ứng. HTTP dùng WAR và JSP kỹ thuật trên Tomcat riêng. Eclipse/WTP, QA giao diện TASK-008 và máy khác chưa chạy cho checkpoint này. [Mã Connector Tomcat 10.1.61](https://raw.githubusercontent.com/apache/tomcat/10.1.61/java/org/apache/catalina/connector/Connector.java)
