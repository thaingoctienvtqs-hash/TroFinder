# TASK-001-F · Bằng chứng regression và bàn giao

Đợt này xử lý bảy finding từ independent review V01. Gói V02 đang chờ ChatGPT review.

| Finding | Kết quả | Điểm kiểm tra |
|---|---|---|
| F01 · route | Mapping Admin thuộc C. `DashboardServlet` là handler duy nhất cho `/admin/dashboard`. C viết tiếp trong chính Servlet đó. | F01-01, AZ-01/02/03, RT-04 |
| F02 · multipart CSRF | Foundation giữ mặc định từ chối multipart. Contract PLANNED định nghĩa allowlist POST, một token text từ body, giới hạn file/request và vòng đời file tạm. | F02-01 và SEC-02 kiểm hành vi hiện tại |
| F03 · tiện nghi | FK từ bảng nối tới tiện nghi dùng RESTRICT. Migration một lần thay FK gốc, seed giữ nguyên. | F03-01 và F03-02 trên MariaDB |
| F04 · session | Giữ cách đọc trạng thái ở request. Phiên đã gặp LOCKED bị hủy. Khóa và mở giữa hai lần đọc không hủy phiên. | AZ-04/05 và F04-01 |
| F05 · tích hợp | Sáu kiểu Bean/phân trang và API catalog đọc dùng chung. A giữ API đọc, C phát triển ghi. Media, xóa file, Favorite và revision có contract PLANNED. | F05-01 và hai unit test mới |
| F06 · bàn giao | Đã build và chạy lại suite từ một thư mục có khoảng trắng. Maven/Tomcat nằm ngoài bản sao project. Hướng dẫn GUI có trong tài liệu bàn giao. | F06-01. Eclipse WTP và XAMPP Control Panel là NOT TESTED. |
| F07 · JSP | Hành vi được kiểm bằng status, redirect, form action, field, token, marker và kiểm tra escape. Suite vẫn đạt trên bản sao đã thay copy và thứ tự thuộc tính form. | F07-01, F07-02 và các ca baseline liên quan |

## Kết quả và giới hạn

- [build.txt](build.txt) ghi `mvn -o -B -ntp clean verify`. PASS 4 unit test baseline và 2 unit test bổ sung của `SharedBeansTest`. Cache công cụ đã có.
- [runtime.txt](runtime.txt) ghi `Verify-Foundation.ps1`. PASS đúng 30 mã baseline và 7 mã bổ sung trên MariaDB 10.4.32 và Tomcat 10.1.61 qua CLI. Baseline AZ-01 chạy cho hai route. TEST-GUARD là kiểm tra endpoint, không tính vào số mã. Cổng QA là 13306 và 18081 trên loopback.
- [portability.txt](portability.txt) ghi lượt build và lượt chạy đạt từ root khác có khoảng trắng, dùng cùng JDK/Maven và binary XAMPP/Tomcat trên máy. Đây là F06-01, tách khỏi 7 mã harness.
- [ui-compatibility.txt](ui-compatibility.txt) ghi build và suite PASS sau khi thay copy và thứ tự thuộc tính form trên bản sao dùng cho QA. Đây là F07-02, tách khỏi 7 mã harness.
- Lần QA đầu gặp hai vấn đề khác nhau. MariaDB trên Windows đôi lúc từ chối handshake hoặc báo lỗi checksum Aria của bảng quyền trong datadir mới. Harness hiện đợi lệnh SQL thành công, tách thư mục tạm và kiểm tra bảng quyền chỉ trong instance dùng một lần. Lần chạy ở đường dẫn khác thành công ở lượt thử lại với datadir mới. Bộ đọc HTML ban đầu giữ thuộc tính biến đổi giữa callback. Sau khi sao chép thuộc tính, các assertion HTTP đạt.
- Eclipse/WTP và XAMPP Control Panel chưa được chạy. MariaDB thật từ XAMPP và Tomcat độc lập đã được kiểm thử. Không có kết quả triển khai trên máy một thành viên khác hoặc kết quả tích hợp UI cuối.

## Quyết định nhóm cần duyệt

- A/B xác nhận cách parse multipart, giới hạn từng file và toàn request, cách dọn phần tạm và mã lỗi trước khi bật hai route upload.
- A/B/C duyệt quyền preview media, một BO xóa tin dùng chung, dọn file sau commit và retry, quy tắc Favorite với tin ẩn, xử lý revision cũ và HTTP 400/403/404/409. C xác nhận xóa danh mục đang dùng trả 409.
- A/C xác nhận semantics khóa theo request và ownership dashboard/catalog. A/Antigravity giữ HTML contract trong các View tiếp theo.
- Route và nghiệp vụ Search, Upload, Media, Favorite, Room CRUD, dashboard nghiệp vụ và moderation ở trạng thái PLANNED.

[Cách bàn giao Eclipse + XAMPP](../../docs/TEAM_HANDOVER.md) · [Module Contracts](../../docs/MODULE_CONTRACTS.md) · [Test Plan](../../docs/TEST_PLAN.md)
