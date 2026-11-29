# TASK-013 · Tích hợp và ổn định

Baseline `f7e9e07bf3d9085a8cb3445381604745372e0c30`. Bộ kiểm thử dùng JDK 17, Maven 3.9.16, Tomcat 10.1.61, MariaDB 10.4.32 và Node 24. WAR dùng schema/seed gốc; harness nạp thêm fixture QA của TASK-012A và ảnh tổng hợp. Runner tạo tài khoản/tin kiểm thử qua HTTP và thêm dữ liệu phân trang vào database dùng một lần. Hai harness dùng loopback tại 13306/18081 và 13307/18082. Browser QA còn dùng CDP 19222. Chạy tuần tự để các lượt dùng chung cổng có thể dọn sạch trước lượt sau.

## Chạy lại

```powershell
$tomcat = Read-Host 'Thư mục Tomcat 10.1.61'
$maria = Read-Host 'Thư mục MariaDB bin có mysql_install_db.exe'
mvn -B -ntp clean verify
if ($LASTEXITCODE -ne 0) { throw 'Build failed' }
$paths = @('src/main/webapp/assets/js', 'qa/TASK-010B/browser', 'qa/TASK-012B/browser', 'qa/TASK-013')
Get-ChildItem $paths -File | Where-Object Extension -in '.js','.mjs' | ForEach-Object {
    node --check $_.FullName
    if ($LASTEXITCODE -ne 0) { throw 'Node syntax check failed' }
}
$foundation = '.\scripts\Verify-Foundation.ps1'
$admin = '.\qa\TASK-012B\browser\run-browser-qa.ps1'
powershell.exe -NoProfile -ExecutionPolicy Bypass -File $foundation -TomcatHome $tomcat -MariaDbBin $maria -ModuleB -PublicFavorite enabled -ModuleC
powershell.exe -NoProfile -ExecutionPolicy Bypass -File $foundation -TomcatHome $tomcat -MariaDbBin $maria -SharedMedia outside
powershell.exe -NoProfile -ExecutionPolicy Bypass -File $foundation -TomcatHome $tomcat -MariaDbBin $maria -SharedMedia webroot
powershell.exe -NoProfile -ExecutionPolicy Bypass -File '.\qa\TASK-010B\browser\run-browser-qa.ps1' -TomcatHome $tomcat -MariaDbBin $maria -SeedFixture007
powershell.exe -NoProfile -ExecutionPolicy Bypass -File $admin -TomcatHome $tomcat -MariaDbBin $maria
powershell.exe -NoProfile -ExecutionPolicy Bypass -File $admin -TomcatHome $tomcat -MariaDbBin $maria -Suite integration
```

Để đối chiếu trước sửa, build WAR riêng tại baseline rồi gọi harness Admin với `-Suite before-fixes -WarPath <WAR-baseline>`. Mode này xác nhận hai biểu hiện lỗi trên baseline. Browser QA có thể nhận `-ChromePath` khi không tìm thấy Chrome/Edge ở vị trí cài mặc định. [Bằng chứng build](build.txt) · [Bằng chứng runtime](runtime.txt)

## F02 và F03

- **F02.** Trước sửa, Tomcat trả HTTP 409 mặc định vì `web.xml` thiếu mapping. Mapping mới giữ 409 khi gọi `sendError`, hiển thị nội dung tiếng Việt và liên kết GET quay lại danh sách User/Admin. Điều hướng từ trang lỗi chỉ dùng liên kết, không phát lại POST. Catalog vẫn dùng 409 kèm lỗi inline.
- **F03.** Trước sửa, Servlet ép tab PENDING trang 1 và bỏ lý do vừa nhập. Hai trường `listStatus,listPage` giữ ngữ cảnh. Servlet chỉ đưa lại tối đa 500 Unicode code point đã nhập, JSP escape dữ liệu và mở form gốc với lỗi cạnh textarea. Mã 400 vẫn áp dụng khi lý do sai và revision cùng trạng thái còn hợp lệ. BO kiểm trạng thái/revision trong transaction trước validation, và đối chiếu lại trên snapshot dựng trang lỗi. Nếu trang bị dịch bởi tin khác, form lỗi vẫn hiển thị ở đầu trang đang thao tác.

## Kết quả kiểm thử

| Kiểm thử | Kết quả |
|---|---|
| Maven clean verify | PASS · 8 unit test |
| Node syntax | PASS · 9 tệp JS/MJS |
| Foundation / A / B / Storage / Public Favorite / C | PASS · 104 dòng (39 + 29 + 19 + 3 + 5 + 9), gồm trang lỗi 403, 404 và 500. |
| Shared Media | PASS · outside 44 dòng, webroot 41 dòng, gồm regression Foundation. |
| Browser QA TASK-010B | PASS · bộ kiểm thử User và công khai hoàn tất, Tomcat không ghi lỗi JSP ngoài dự kiến. |
| Browser QA TASK-012B | PASS · 8 dòng, gồm F02 và form từ chối No-JS. |
| Tích hợp | PASS · E01–E09 và 4 dòng bổ sung cho F02/F03 và Tomcat. E01 xác nhận cả trang lỗi 405. |
| FAIL / SKIP | 0 FAIL, 0 SKIP trong lượt cuối. |
| NOT TESTED | Eclipse/WTP của bản tích hợp, deploy với `unpackWARs=false`, Clean Delivery Test trên máy sạch và ngắt kết nối đúng lúc COMMIT. |

| Ca | Phạm vi đã kiểm |
|---|---|
| E01 | Đăng ký, cập nhật hồ sơ, đổi mật khẩu, logout, xoay session và chặn Guest/User vào Admin. |
| E02 | Tạo tin PENDING với 3 ảnh, preview Admin, duyệt, công khai Home/Search/Detail và đọc ảnh thật. |
| E03 | Gộp lọc, sắp xếp, phân trang, kết quả rỗng, số liên hệ theo role và Favorite qua CSRF/303. |
| E04 | Sửa tin về PENDING, stale 409 cho User/Admin, từ chối sai 400 và tiếp tục sửa/duyệt phiên bản mới. |
| E05 | RENTED bị ẩn ở Search mặc định, có mặt với `includeRented`, chuyển lại AVAILABLE. |
| E06 | Khóa/mở owner tác động Search/Detail/Media/Favorite, phiên cũ bị hủy và không khóa được ADMIN. |
| E07 | Tạo/sửa hai danh mục, phản ánh tại A/B, trùng tên và FK RESTRICT trả 409. |
| E08 | User/Admin xóa hai tin, dọn ảnh sau commit, CASCADE và giữ tệp không liên quan. |
| E09 | Đối chiếu bảy KPI, hai biểu đồ và hàng đợi với SQL độc lập sau các lần thay đổi dữ liệu. |

## Audit bàn giao

| Hạng mục | Kết quả |
|---|---|
| Maven, Java 17, WAR | Build JDK 17 thành công. WAR có MariaDB Connector/J, JSTL và EL. Servlet API có scope provided, JUnit có scope test. Kiểm entry WAR không thấy cấu hình DB thật, fixture, runtime hoặc metadata Eclipse. |
| Tomcat 10.1 và MariaDB | Chạy thật với WAR bung tự động, schema/seed được import vào instance mới. Full regression cũng kiểm đường nâng cấp FK từ schema cũ. |
| Eclipse/WTP | Đã rà hướng dẫn Existing Maven Projects, JDK 17, context `trofinder`, biến môi trường cho DB và kho ảnh. Chạy UI Eclipse/WTP của bản tích hợp là NOT TESTED. |
| DB config và media | Repo giữ file mẫu, DB thực nằm ngoài Git. Cấu hình kho ảnh dùng đường dẫn local của mỗi máy, bên ngoài webroot/webapps/wtpwebapps. Hai mode Shared Media và Storage đối chiếu cách xử lý root hợp lệ/sai. |
| Bảo mật | Rà filter, luồng ghi POST/CSRF, ownership, SQL bind, escaping, validation upload, quyền Media, session/revision, commit và cleanup. Đối chiếu với các assertion runtime của A/B/C và E01–E09. |

Clean Delivery Test trên máy sạch vẫn bắt buộc trước khi nộp. Một số datadir QA gặp lỗi khởi động, chỉ mục Aria hoặc treo khi nhập SQL. Harness Admin giới hạn thời gian nhập và dọn tiến trình của chính nó. Các lượt chạy lại dùng instance mới. Lệnh tổng hợp lần đầu của Browser QA User gặp lỗi phân tích tham số của Windows PowerShell. Lệnh trực tiếp chạy thành công. Runner tích hợp chuẩn hóa xuống dòng CRLF từ MariaDB CLI để đối chiếu đúng danh sách. Sự cố Aria của máy trưởng nhóm là ghi chú môi trường trong TASK-002. [Hướng dẫn bàn giao](../../docs/TEAM_HANDOVER.md#thiết-lập-local) · [Clean Delivery Test](../../docs/TEST_PLAN.md#clean-delivery-test)
