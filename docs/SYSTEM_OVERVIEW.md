# Kiến trúc và phạm vi TroFinder

## MVC

```mermaid
flowchart LR
    Client[Trình duyệt] --> Filters[Filter mã hóa, phân quyền và CSRF]
    Filters --> Servlet[Servlet Controller]
    Servlet --> BO[BO nghiệp vụ]
    BO --> DAO[DAO JDBC]
    DAO --> DB[(MariaDB)]
    BO --> Store[Kho ảnh local ngoài webroot]
    BO --> Bean[Bean dữ liệu]
    Bean --> Servlet
    Servlet --> JSP[JSP và JSTL]
    JSP --> Client
```

POST thành công dùng HTTP 303 để quay về GET. DAO dùng PreparedStatement. BO điều phối validation và transaction. MediaServlet quyết định quyền đọc ảnh từ metadata và trạng thái DB trước khi đọc file ở kho local.

## Quan hệ dữ liệu

```mermaid
erDiagram
    users ||--o{ rooms : owns
    areas ||--o{ rooms : locates
    rooms ||--o{ room_images : contains
    rooms ||--o{ room_amenities : has
    amenities ||--o{ room_amenities : labels
    users ||--o{ favorites : saves
    rooms ||--o{ favorites : receives
```

`room_amenities` và `favorites` dùng khóa ghép. Xóa tin dọn ảnh và liên kết bằng FK CASCADE, rồi BO dùng chung dọn file sau commit. FK RESTRICT giữ khu vực và tiện nghi còn được tham chiếu.

## Chức năng đã triển khai

| Module | Phân công dự kiến | Chức năng |
|---|---:|---|
| A | 40% | Foundation/schema/contract, đăng ký và đăng nhập, phân quyền, Home, Search, Detail, che số liên hệ phía server, tích hợp công khai Favorite, giao diện chung và tích hợp. |
| B | 30% | Hồ sơ và đổi mật khẩu, quản lý tin của User, JPEG/PNG và album/ảnh bìa, MediaServlet, thay đổi tình trạng thuê, Favorite và BO xóa tin dùng chung. |
| C | 30% | Dashboard với KPI, biểu đồ và hàng đợi, khóa/mở tài khoản, duyệt/từ chối/xóa tin và quản lý khu vực/tiện nghi. |

Luồng chính đi từ đăng tin PENDING, Admin duyệt revision đã xem, đến công khai khi APPROVED và owner ACTIVE. Sửa nội dung tăng revision và trả tin về PENDING. Tình trạng AVAILABLE/RENTED độc lập với kiểm duyệt. Search mặc định lọc AVAILABLE; bộ lọc `includeRented` mở rộng kết quả.

## Giới hạn hiện tại

Ảnh lưu ở một kho filesystem đi cùng database. Bản RC1 dùng seed minh họa với kho ảnh trống. Bộ dữ liệu ảnh trình diễn do trưởng nhóm chuẩn bị riêng. Chức năng hiện có tập trung vào tìm, đăng và quản lý tin phòng trọ. Chat, bản đồ, thanh toán, quảng cáo và VIP nằm ngoài phạm vi bản hiện tại. [Contract](MODULE_CONTRACTS.md) · [Phân công A/B/C](TEAM_ASSIGNMENT.md) · [Kế hoạch kiểm thử](TEST_PLAN.md)
