# TASK-004 · Báo cáo triển khai và kiểm thử UI Foundation

**Trạng thái:** **ACCEPTED (8.8/10 trong phạm vi Foundation)** theo nghiệm thu `TROFINDER_UI_FOUNDATION_V02_REVIEW.zip` của ChatGPT, đã xác nhận smoke test live trên Eclipse WTP cổng `8082` trong TASK-005 và tích hợp từ `feature/ui-foundation` vào `develop`.
**Nhánh làm việc:** `feature/ui-foundation` tạo từ `develop` tại baseline `foundation-v0.2` (`607e558dcf05c839a136f7602537a4b916e0b0e4`).

---

## 1. Audit frontend trước thay đổi

Trước khi chỉnh sửa, đã kiểm tra toàn bộ 5 JSP gốc, 6 Servlet/Filter liên quan, `web.xml`, `FoundationCheck.java`, `LocalSmoke.java` và giao diện chạy thực tế tại `http://localhost:8082/trofinder/`:

- **Trang hiện có:** `public/home.jsp`, `public/login.jsp`, `public/register.jsp`, `auth/account-check.jsp` (dùng chung cho `/user/account` và `/admin/dashboard`), `error/status.jsp`. Tất cả đều là HTML thô tối giản chưa có CSS/JS, chưa có layout responsive, chưa có navigation/footer dùng chung hoặc nhận diện TroFinder.
- **Ràng buộc hợp đồng phát hiện khi audit:**
  1. **Không tạo guest session (`session="false"`):** `FoundationCheck.java` (`RT-01`) kiểm tra `GET /` không được trả về cookie `JSESSIONID`. Do đó **mọi JSP và mọi fragment `<jsp:include>`** đều phải khai báo `session="false"` và chỉ đọc `requestScope`.
  2. **Một input `csrfToken` ẩn duy nhất trên mỗi trang:** `LocalSmoke.java` (dòng 182) kiểm tra đúng `tokens.size() == 1` trên trang login, register, `/user/account` và `/admin/dashboard`. Vì vậy mỗi trang tài khoản chỉ đặt **duy nhất một** form POST `/logout` (ở topbar).
  3. **Tương thích `ParserDelegator` (Swing HTML parser):** Giữ `<input>`, `<meta>`, `<link>` đúng chuẩn HTML5, giữ nguyên `method="post"`, `action="<c:url .../>"`, tên field và các marker `data-tf-page`, `data-tf-role`, `data-tf-flash`, `data-tf-field-error`, `data-tf-error`, đồng thời escape toàn bộ dữ liệu động bằng `<c:out>`.
  4. **Bảo toàn tuyệt đối backend:** Không sửa Java source, Servlet mapping, Filter, Bean/BO/DAO, SQL, `pom.xml`, `web.xml` hay config server.

---

## 2. Hướng thiết kế và lý do

- **Phong cách:** Modern real estate sáng sủa, sạch sẽ, ưu tiên khả năng đọc tiếng Việt và thao tác rõ ràng cho sinh viên/người thuê nhà tại Đà Nẵng.
- **Bảng màu tham khảo (có điều chỉnh tương phản tiếp cận WCAG AA):**
  - Primary `#2563EB` (`--tf-primary`), Hover `#1D4ED8` (`--tf-primary-hover`), tint `#EFF6FF` (`--tf-primary-soft`).
  - Text chính `#0F172A` (`--tf-text`), phụ `#334155` / `#475569`.
  - Background `#F8FAFC` (`--tf-bg`), Surface `#FFFFFF` (`--tf-surface`), Border `#E2E8F0` (`--tf-border`).
  - Success `#10B981` làm điểm nhấn kết hợp nền `#ECFDF5` và chữ `#065F46` để đạt độ tương phản cao trên badge/alert.
  - Accent `#F59E0B` kết hợp nền `#FFFBEB` và chữ `#92400E` cho tag `ADMIN`/`PLANNED` và điểm nhấn logo.
  - Sidebar Admin dùng nền tối `#0F172A` tách biệt rõ khu vực quản trị với khu vực thành viên nền sáng.
- **Offline-first & Portability:** Không dùng CDN, không tải font ngoài mạng, không dùng React/Node/Tailwind; toàn bộ icon/logo dùng SVG thuần nội bộ hoặc local (`assets/images/favicon.svg`), font hệ thống hỗ trợ đầy đủ dấu tiếng Việt với `line-height` thoáng.
- **JS hỗ trợ tiến bộ (Progressive Enhancement):** `assets/js/common.js` chỉ hỗ trợ menu mobile, drawer sidebar, nút hiện/ẩn mật khẩu (nhãn UTF-8 đọc từ `data-label-show`/`data-label-hide` + mã Unicode escape ASCII-safe) và gợi ý độ dài/khớp mật khẩu trực tiếp mà không chặn hay thay đổi validation phía server.

---

## 3. Danh sách file thêm / sửa

### File thêm mới
- `src/main/webapp/assets/images/favicon.svg`
- `src/main/webapp/assets/css/tokens.css`
- `src/main/webapp/assets/css/common.css`
- `src/main/webapp/assets/css/workspace.css`
- `src/main/webapp/assets/js/common.js`
- `src/main/webapp/WEB-INF/views/layout/head.jsp`
- `src/main/webapp/WEB-INF/views/layout/brand-logo.jsp`
- `src/main/webapp/WEB-INF/views/layout/header.jsp`
- `src/main/webapp/WEB-INF/views/layout/footer.jsp`
- `src/main/webapp/WEB-INF/views/layout/alert.jsp`
- `src/main/webapp/WEB-INF/views/layout/empty-state.jsp`
- `src/main/webapp/WEB-INF/views/layout/user-sidebar.jsp`
- `src/main/webapp/WEB-INF/views/layout/admin-sidebar.jsp`
- `src/main/webapp/WEB-INF/views/layout/workspace-topbar.jsp`
- `src/main/webapp/WEB-INF/views/layout/user-account-shell.jsp`
- `src/main/webapp/WEB-INF/views/layout/admin-dashboard-shell.jsp`
- `qa/TASK-004/` (`README.md`, `build.txt`, `runtime.txt`, `screenshots/*`)

### File chỉnh sửa
- `src/main/webapp/WEB-INF/views/public/home.jsp`
- `src/main/webapp/WEB-INF/views/public/login.jsp`
- `src/main/webapp/WEB-INF/views/public/register.jsp`
- `src/main/webapp/WEB-INF/views/auth/account-check.jsp`
- `src/main/webapp/WEB-INF/views/error/status.jsp`
- `PROJECT_TREE.md`
- `docs/TEAM_HANDOVER.md`

### File giữ nguyên hoàn toàn
- Toàn bộ `src/main/java/**`, `src/test/java/**`, `database/**`, `pom.xml`, `src/main/webapp/WEB-INF/web.xml`, `scripts/**`, `config/**`.

---

## 4. Git diff summary (so với `develop` tại `607e558`)

- 5 file JSP nền hiện có được nâng cấp UI giữ nguyên contract (`+552 / -88` dòng trước bước cập nhật tài liệu).
- 11 JSP layout fragment dưới `WEB-INF/views/layout/`, 3 file CSS (`tokens.css`, `common.css`, `workspace.css`), 1 file JS (`common.js`) và 1 SVG (`favicon.svg`).
- Bằng chứng QA và tài liệu được lưu tại `qa/TASK-004/`, `PROJECT_TREE.md`, `docs/TEAM_HANDOVER.md`.

---

## 5. Screenshot trước / sau và desktop / mobile

Tất cả ảnh chụp đều dùng tài khoản mẫu công khai hoặc tài khoản test tổng hợp `.test`, không lưu mật khẩu hay dữ liệu cá nhân thật:

| Màn hình / Trạng thái | Trước (baseline `8082`) | Sau · Desktop `1440px` | Sau · Mobile `360px` |
|---|---|---|---|
| Trang chủ (Guest) | [before-home.png](screenshots/before-home.png) | [after-home-desktop.png](screenshots/after-home-desktop.png) | [after-home-mobile-360.png](screenshots/after-home-mobile-360.png) |
| Đăng nhập | [before-login.png](screenshots/before-login.png) | [after-login-desktop.png](screenshots/after-login-desktop.png) | — |
| Đăng nhập lỗi / LOCKED (`400`) | — | [after-login-error.png](screenshots/after-login-error.png) | — |
| Đăng nhập flash sau đăng ký | — | [after-login-flash.png](screenshots/after-login-flash.png) | — |
| Đăng ký | [before-register.png](screenshots/before-register.png) | [after-register-desktop.png](screenshots/after-register-desktop.png) | — |
| Khu vực User (`/user/account`) | [before-user-account.png](screenshots/before-user-account.png) | [after-user-desktop.png](screenshots/after-user-desktop.png) | [after-user-mobile-360.png](screenshots/after-user-mobile-360.png) |
| Khu vực Admin (`/admin/dashboard`) | [before-admin-dashboard.png](screenshots/before-admin-dashboard.png) | [after-admin-desktop.png](screenshots/after-admin-desktop.png) | [after-admin-mobile-360.png](screenshots/after-admin-mobile-360.png) |
| Trang lỗi (`404`) | [before-error-404.png](screenshots/before-error-404.png) | [after-error-404.png](screenshots/after-error-404.png) | — |

---

## 6. Kết quả Browser Testing

- **Môi trường kiểm thử trình duyệt:**
  - `http://localhost:8082/trofinder/` (Eclipse WTP): Đã kiểm tra trước sửa đổi để chụp baseline `before-*.png`. Sau khi sửa xong, kiểm tra lại cho thấy Eclipse WTP vẫn giữ bản publish cũ vì Eclipse workspace nằm ngoài checkout và chưa được trưởng nhóm Refresh (`F5`) / Publish (theo quy tắc không tự dừng hoặc can thiệp runtime Eclipse của trưởng nhóm).
  - `http://127.0.0.1:18082/trofinder/` (Tomcat 10.1.61 chạy `target/trofinder.war` sau build cuối cùng, kết nối MariaDB 10.4.32 cô lập cổng `13307` với `schema.sql` + `seed.sql`): Đã chạy kiểm thử toàn bộ 15 hạng mục bằng trình duyệt thật.

| # | Hạng mục kiểm thử | Kết quả | Chi tiết xác minh |
|---|---|---|---|
| 1 | Trang chủ (`/`, `/home`) | PASS | `data-tf-page="home"`, Guest thấy link `/login` & `/register`, User thấy `/user/account`, Admin thấy `/admin/dashboard`; khung tìm kiếm `PLANNED` vô hiệu hóa hợp lệ. |
| 2 | Đăng ký (`/register`) | PASS | Form action `/trofinder/register`, đủ 5 trường theo contract, gửi thành công PRG `303` sang `/login` và hiện flash `data-tf-flash="registered"` đúng 1 lần. |
| 3 | Validation mật khẩu & lỗi field | PASS | Gợi ý JS cập nhật đúng rule `12–128` ký tự / trùng khớp; backend trả `400` kèm `data-tf-field-error="confirmation"` và `data-tf-field-error="email"`, giữ giá trị hợp lệ. |
| 4 | Đăng nhập đúng / sai & toggle mật khẩu | PASS | Nút hiện/ẩn mật khẩu đổi `type` và `aria-label` UTF-8 sạch (`Hiện mật khẩu` ↔ `Ẩn mật khẩu`); đăng nhập hợp lệ chuyển đúng khu vực User/Admin. |
| 5 | Khu vực User (`/user/account`) | PASS | `data-tf-page="account"`, `data-tf-role="USER"`, hiển thị đúng tên/email/SĐT/trạng thái thật từ `loggedUser`, bố cục sẵn sàng cho Module B. |
| 6 | Khu vực Admin (`/admin/dashboard`) | PASS | `data-tf-page="account"`, `data-tf-role="ADMIN"`, hiển thị `"Quản trị viên demo"`, 4 ô thống kê `--` (`StatsBO · PLANNED`), sidebar tối và drawer responsive. |
| 7 | User vào Admin bị từ chối | PASS | User truy cập `/admin/dashboard` nhận HTTP `403`, `data-tf-error="403"` và thông báo thân thiện có link `/home` (Admin vào `/user/account` cũng nhận `403`). |
| 8 | Tài khoản LOCKED | PASS | Đăng nhập `chi@example.test` nhận HTTP `400`, hiển thị thông báo lỗi tiếng Việt rõ ràng trong alert, mật khẩu rỗng sau render lại. |
| 9 | Đăng xuất (`/logout`) | PASS | POST `/logout` từ User và Admin đều chuyển `303` về `/home`, mở lại `/user/account` hoặc `/admin/dashboard` bị redirect `302` về `/login`. |
| 10 | Hợp đồng CSRF | PASS | Mọi form POST có đúng 1 `input[type="hidden"][name="csrfToken"]`; regression `SEC-02` và `F02-01` xác nhận từ chối thiếu/sai/trùng/query token. |
| 11 | Tiếng Việt UTF-8 | PASS | Toàn bộ trang JSP, thông báo lỗi, tên có dấu (`Nguyễn Kiểm Thử UI`, `Quản trị viên demo`) và nhãn toggle JS hiển thị UTF-8 chuẩn không lỗi mã hóa. |
| 12 | Responsive (`360/390/768/1024/1440`) | PASS | Đã sửa tràn fieldset nút tìm kiếm `360px` và thu gọn padding bảng moderation `1024/768/390/360px`; mọi trang kiểm tra đạt `0` tràn ngang (`horizScrollDelta = 0`), mobile menu & drawer đóng mở tốt. |
| 13 | Console errors | PASS | `0` lỗi console trên tất cả màn hình kiểm tra. |
| 14 | CSS / JS / SVG assets | PASS | `tokens.css`, `common.css`, `workspace.css`, `common.js`, `favicon.svg` đều trả HTTP `200`, không có 404. |
| 15 | Không liên kết giả / chức năng giả | PASS | Toàn bộ `<a href>` chỉ trỏ tới route thật (`/home`, `/login`, `/register`, `/user/account`, `/admin/dashboard`); module chưa làm dùng badge `PLANNED` phi liên kết, không số liệu/phòng giả. |

---

## 7. Regression Test (chạy sau lần sửa code cuối cùng)

- **Maven build & unit tests:** `mvn -B -ntp clean verify` -> **PASS** (`Tests run: 6, Failures: 0, Errors: 0, Skipped: 0`; đóng gói `target/trofinder.war` thành công). Log đã lọc: [build.txt](build.txt).
- **Isolated Foundation Regression Suite (`scripts/Verify-Foundation.ps1`):** **PASS toàn bộ 30 mã baseline + 7 mã bổ sung** (`BUILD-02`, `DB-00..05`, `F03-01..02`, `F05-01`, `RT-01..04`, `AZ-01..05`, `SEC-01..04`, `F02-01`, `AU-01..10`, `F01-01`, `F07-01`, `F04-01`) trên MariaDB `13306` và Tomcat `18081`. Log đã lọc: [runtime.txt](runtime.txt).
- **Quét WAR và `src/main/webapp`:** `jar tf` xác nhận đủ 16 JSP + 5 asset; không chứa `localhost`, `8082`, `18082`, đường dẫn tuyệt đối của checkout, `pbkdf2` hay link CDN ngoài.

---

## 8. Các contract đã bảo toàn

- Giữ nguyên URL/method form POST (`/login`, `/register`, `/logout`), tên input (`email`, `password`, `fullName`, `phone`, `confirmation`, `csrfToken`), `session="false"` trên toàn bộ view & fragment.
- Giữ nguyên toàn bộ marker HTML: `data-tf-page="home"`, `data-tf-page="account"`, `data-tf-role="USER|ADMIN"`, `data-tf-error="<status>"`, `data-tf-flash="registered"`, `data-tf-field-error="<field>"`.
- Giữ nguyên escape `<c:out>` cho dữ liệu người dùng và HTTP status code từ backend (`400`, `403`, `404`, `405`, `500`, `302`, `303`).

---

## 9. Vấn đề chưa xử lý / lưu ý môi trường

1. **Eclipse WTP cổng `8082`:** Tại thời điểm TASK-004, Eclipse WTP giữ snapshot trước khi sửa; đến TASK-005, trưởng nhóm đã đồng bộ publish UI Foundation V02 lên cổng `8082` và smoke test live đạt toàn bộ.
2. **Aria privilege index trên `mysql_install_db` Windows:** Ở lần chạy `Verify-Foundation.ps1` đầu tiên sau khi sửa, instance MariaDB dùng một lần gặp lỗi `Errcode: 22` trên `aria_log.00000001` khi chạy `REPAIR TABLE mysql.db` (lỗi đã được ghi nhận trước đó ở `qa/TASK-001-F/README.md`). Lần chạy lại ngay sau đó trên datadir mới đã `PASS` toàn bộ từ đầu tới cuối.

---

## 10. Các module chưa triển khai (PLANNED)

Theo [Module Contracts](../../docs/MODULE_CONTRACTS.md), các chức năng sau vẫn giữ nguyên trạng thái `PLANNED`, không giả lập dữ liệu hay tạo route 404:

- **Module A:** `GET /rooms` (tìm kiếm, lọc, phân trang), `GET /room?id=` (chi tiết phòng).
- **Module B:** `GET /media`, `GET/POST /user/profile`, `/user/rooms*`, `/user/favorites*`.
- **Module C:** Nghiệp vụ thống kê trong `DashboardServlet`, `/admin/users*`, `/admin/rooms*`, `/admin/catalog/*`.

---

## 11. Hướng dẫn tái sử dụng component cho A / B / C

1. **Khởi tạo trang chuẩn (`public` / `auth`):**
   - Đặt `<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" session="false" %>`.
   - Set `pageTitle` (`scope="request"`) và include `/WEB-INF/views/layout/head.jsp`.
   - Dùng `header.jsp` + `<main id="main-content" class="tf-main">` + `footer.jsp`.
2. **Khởi tạo trang khu vực User (Module B) hoặc Admin (Module C):**
   - Dùng khung `<div class="tf-workspace">`, include `user-sidebar.jsp` (cho B) hoặc `admin-sidebar.jsp` (cho C) + `workspace-topbar.jsp` (chỉ có 1 form POST `/logout` trên toàn trang!).
   - Đặt `activeWorkspaceNav` (`scope="request"`) tương ứng mục đang mở; thay thế các thẻ `PLANNED` trong sidebar thành `<a href="<c:url value='...'/>" class="tf-side-item ${requestScope.activeWorkspaceNav == '<slug>' ? 'is-active' : ''}" <c:if test="${requestScope.activeWorkspaceNav == '<slug>'}">aria-current="page"</c:if>>` khi triển khai Servlet thật.
3. **Component CSS tái sử dụng:**
   - Form: `.tf-form`, `.tf-field` (thêm `.tf-field--invalid` khi có `fieldErrors`), `.tf-label`, `.tf-input`, `.tf-select`, `.tf-checkbox`, `.tf-field-error`.
   - Hiển thị danh sách / trạng thái: `.tf-grid--2|3|4`, `.tf-card`, `.tf-room-card` (cho `/rooms` và `/user/favorites`), `.tf-badge--primary|success|accent|danger|neutral`, `.tf-table-wrap` + `.tf-table`, `alert.jsp` và `empty-state.jsp`.
4. **Hợp đồng bảo mật:** Mọi giá trị động render qua `<c:out>`; mọi `<form method="post">` cần đúng 1 `<input type="hidden" name="csrfToken" value="<c:out value='${requestScope.csrfToken}'/>">`.

---

## 12. Khắc phục finding sau independent review (TASK-004-F)

Dựa trên review `TROFINDER_UI_FOUNDATION_V01_REVIEW.zip` (8.5/10, `NEEDS FIX nhẹ`), đã xử lý F01–F03 và ghi nhận F04:

| Mã | Mức | Nội dung xử lý | Kiểm tra sau sửa |
|---|---|---|---|
| **F01** | MEDIUM | Sidebar mobile trong [workspace.css](../../src/main/webapp/assets/css/workspace.css) bổ sung `visibility: hidden` khi đóng và `visibility: visible` khi `.is-open` hoặc `>= 1024px`. Trong [common.js](../../src/main/webapp/assets/js/common.js), `initSidebarDrawer()` quản lý `inert`, `aria-hidden`, `role="dialog"`, `aria-modal="true"`, trap `Tab`/`Shift+Tab`, đóng bằng `Escape`/backdrop và đồng bộ focus khi đổi kích thước mobile ↔ desktop qua `matchMedia('(min-width: 1024px)')`. | **PASS** trên Chromium thật cho cả `/user/account` và `/admin/dashboard`: `Tab` khi đóng không vào sidebar, mở drawer focus vào nút đóng, `Tab`/`Shift+Tab` giữ trong drawer, `Escape` và backdrop trả focus về toggle, đổi viewport giữ focus hợp lệ. |
| **F02** | LOW | Chuyển `aria-current="page"` sang điều kiện động theo `requestScope.activeWorkspaceNav` trong [user-sidebar.jsp](../../src/main/webapp/WEB-INF/views/layout/user-sidebar.jsp), [admin-sidebar.jsp](../../src/main/webapp/WEB-INF/views/layout/admin-sidebar.jsp) và theo `requestScope.activeNav` trong [header.jsp](../../src/main/webapp/WEB-INF/views/layout/header.jsp). | **PASS** trên Chromium: chỉ mục đang hoạt động có `aria-current="page"`. |
| **F03** | LOW | Sửa script đóng gói sinh `REVIEW_MANIFEST.md` dùng single-quoted template (tránh escape backtick `` ` `` của PowerShell thành ký tự điều khiển) và bổ sung kiểm tra 0 ký tự điều khiển cho toàn bộ file text sinh ra khi đóng gói V02. | **PASS** khi đóng gói `TROFINDER_UI_FOUNDATION_V02_REVIEW.zip`. |
| **F04** | FUTURE | Giữ nguyên các placeholder trung thực ở phạm vi UI Foundation; ghi nhận vào [TEAM_HANDOVER.md](../../docs/TEAM_HANDOVER.md) để Module A thay khối mô tả kỹ thuật trên trang chủ bằng giao diện hướng người thuê, ảnh và danh sách phòng thật từ DB khi triển khai `/rooms`. | Đã ghi nhận bàn giao cho Module A. |

### Trạng thái sau nghiệm thu V02 & TASK-005

- **Eclipse WTP cổng `8082`:** Đã xác nhận giao diện UI Foundation V02 chạy live tại `http://localhost:8082/trofinder/` (tải `tokens.css`, `common.css`, `workspace.css`, `common.js` HTTP `200`, `0` lỗi console; smoke check `/`, `/register`, `/login`, `/user/account`, `/admin/dashboard`, `/logout`, `404` đều đạt).
- **Finding LOW còn lại (ghi nhận không rewrite V02):** Khi thu hẹp viewport từ desktop (`>= 1024px`) xuống mobile (`< 1024px`) lúc focus bàn phím đang nằm bên trong `#tf-workspace-sidebar`, `initSidebarDrawer()` gọi `openBtn.focus()` ngay khi `matchMedia` đổi trạng thái; do transition `visibility` (`220ms`) và thời điểm nút toggle chuyển từ `display: none` sang `inline-flex`, focus có thể bị trễ ở một số trình duyệt. Sẽ theo dõi xử lý ở đợt tinh chỉnh UI Module B/C.
