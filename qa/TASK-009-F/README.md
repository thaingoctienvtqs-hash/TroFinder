# TASK-009-F · Media và kho ảnh

## Kiểm thử độc lập PR #4

Từ nhánh `feature/user-room-shared`, build một WAR riêng. Chạy hai chế độ smoke bằng cùng WAR.

```powershell
$tomcatHome = Read-Host 'Thư mục Tomcat 10.1.61'
$mariaDbBin = Read-Host 'Thư mục bin của MariaDB'
mvn -B -ntp clean verify
powershell.exe -NoProfile -ExecutionPolicy Bypass -File scripts/Verify-Foundation.ps1 -TomcatHome $tomcatHome -MariaDbBin $mariaDbBin -SharedMedia outside
powershell.exe -NoProfile -ExecutionPolicy Bypass -File scripts/Verify-Foundation.ps1 -TomcatHome $tomcatHome -MariaDbBin $mariaDbBin -SharedMedia webroot
```

WAR được đối chiếu có `MediaDeployment.class` và không có `MyRoomServlet.class` của PR #5. Smoke dùng Tomcat 10.1.61 và MariaDB 10.4.32 riêng, mở rộng WAR vào một `appBase` tùy chỉnh. Fixture JPEG/PNG được tạo tại runtime, seed chính giữ nguyên. Chế độ `webroot` kiểm webroot triển khai thật khác với thư mục `webapps` mặc định. [Log đã lọc](shared.txt)

## Cấu hình và hành vi khi cấu hình sai

Môi trường servlet tự lấy webroot từ Tomcat khi khởi tạo. JVM độc lập gọi API BO có ảnh phải chỉ rõ `-Dtrofinder.web.root` là thư mục webroot thật, hoặc thư mục chứa WAR khi triển khai dạng nén. `TROFINDER_MEDIA_ROOT` hoặc `-Dtrofinder.media.root` vẫn trỏ tới thư mục ảnh tuyệt đối, tồn tại và tách khỏi thư mục deploy. [Mẫu cấu hình](../../config/media.properties.example) · [ServletContext.getRealPath](https://tomcat.apache.org/tomcat-10.1-doc/servletapi/jakarta/servlet/ServletContext.html#getRealPath(java.lang.String))

Cả đường dẫn cấu hình và đường dẫn thật được đối chiếu với webroot, `webapps` và `wtpwebapps`. Media trả 404 khi kho không dùng được. Xóa tin đã commit giữ kết quả DB và bỏ qua dọn filesystem tại root sai. Kho ảnh phải do tiến trình ứng dụng quản lý quyền ghi. Kiểm thử triển khai thực hiện trên Tomcat độc lập, với bố cục WTP được mô phỏng riêng ở nhánh B.

## Kiểm thử lại PR #5

```powershell
mvn -B -ntp clean verify
powershell.exe -NoProfile -ExecutionPolicy Bypass -File scripts/Verify-Foundation.ps1 -TomcatHome $tomcatHome -MariaDbBin $mariaDbBin -ModuleB
```

Harness chạy lại toàn bộ assertion Foundation, A và B. `StorageRootCheck.java` gọi trực tiếp `MyRoomBO.create` với ảnh PNG, xác nhận lưu và xóa ở kho hợp lệ, từ chối root trùng webroot, thư mục con, thư mục cha, bố cục WTP mô phỏng và cấu hình JVM thiếu webroot. Hai luồng xóa tin và xóa ảnh vẫn commit DB, còn file đánh dấu trong webroot giữ nguyên. [Log Module B đã lọc](module-b.txt)

**NOT TESTED** · Eclipse/WTP GUI, deploy WAR nén và tình huống kết nối mất đúng lúc COMMIT. Rollback sau lỗi metadata đã xác nhận tiếp tục được kiểm qua B09-19. Các lần thử gặp lỗi khởi động, ghi Aria hoặc mất kết nối ở datadir MariaDB dùng một lần được chạy lại trên datadir mới.
