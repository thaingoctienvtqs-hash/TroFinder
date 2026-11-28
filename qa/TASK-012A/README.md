# TASK-012A · Kiểm thử Module C

Baseline `17875d9c4afee1ba438c00899d9c29b87b41419a`. Môi trường kiểm thử dùng JDK 17, Maven 3.9.16, Tomcat 10.1.61 và MariaDB 10.4.32. Script tạo database, Tomcat và kho ảnh thử nghiệm mới trong `runtime/task001/`, lắng nghe loopback tại 13306 và 18081, rồi dừng các tiến trình nó đã khởi tạo.

## Chạy lại từ thư mục dự án

Đặt `JAVA_HOME` tới JDK 17 và Maven trên PATH. Dùng bộ công cụ MariaDB cho Windows có `mysql_install_db.exe`. Lệnh phải chạy lần lượt vì các lượt dùng chung cổng.

```powershell
$tomcatHome = Read-Host 'Thư mục Tomcat 10.1.61'
$mariaDbBin = Read-Host 'Thư mục MariaDB bin'
mvn -B -ntp clean verify
if ($LASTEXITCODE -ne 0) { throw 'Maven verify failed' }
$qa = '.\scripts\Verify-Foundation.ps1'
powershell.exe -NoProfile -ExecutionPolicy Bypass -File $qa -TomcatHome $tomcatHome -MariaDbBin $mariaDbBin -ModuleB -PublicFavorite enabled -ModuleC
powershell.exe -NoProfile -ExecutionPolicy Bypass -File $qa -TomcatHome $tomcatHome -MariaDbBin $mariaDbBin -SharedMedia outside
powershell.exe -NoProfile -ExecutionPolicy Bypass -File $qa -TomcatHome $tomcatHome -MariaDbBin $mariaDbBin -SharedMedia webroot
```

`fixture.sql` chỉ được nạp vào database cô lập sau các regression A/B. Fixture thêm dữ liệu tổng hợp và dùng lại hash tài khoản demo có sẵn trong seed. `AdminCheck.java` dùng mật khẩu demo đã công bố trong README dự án để gửi HTTP thật đến WAR, dùng JDBC đối chiếu dữ liệu và kiểm tra tệp ảnh tổng hợp trong thư mục dùng một lần. Các ca cạnh tranh gửi hai request độc lập tới cùng Tomcat và kiểm tra cả HTTP lẫn trạng thái cuối trong MariaDB.

## Kết quả

| Phạm vi | Kết quả |
|---|---|
| Maven clean verify | PASS · 8 unit test |
| Foundation / A / B | PASS · 39 dòng kiểm tra Foundation, 29 mã A07, 19 mã B09 |
| Storage / Public Favorite enabled | PASS · 3 mã F09, 5 mã F10A |
| Shared Media | PASS · 5 dòng kiểm tra ở lượt outside, 2 ở lượt webroot. Cả hai chạy lại Foundation. |
| C01–C06 | PASS · 9 mã. Bao gồm quyền và CSRF, khóa/mở, moderation, xóa tin, hai danh mục, thống kê đối chiếu SQL và các ca cạnh tranh. |
| FAIL / SKIP | 0 FAIL, 0 SKIP trong các lượt trên. |
| NOT TESTED | Eclipse/WTP cho bản Admin, kiểm thử trình duyệt và responsive cho TASK-012B, Clean Delivery Test trên máy khác, thử tải cạnh tranh kéo dài và ngắt kết nối trong lúc COMMIT. |

Ở lượt chạy trước lượt cuối, hai instance Shared Media dùng bước sửa chỉ mục quyền Aria sẵn có trong harness. Lượt cuối hoàn thành cả hai chế độ mà không cần bước sửa. Các cảnh báo UNIQUE, FK, CHECK và lỗi ghi ảnh có kiểm soát là phản hồi của các ca kiểm thử ràng buộc hoặc rollback. Bằng chứng lưu các dòng kết quả của lượt cuối. [Build](build.txt) · [Runtime](runtime.txt) · [Bàn giao TASK-012B](../../docs/TEAM_HANDOVER.md#module-c--task-012b)
