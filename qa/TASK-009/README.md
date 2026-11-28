# TASK-009 · Kiểm thử Module B

Kết quả kiểm thử lại sau khi tập trung kiểm tra kho ảnh ở TASK-009-F nằm trong hồ sơ riêng. [Regression TASK-009-F](../TASK-009-F/README.md)

Baseline `c5b5fc59db070ef8d7e17b3f1a8dfb993d01001e`. Chạy ngày 2026-11-28 (UTC+07:00), trên Java 17, Maven 3.9.16, MariaDB 10.4.32 và Tomcat 10.1.61.

```powershell
$tomcatHome = Read-Host 'Thư mục Tomcat 10.1.61'
$mariaDbBin = Read-Host 'Thư mục bin của MariaDB có mysql_install_db.exe'
mvn -B -ntp clean verify
powershell.exe -NoProfile -ExecutionPolicy Bypass -File scripts/Verify-Foundation.ps1 -TomcatHome $tomcatHome -MariaDbBin $mariaDbBin -ModuleB
```

Harness dùng MariaDB 13306, Tomcat 18081 và kho ảnh mới trên loopback, chạy Foundation và Module A trước Module B. Ảnh JPEG/PNG tổng hợp được Java tạo lúc chạy. Fixture rollback chỉ chạy trên instance thử nghiệm. Harness có bước sửa Aria của bảng quyền riêng trong datadir thử nghiệm và dừng các tiến trình nó tạo. [Java harness](ModuleBCheck.java) · [Fixture rollback](fault-fixture.sql)

| Lần chạy đạt | PASS | FAIL | SKIP |
|---|---:|---:|---:|
| Maven shared `71befb2` | 8 | 0 | 0 |
| Maven nhánh Module B | 8 | 0 | 0 |
| Foundation, gồm phép kiểm của script | 39 (38 mã riêng) | 0 | 0 |
| Module A | 29 | 0 | 0 |
| Module B | 19 | 0 | 0 |

- **Multipart**. Form tạo và sửa gửi được 5 JPEG/PNG và tất cả tiện nghi. Form sửa có 23 part. Connector giữ mặc định `maxPartCount=50`. Đã kiểm size từng part, tổng request trên 26 MiB, số ảnh, pixel, nội dung lỗi, token sai/thiếu/trùng/dạng file/query/header và file tạm được dọn.
- **Transaction**. Hai yêu cầu edit đồng thời dùng cùng revision nhận một `303` và một `409`. Cơ chế revision cũng được kiểm với thao tác ảnh. Fixture cố ý làm insert metadata ảnh thứ hai thất bại sau khi ảnh đầu đã chuyển vào kho. DB rollback và xóa được ảnh vừa chuyển cùng phần staging. Xóa tin kiểm qua HTTP owner và API Admin, kiểm CASCADE và file sau commit.
- **Media/Favorite**. Kiểm quyền Guest, owner, User khác, Admin, LOCKED, tin `RENTED`, file thiếu và Content-Type. Đã thử sao chép và mở một ảnh từ root khác bằng cùng basename. Favorite truy vấn một lần cho một hoặc ba ID theo `Com_select`. Kiểm dòng tin ẩn và đích PRG qua HTTP. [Log đã lọc](runtime.txt)

Lần build trung gian có lỗi API khi gọi phương thức giải mã text trên `Part`. Đã chuyển sang đọc stream theo UTF-8. Lần runtime đầu dừng ở B09-07 vì header ảnh có tham số charset từ filter UTF-8. Đã gỡ charset cho phản hồi nhị phân và chạy lại.

**NOT TESTED**. Mất kết nối đúng lúc COMMIT, lần chuyển cả DB + album sang máy khác, demo 30 tin, Eclipse/WTP, UI TASK-010 và Clean Delivery Test. Mã giữ file đã chuyển khi COMMIT chưa rõ kết quả để nhóm đối chiếu theo contract. Fixture chỉ chứng minh một trường hợp rollback đã xác nhận. [Quy tắc kho ảnh](../../docs/MODULE_CONTRACTS.md#ảnh--implemented-b) · [Bàn giao demo](../../docs/TEAM_HANDOVER.md#bàn-giao-kho-ảnh-và-chuẩn-bị-demo)
