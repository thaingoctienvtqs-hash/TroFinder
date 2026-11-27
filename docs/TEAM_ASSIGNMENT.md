# Phân công và WBS TroFinder

A là trưởng nhóm, chịu trách nhiệm review thiết kế, quản lý repository, tích hợp, đóng gói và đại diện nộp bài. B và C là đầu mối module tương ứng. Mỗi người bàn giao Servlet, BO, DAO, JSP, test, báo cáo và phần bảo vệ của module mình.

| ID | Chủ | Deliverable | SP |
|---|---|---|---:|
| A1 | A | Maven, Tomcat, DBUtil và config | 5 |
| A2 | A | Schema, seed, script kiểm thử tái lập | 5 |
| A3 | A | Đăng ký, đăng nhập, đăng xuất, PBKDF2, session | 8 |
| A4 | A | Filter encoding, xác thực/quyền/trạng thái và CSRF | 5 |
| A5 | A | JSP layout, CSS nền | 5 |
| A6 | A | Tìm kiếm, lọc, sắp xếp và phân trang | 13 |
| A7 | A | Trang chủ, danh sách và card | 5 |
| A8 | A | Chi tiết phòng, che số điện thoại với Guest | 5 |
| A9 | A | Tích hợp, GitHub, WAR và thử deploy máy khác | 5 |
| A10 | A | Kiểm thử, báo cáo A | 4 |
| B1 | B | Hồ sơ và đổi mật khẩu | 5 |
| B2 | B | Đăng tin, validate form, gán tiện nghi | 8 |
| B3 | B | Sửa/xóa theo ownership và trả tin về PENDING | 8 |
| B4 | B | Danh sách tin của mình, trạng thái và availability | 5 |
| B5 | B | Upload, kiểm tra và phục vụ ảnh | 10 |
| B6 | B | Yêu thích, AJAX nếu đủ thời gian | 5 |
| B7 | B | Kiểm thử, báo cáo B | 4 |
| C1 | C | Admin layout và dashboard, Chart.js nếu áp dụng | 8 |
| C2 | C | Tìm, khóa và mở khóa người dùng | 8 |
| C3 | C | Duyệt, từ chối có lý do, xóa tin | 10 |
| C4 | C | CRUD khu vực, chặn xóa khi đang dùng | 5 |
| C5 | C | CRUD tiện nghi | 3 |
| C6 | C | Thống kê GROUP BY | 5 |
| C7 | C | Kiểm thử, báo cáo C | 6 |

**150 SP dự kiến** · A 60 (40%), B 45 (30%), C 45 (30%). SP ước lượng độ phức tạp. Đóng góp thực tế được xác định từ deliverable, review và bằng chứng test.

## Nhánh và bàn giao

| Nhánh dự kiến | Mục đích |
|---|---|
| `main` | Bản ổn định đã review |
| `develop` | Tích hợp và kiểm thử |
| `feature/core-search` | A |
| `feature/user-room` | B |
| `feature/admin` | C |

PR ghi phạm vi, người review, phần có AI hỗ trợ và cách kiểm thử. C có thể phát triển danh sách quản trị từ seed. Nhóm review quy tắc ảnh, revision và xóa tin trong [MODULE_CONTRACTS.md](MODULE_CONTRACTS.md) trước khi kết nối các nghiệp vụ dùng chung. Tiêu chí bàn giao gồm clone, build, deploy, chạy auth và xác nhận package hoặc route thuộc từng owner.
