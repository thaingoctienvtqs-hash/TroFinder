# TASK-016 · Clean Delivery Test cho RC1

Baseline ứng dụng `c2121d0f99aa352904929d37b8b6bb80e19db67a`. Với RC1, chỉ nạp schema và seed đi kèm. Runner tạo mới User, phòng và ảnh tổng hợp trong instance QA. Tomcat chạy WAR do người kiểm thử chọn. Môi trường test dùng Node 24, JDK 17, Tomcat 10.1.61 và MariaDB 10.4.32.

## Chạy trên gói đã giải nén

Giải nén ZIP vào thư mục mới và chuyển vào `TroFinder/`. Kiểm `SHA256SUMS.txt` trước khi build. Chuẩn bị Java/Maven, MariaDB bin có `mysql_install_db.exe` và Tomcat. Cổng 13307 và 18082 phải trống.

```powershell
$tomcat = Read-Host 'Thư mục Tomcat 10.1.61'
$maria = Read-Host 'Thư mục MariaDB bin'
mvn -B -ntp clean verify
if ($LASTEXITCODE -ne 0) { throw 'Build failed' }
powershell.exe -NoProfile -ExecutionPolicy Bypass -File qa/TASK-012B/browser/run-browser-qa.ps1 -TomcatHome $tomcat -MariaDbBin $maria -Suite delivery -WarPath dist/trofinder.war
```

Harness provision MariaDB/Tomcat cô lập với dữ liệu trong thư mục dùng một lần. Media root bắt đầu trống, nằm ngoài vùng deploy. Runner kiểm bằng HTTP, SQL và byte ảnh. Tomcat/MariaDB của harness được dừng cuối mỗi lượt. Nếu cần kiểm WAR vừa build, thay tham số cuối bằng `-WarPath target/trofinder.war`.

| Mã | Kiểm tra |
|---|---|
| RC-01 | Schema/seed từ ZIP vào database trống. |
| RC-02 | Guest, đăng ký và đăng nhập User, quyền Admin, Dashboard. |
| RC-03 | Multipart upload, tạo tin PENDING, quyền đọc ảnh trước duyệt. |
| RC-04 | Admin duyệt, Home/Search/Detail, che số liên hệ. |
| RC-05 | Favorite, CSRF và HTTP 303. |
| RC-06 | Ảnh công khai khớp byte trong media root. |
| RC-07 | Tomcat deploy WAR và kiểm lỗi Servlet/JSP. |

Kết quả của chính ZIP, SHA-256, audit cấu trúc và số liệu tổng hợp DB/kho ảnh được lưu ở repo sau khi kiểm thử. Gói có manifest liệt kê phạm vi và checksum từng file. Test kết xuất artifact cài đặt và smoke bằng HTTP trên cùng máy. Eclipse/WTP mới và lần chạy trên máy khác có mục kết quả riêng.
