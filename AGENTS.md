# Quy tắc cộng tác TroFinder

Đọc README.md, PROJECT_TREE.md và docs/MODULE_CONTRACTS.md trước khi sửa. Project chỉ dùng JSP–Servlet MVC. Servlet là Controller, JSP là View, Bean + BO + DAO là Model. Giữ BO cho nghiệp vụ và DAO cho JDBC. Ưu tiên sửa gọn, tái sử dụng mã đang chạy và tránh thêm tầng hoặc framework trùng trách nhiệm.

| Vai trò | Trách nhiệm |
|---|---|
| A · trưởng nhóm | Foundation, schema, contract, auth, tìm kiếm, giao diện chung, Git và tích hợp |
| B | Hồ sơ, đăng/sửa/xóa tin, ảnh, trạng thái cho thuê, yêu thích |
| C | Admin, người dùng, duyệt tin, khu vực, tiện nghi, thống kê |
| ChatGPT | Giám sát, phản biện, QA và review kết quả |
| Claude | Thiết kế, kiến trúc, review độc lập |
| Codex | Java Servlet/BO/DAO/Bean, SQL/JDBC và backend QA. JSP kỹ thuật chỉ khi nhiệm vụ cho phép. |
| Antigravity | JSP View, HTML/CSS/JS, UI/UX và responsive. |

- Mỗi thành viên sở hữu module end-to-end và giữ ranh giới file của module. Trao đổi trước khi hai công cụ có thể sửa cùng file.
- A quản lý file dùng chung. Thay schema, routes, Bean, auth hoặc hợp đồng module qua PR `contract-change` để A/B/C review. Cập nhật README và PROJECT_TREE nếu hành vi hoặc cấu trúc thay đổi, và ghi đúng trạng thái trong contract.
- Dùng database và file test của TroFinder, giữ credentials ngoài Git. Dùng fixture rõ ràng và chạy nghiệp vụ trên dữ liệu thật của instance test. Bảo toàn mã đang chạy, chỉ viết lại khi có lý do kỹ thuật.
- Chạy kiểm thử cho phần bị ảnh hưởng, lưu bằng chứng đã lọc dữ liệu nhạy cảm. Ghi PASS khi đã chạy và đạt. Giữ nguyên trạng thái FAIL, NOT TESTED hoặc BLOCKED nếu chưa có bằng chứng đạt.
- Dùng PR có review trước khi tích hợp. Thành viên phụ trách phải hiểu mọi thay đổi trong module và tự chạy được test đã ghi.
- Khi thay JSP, giữ HTTP status, redirect, POST action, tên field, input CSRF và marker HTML trong contract. Có thể đổi copy, bố cục và CSS. Chạy lại regression Foundation sau khi cập nhật View.
- Module C phát triển dashboard trong `controller.admin.DashboardServlet` hiện có và dùng API đọc `model.bo.catalog.CatalogBO` chung. A giữ package catalog đọc và các Bean. B sở hữu BO xóa tin dùng chung cho B/C.
- Antigravity đọc [bàn giao UI](docs/TEAM_HANDOVER.md#bàn-giao-ui-cho-antigravity) sau khi ChatGPT phân công.
