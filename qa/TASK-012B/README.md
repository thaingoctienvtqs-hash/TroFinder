# TASK-012B & TASK-012B-F · Giao diện quản trị thương mại (Module C Admin UI)

Baseline `6e737c83d0118005ea364630bc2ade0bffd01d7d` (`develop`, PR #1–#9 đã tích hợp). Phạm vi gồm `WEB-INF/views/admin/`, `admin-sidebar.jsp`, nạp có điều kiện trong `head.jsp`, `assets/css/admin-workspace.css`, `assets/js/admin-workspace.js`, tài liệu và bộ Browser QA tái lập được tại `qa/TASK-012B/browser/`.

## Chạy lại kiểm thử trên môi trường cô lập

```powershell
# 1. Kiểm tra cú pháp JS và build WAR
node --check src/main/webapp/assets/js/common.js
node --check src/main/webapp/assets/js/public.js
node --check src/main/webapp/assets/js/user-workspace.js
node --check src/main/webapp/assets/js/admin-workspace.js
mvn -B -ntp clean verify

# 2. Regression Foundation, Module A, B, Public Favorite enabled, Storage, Shared Media và Module C
$qa = '.\scripts\Verify-Foundation.ps1'
powershell.exe -NoProfile -ExecutionPolicy Bypass -File $qa -TomcatHome <TomcatHome> -MariaDbBin <MariaDbBin> -ModuleB -PublicFavorite enabled -ModuleC
powershell.exe -NoProfile -ExecutionPolicy Bypass -File $qa -TomcatHome <TomcatHome> -MariaDbBin <MariaDbBin> -SharedMedia outside
powershell.exe -NoProfile -ExecutionPolicy Bypass -File $qa -TomcatHome <TomcatHome> -MariaDbBin <MariaDbBin> -SharedMedia webroot

# 3. Admin Browser E2E, Responsive, Accessibility & No-JS (Tomcat 18082 / MariaDB 13307 / CDP 19222 cô lập)
powershell.exe -NoProfile -ExecutionPolicy Bypass -File .\qa\TASK-012B\browser\run-browser-qa.ps1 -TomcatHome <TomcatHome> -MariaDbBin <MariaDbBin> -OutDir .\qa\TASK-012B\screenshots
```

## Kết quả ghi nhận sau chỉnh sửa cuối cùng (TASK-012B-F)

| Phạm vi | Kết quả | Chi tiết |
|---|---|---|
| JS syntax (`node --check`) | PASS | 4 tệp JS (`common.js`, `public.js`, `user-workspace.js`, `admin-workspace.js`) |
| Maven `clean verify` | PASS | 8 unit test (`0` failures, `0` errors, `0` skipped), đóng gói `trofinder.war` ([build.txt](build.txt)) |
| Regression (`-ModuleB -PublicFavorite enabled -ModuleC`) | PASS | 104 dòng `PASS` (39 Foundation, 29 `A07`, 5 `F10A`, 19 `B09`, 3 `F09`, 9 `C01–C06`) |
| Shared Media (`outside` & `webroot`) | PASS | 44 dòng `PASS` (`outside`) + 41 dòng `PASS` (`webroot`) |
| Admin Browser E2E (`E2E-C01..E2E-C07`) | PASS | 8 dòng `PASS`: Dashboard KPIs & biểu đồ 0-fill, phân quyền & khóa/mở User (kèm câu cảnh báo F04), duyệt/từ chối `400`/stale `409`/xóa Room, Lightbox F01 tách khỏi vùng `inert` (click chuột & `Tab`/`Shift+Tab`/`Escape`/backdrop thật trên desktop/mobile và album 1/nhiều ảnh), gallery Module A không bị ảnh hưởng, đồng bộ Public/User, Catalog CRUD & duplicate/`RESTRICT 409`, responsive `360..1440px`, chế độ No-JS ([runtime.txt](runtime.txt)) |
| FAIL / SKIP | 0 FAIL, 0 SKIP | Tổng cộng 197 dòng `PASS` trong [runtime.txt](runtime.txt) |
| NOT TESTED | Chưa kiểm tra trong lượt này | Kiểm thử Eclipse/WTP sau thay đổi UI Admin, Clean Delivery Test trên máy khác, TASK-011 dataset 120 ảnh demo (DEFERRED) |

## Ghi nhận kỹ thuật chuyển giao (DEFERRED — ngoài phạm vi Frontend)

Hai điểm dưới đây thuộc cấu hình dùng chung và Servlet backend, **chưa xử lý (DEFERRED)** trong TASK-012B / TASK-012B-F để Codex xử lý ở mốc tích hợp tiếp theo:

1. **F02 — `web.xml` chưa ánh xạ HTTP `409`:** `WEB-INF/views/error/status.jsp` đã có thông báo tiếng Việt cho mã `409`, nhưng `src/main/webapp/WEB-INF/web.xml` hiện chỉ khai báo `<error-page>` cho `403`, `404`, `405` và `500`. Khi `AdminRoomServlet` gọi `response.sendError(409)` lúc `contentRevision` cũ, trình duyệt nhận trang `409` mặc định của Tomcat thay vì `status.jsp`.
2. **F03 — `AdminRoomServlet` chưa giữ nội dung và vị trí form từ chối sau validation error (`400`):** Khi `/admin/rooms/reject` lỗi validation `reason` (`400`), `AdminRoomServlet` render lại trang `PENDING` trang 1 với `fieldErrors` tổng quát ở đầu trang, chưa bảo toàn nội dung lý do đã nhập và đúng card tin đang thao tác.

## Ảnh chụp BEFORE / AFTER (`screenshots/`)

- **BEFORE (baseline kỹ thuật trước chỉnh sửa):** `before-dashboard-desktop.png`, `before-users-desktop.png`, `before-rooms-desktop.png`, `before-rooms-preview-desktop.png`, `before-catalog-areas-desktop.png`, `before-catalog-amenities-desktop.png`.
- **AFTER (giao diện Admin thương mại sau TASK-012B-F):** `after-dashboard-desktop.png`, `after-dashboard-mobile.png`, `after-users-desktop.png`, `after-users-mobile.png`, `after-rooms-desktop.png`, `after-rooms-preview-desktop.png`, `after-rooms-lightbox-desktop.png`, `after-rooms-lightbox-mobile.png`, `after-rooms-reject-desktop.png`, `after-catalog-areas-desktop.png`, `after-catalog-amenities-desktop.png`.
