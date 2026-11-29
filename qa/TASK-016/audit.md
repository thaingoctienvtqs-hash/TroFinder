# Audit cấu trúc và dữ liệu TASK-016

Baseline ứng dụng `c2121d0f99aa352904929d37b8b6bb80e19db67a`. Working tree sạch trước khi tách `feature/delivery-preparation`. Mã MVC, Maven, schema và seed giữ nguyên. Audit local chỉ đọc file cấu hình Eclipse cần xác định đường dẫn, kết nối JDBC read-only chỉ tới schema TroFinder ở loopback, nạp thống kê và so khớp filesystem. Bằng chứng chỉ giữ số tổng hợp.

## Phân loại cấu trúc

| Hạng mục | Vị trí | Bàn giao RC1 |
|---|---|---|
| Ứng dụng, Maven, unit test | `src/`, `pom.xml` | Có. WAR ở `dist/trofinder.war`. |
| SQL và mẫu cấu hình | `database/`, `config/*.example` | Có, dùng schema/seed gốc và cả migration lịch sử. |
| Tài liệu, test runner và fixture | `docs/`, `scripts/`, `qa/` | Có mã kiểm thử, tài liệu và evidence dạng text đã lọc. Ảnh chụp QA lịch sử giữ trên GitHub. |
| Cấu hình DB, kho và workspace đang dùng | `config/db.properties`, `runtime/media/`, Eclipse workspace ngoài checkout | Giữ local. Hai biến môi trường được xác nhận trong launch config Tomcat của workspace. |
| Artifact cũ, sao lưu và công cụ | `runtime/tools/`, `releases/`, thư mục backup bên ngoài checkout, `target/` trung gian | Giữ local. |
| Cache, metadata, Git | Maven cache, Eclipse metadata/.settings, `.git/` | Giữ local. |

## DB và kho ảnh đang dùng

| Mục | Giá trị |
|---|---:|
| Tài khoản | 6 (1 Admin ACTIVE, 4 User ACTIVE, 1 User LOCKED) |
| Tài khoản khớp định danh seed / ngoài seed | 4 / 2 |
| Tin, khu vực, tiện nghi | 8 / 6 / 8 |
| Liên kết tiện nghi, Favorite | 15 / 1 |
| APPROVED + AVAILABLE / APPROVED + RENTED | 5 / 1 |
| REJECTED + AVAILABLE / PENDING | 2 / 0 |
| Metadata ảnh / tệp ảnh tại root | 3 / 3 |
| Ảnh thiếu / tệp mồ côi / tên sai quy ước / sai chữ ký file | 0 / 0 / 0 / 0 |
| Tin có album / album thiếu đánh dấu cover / album trùng sort order | 2 / 2 / 0 |
| Tiêu đề rỗng / mô tả rỗng | 0 / 0 |
| Tin thiếu liên kết tiện nghi / tin chưa có ảnh | 5 / 6 |
| Nhóm tiêu đề trùng | 1 |

Đối chiếu tiêu đề và mô tả đã chuẩn hóa dấu với tên tiện nghi cho thấy 3 tin có tiện nghi liên kết nhưng tên tiện nghi chưa xuất hiện nguyên văn trong nội dung. Đây là kiểm tra nhất quán ở mức dữ liệu, tên trường và từ khóa. Đối chiếu ngữ nghĩa, quyền dùng ảnh, thông tin trong ảnh và việc từng tin đủ tiêu chuẩn trình diễn còn NOT TESTED. Quyết định RC1 dùng seed minh họa và media trống. Giữ DB thật, dữ liệu liên hệ, hash tài khoản cá nhân và kho ảnh local tại chỗ. [Quy trình xuất demo an toàn](../../docs/DEMO_DATA.md)
