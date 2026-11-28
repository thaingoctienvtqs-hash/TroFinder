# TASK-010A · Favorite công khai

Baseline tích hợp `9b1d50356d074b413ffae987b0f9d9887a1ada37`. Kiểm thử ngày 2026-11-28 (UTC+07:00) trên Tomcat 10.1.61, MariaDB 10.4.32 và JDK 17. [Kết quả đã lọc](runtime.txt)

```powershell
$tomcatHome = Read-Host 'Thư mục Tomcat 10.1.61'
$mariaDbBin = Read-Host 'Thư mục bin MariaDB'
mvn -B -ntp clean verify
powershell.exe -NoProfile -ExecutionPolicy Bypass -File scripts/Verify-Foundation.ps1 -TomcatHome $tomcatHome -MariaDbBin $mariaDbBin -ModuleB -PublicFavorite deferred
powershell.exe -NoProfile -ExecutionPolicy Bypass -File scripts/Verify-Foundation.ps1 -TomcatHome $tomcatHome -MariaDbBin $mariaDbBin -PublicFavorite enabled
```

Harness chạy từng mode trên MariaDB/Tomcat dùng một lần. Probe kiểm request attributes tại JSP forward trong bản sao WAR thử nghiệm. Probe chỉ báo tình trạng token hợp lệ hoặc vắng mặt, giữ giá trị token trong session. Đã xác nhận WAR Maven gốc không chứa probe. Mode `enabled` dùng Tomcat context parameter riêng. [Tomcat context parameters](https://tomcat.apache.org/tomcat-10.1-doc/config/context.html#Context_Parameters)

| Nhóm | PASS | FAIL | SKIP |
|---|---:|---:|---:|
| Maven unit test | 8 | 0 | 0 |
| `deferred` · Foundation / Module A / Module B / kho ảnh | 39 / 29 / 19 / 3 | 0 | 0 |
| `deferred` · Favorite công khai | 5 | 0 | 0 |
| `enabled` · Foundation / Module A / Favorite công khai | 39 / 29 / 5 | 0 | 0 |

Foundation có 38 mã riêng và 39 dòng PASS. A07-26 giữ kiểm tra số điện thoại, storage basename, link gọi và việc chưa render các control công khai. F10A-01 đến F10A-05 kiểm Guest không tạo session, Admin/LOCKED không thấy dữ liệu lưu, tập ID của tài khoản hiện tại theo trang, `RENTED`, phòng ẩn, token theo mode và POST giữ toàn bộ filter Search qua `303`. Mỗi Servlet chuẩn bị đúng một lô từ các ID hiển thị. B09-18 xác nhận trên MariaDB đường DAO dùng một SELECT cho một ID hoặc ba ID.

**NOT TESTED** · Render form Favorite công khai bằng trình duyệt và Eclipse/WTP. Form và bật tham số trong cấu hình phát hành thuộc TASK-010B. Full regression B chạy ở mode mặc định `deferred`. Mode `enabled` chạy Foundation, A và các ca Favorite. [Bàn giao Antigravity](../../docs/TEAM_HANDOVER.md#favorite-công-khai--task-010b)
