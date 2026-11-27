# TroFinder — Định hướng Thiết kế Sản phẩm & Bố cục Module A / B / C

**Trạng thái:** TÀI LIỆU ĐỊNH HƯỚNG THIẾT KẾ (Chưa sửa source V02; triển khai frontend từng module sau khi Codex hoàn thành backend và xác nhận contract).  
**Cơ sở kế thừa:** Design system và UI Foundation V02 (`tokens.css`, `common.css`, `workspace.css`, `common.js`, `WEB-INF/views/layout/*`) đã qua kiểm thử và giữ nguyên nhận diện thương hiệu TroFinder (`#2563EB`, `#0F172A`, `#F8FAFC`, `#FFFFFF`, `#10B981`, `#F59E0B`).

---

## 1. Phân tích đối chiếu 4 website tham khảo thực tế

Đã khảo sát trực tiếp cấu trúc thông tin, luồng tìm kiếm, bộ lọc, thẻ tin, trang chi tiết, tương tác liên hệ, đăng tin và responsive trên desktop (`1440×900`) và mobile (`390×844`) của bốn nền tảng Việt Nam.

### 1.1 Tổng hợp điểm mạnh & bài học áp dụng

| Nền tảng | Điểm mạnh UX / IA quan sát được | Áp dụng vào TroFinder | Thành phần loại bỏ (ngoài phạm vi) |
|---|---|---|---|
| **Guland** (`guland.vn`) | - Thanh chọn khu vực và dãy filter pill gắn ngay đầu trang danh sách.<br>- Cụm thông số giá + diện tích + địa chỉ hiển thị rõ ràng, mật độ thông tin chặt.<br>- CTA đăng tin và thao tác chính luôn dễ tiếp cận trên mobile. | - Thanh tìm kiếm/lọc ngang gọn ngay trên danh sách kết quả.<br>- Bố cục feed mật độ thông tin hợp lý, không dư khoảng trắng.<br>- Thao tác chính đặt ở vị trí thuận tay trên mobile. | - Không khóa độ rộng feed cố định `650px` trên desktop `1440px`.<br>- Không làm bản đồ quy hoạch, AI định giá, tin VIP hay thanh 5 tab dạng app. |
| **Phongtro123** (`phongtro123.com`) | - Nghiệp vụ lọc chuyên biệt cho phòng trọ sinh viên: lọc nhanh theo quận/huyện Đà Nẵng, khoảng giá (`1–2tr`, `2–3tr`, `3–5tr`), diện tích (`<20m²`, `20–30m²`, `30–50m²`) và đặc điểm nổi bật (gác lửng, WC riêng, máy lạnh...).<br>- Card ngang trên desktop/mobile hiển thị thumbnail có số lượng ảnh, giá màu nhấn, diện tích, địa chỉ và nút lưu tin.<br>- Trang chi tiết có bảng thông số + checklist tiện nghi + cảnh báo an toàn thuê trọ. | - Bộ lọc nhanh theo 6 quận Đà Nẵng, mốc giá, mốc diện tích và checkbox tiện nghi từ `CatalogBO`.<br>- Thẻ tin ngang mặc định cho danh sách `/rooms` (ảnh trái có badge số ảnh, thông tin phải đầy đủ).<br>- Khối lưu ý an toàn thuê trọ ở trang chi tiết phòng. | - Không quảng cáo hai bên cánh, không huy hiệu `VIP 5 sao` / `CHO THUÊ NHANH`, không nhúng Google Maps (`WON'T` trong `PROJECT_DESIGN.md`). |
| **Nhà Tốt** (`nhatot.com`) | - Trang chủ mở ra là thanh tìm kiếm nổi bật + danh sách tin mới nhất, không phải trang giới thiệu dự án.<br>- Toolbar danh sách rõ: tổng kết quả, sắp xếp, chuyển đổi List/Grid.<br>- Khối người đăng minh bạch tên, nút `Hiện số` / liên hệ và thao tác `Lưu` tin dễ thấy. | - Trang chủ **Search-First**: thanh tìm kiếm thật đặt tại Hero, chip chọn nhanh quận Đà Nẵng và danh sách phòng mới nhất từ DB thật.<br>- Toolbar danh sách có tổng số phòng, sắp xếp theo whitelist và tùy chọn ẩn/hiện phòng đã cho thuê.<br>- Thẻ người đăng hiển thị tên chủ tin và SĐT che một phần với Guest / đầy đủ khi đã đăng nhập. | - Không banner tải app, không chat nội bộ, không phân loại Môi giới / Đối tác, không video upload hay nút FAB giả. |
| **Batdongsan.com.vn** (`batdongsan.com.vn`) | - Trang chi tiết 2 cột chuẩn mực: trái là album ảnh lớn có bộ đếm `1/N` + dải thumbnail, thanh tóm tắt 3 chỉ số (`Giá`, `Diện tích`, `Khu vực`), mô tả và đặc điểm; phải là hộp liên hệ sticky (`Tên`, `Số điện thoại`).<br>- Mobile detail có thanh CTA liên hệ cố định dưới đáy.<br>- **Bài học cần tránh:** trang listing của Batdongsan bị tràn ngang (`600px` min-width) và đè header ở `390px`. | - Bố cục chi tiết 2 cột (`1fr` nội dung + `320px–340px` sidebar liên hệ sticky) trên desktop; thanh sticky đáy trên mobile.<br>- Album ảnh chính kèm thumbnail strip chuyển ảnh không cần reload.<br>- **Kỷ luật responsive:** giữ chặt chuẩn `0px` tràn ngang từ `360px` đến `1440px` của UI Foundation V02. | - Không bản đồ, không form gửi tin nhắn nội bộ, không tin gợi ý trả phí, không đặt min-width cứng gây vỡ mobile. |

### 1.2 Nguyên tắc chuyển hóa thương mại cho TroFinder

1. **Search-First ngay khi mở website:** Người dùng vào `/` hoặc `/home` nhìn thấy ngay thanh tìm kiếm (`từ khóa`, `khu vực Đà Nẵng`, `mức giá`) và danh sách phòng trọ mới nhất lấy từ DB thật.
2. **Ngôn ngữ tự nhiên dành cho người thuê trọ:** Khi chức năng của từng module đi vào hoạt động, gỡ bỏ toàn bộ nhãn nội bộ (`PLANNED`, `Module A/B/C`, `GET /rooms`, `JSP–Servlet MVC`, `CSRF`, `StatsBO`, `AdminRoomServlet`) khỏi giao diện người dùng cuối.
3. **Mật độ thông tin hợp lý:** Dùng thẻ tin ngang trên desktop (`/rooms`) với tỷ lệ ảnh `4:3` bên trái + 4 tầng thông tin bên phải (`Tiêu đề`, `Giá + Diện tích`, `Địa chỉ/Khu vực + Trạng thái`, `Tiện nghi + Ngày đăng/Lưu`), tránh thẻ cao thừa khoảng trắng.
4. **Trung thực dữ liệu & phạm vi:** Chỉ hiển thị trường dữ liệu có trong `database/schema.sql` và `MODULE_CONTRACTS.md`. Nếu phòng chưa có ảnh trong `room_images`, hiển thị khung placeholder SVG gọn nhẹ cùng kích thước thay vì dùng ảnh stock hoặc ảnh giả.

---

## 2. Cấu trúc điều hướng (Information Architecture) mới khi có Backend

### 2.1 Header công khai (dùng chung cho Guest & User)

Giữ nền tảng `header.jsp` V02, nâng cấp thanh điều hướng trên `<nav id="tf-primary-nav">` khi Module A/B sẵn sàng:

- **Trái:** Logo SVG `TroFinder` -> `<c:url value='/home'/>`.
- **Giữa (liên kết chính):**
  - `Trang chủ` -> `/home`
  - `Tìm phòng trọ` -> `/rooms` *(bổ sung khi Module A bật `/rooms`)*
  - `Phòng đã lưu` -> `/user/favorites` *(hiển thị khi đăng nhập `USER` và Module B bật `/user/favorites`)*
- **Phải (hành động theo vai trò):**
  - **Guest:** `Đăng nhập` (`/login`), `Đăng ký` (`/register`), `Đăng tin` (trỏ `/login` hoặc ẩn nếu chưa muốn điều hướng trước khi login — ưu tiên dẫn `/login`).
  - **USER:** Pill tên người dùng -> `/user/account`, nút nổi bật `Đăng tin trọ` -> `/user/rooms/create` *(khi Module B sẵn sàng)*.
  - **ADMIN:** Pill `ADMIN` -> `/admin/dashboard`.

---

## 3. Đề xuất bố cục chi tiết theo từng Module

### 3.1 Module A — Trang chủ, Tìm kiếm, Danh sách & Chi tiết phòng

#### A1. Trang chủ (`GET /`, `/home` → `WEB-INF/views/public/home.jsp`)
Chuyển từ landing giới thiệu nền tảng sang trang chủ tìm kiếm thương mại:

1. **Compact Search Hero (nền trắng/xanh nhạt, không chiếm quá `380px` chiều cao trên desktop):**
   - Tiêu đề ngắn: *"Tìm phòng trọ phù hợp tại Đà Nẵng"* + phụ đề 1 dòng về các khu vực gần trường đại học và khu dân cư.
   - **Form tìm kiếm thật** (`method="get"`, `action="<c:url value='/rooms'/>"`):
     - Input `keyword` (placeholder: *"Nhập tên đường, khu vực, gần ĐH Bách khoa..."*)
     - Select `areaId` (đổ từ `CatalogBO.findAllAreas()`: Liên Chiểu, Thanh Khê, Hải Châu, Sơn Trà, Ngũ Hành Sơn, Cẩm Lệ)
     - Select/Presets khoảng giá (`minPrice` / `maxPrice` ánh xạ qua JS hoặc param GET chuẩn, ví dụ: Tất cả, Dưới 1.5 triệu, 1.5 – 2.5 triệu, 2.5 – 4 triệu, Trên 4 triệu)
     - Nút chính: `Tìm phòng`
   - **Dải chip lọc nhanh ngay dưới thanh tìm:**
     - Chip quận (`<a href="/rooms?areaId=...">`): `Liên Chiểu`, `Hải Châu`, `Thanh Khê`, `Sơn Trà`, `Ngũ Hành Sơn`, `Cẩm Lệ`
     - Chip mức giá phổ biến (`<a href="/rooms?maxPrice=2000000">Dưới 2 triệu</a>`, `<a href="/rooms?minPrice=2000000&maxPrice=3500000">2 – 3.5 triệu</a>`)
2. **Phòng trọ mới đăng (`latestRooms` từ `PublicRoomBO.latest(6)` hoặc `8`):**
   - Header khối: `Phòng trọ mới đăng tại Đà Nẵng` + link `Xem tất cả phòng →` (`/rooms`).
   - Lưới card mật độ cao (desktop `2` cột thẻ ngang hoặc `3` cột thẻ dọc `.tf-room-card`, tablet `2` cột, mobile `1` cột).
   - Nếu DB chưa có tin công khai hợp lệ, hiển thị `.tf-empty-state` thân thiện (*"Hiện chưa có phòng trọ đang mở cho thuê"*).
3. **Khối giá trị thuê trọ ngắn gọn (3 thẻ súc tích):**
   - Lọc theo quận & tiện nghi thực tế · Minh bạch giá thuê & diện tích · Tin đăng qua kiểm duyệt & cập nhật còn phòng. *(Không nhắc tên kỹ thuật như Servlet, CSRF hay SQL).*

#### A2. Danh sách & Tìm kiếm (`GET /rooms` → `WEB-INF/views/public/rooms.jsp`)
Kết hợp **Guland (danh sách ngang) + Phongtro123 (bộ lọc phòng trọ) + Nhà Tốt (thanh công cụ sắp xếp & trạng thái)**:

- **Desktop (`>= 1024px`) — Bố cục 2 cột:**
  - **Cột trái (`280px`, sticky `top: calc(var(--tf-header-height) + 16px)`): Bộ lọc chi tiết (`<form method="get" action="<c:url value='/rooms'/>">`):**
    1. Từ khóa (`name="keyword"`)
    2. Khu vực (`name="areaId"`, radio/select từ `areas`)
    3. Giá thuê VNĐ/tháng (`name="minPrice"`, `name="maxPrice"` + nút chọn nhanh điền khoảng giá)
    4. Diện tích m² (`name="minArea"`, `name="maxArea"` + nút chọn nhanh `<20`, `20–30`, `>30`)
    5. Tiện nghi (`name="amenityId"` lặp checkbox từ `amenities`: Wi-Fi, Chỗ để xe, Máy lạnh, Máy giặt, Gác lửng, Bếp riêng, WC riêng, Ban công)
    6. Tùy chọn trạng thái (`name="includeRented"` checkbox: *"Hiển thị cả phòng đã cho thuê"*)
    7. Nút `Áp dụng bộ lọc` (primary) + link `Đặt lại` (`/rooms`)
  - **Cột phải (`1fr`): Danh sách kết quả:**
    1. **Header kết quả & Sắp xếp:** Breadcrumb (`Trang chủ / Phòng trọ`), `H1` theo ngữ cảnh (vd: *"Phòng trọ cho thuê tại Liên Chiểu"* nếu lọc `areaId`), dòng đếm `Tìm thấy <strong>${page.total}</strong> phòng phù hợp`, select `sort` (`newest`: Mới nhất, `price_asc`: Giá thấp đến cao, `price_desc`: Giá cao đến thấp, `area_desc`: Diện tích lớn nhất — tự submit form khi đổi hoặc có nút áp dụng).
    2. **Dải filter chips đang bật:** Hiển thị tóm tắt điều kiện đang lọc (nếu có) với nút bỏ lọc nhanh.
    3. **Thẻ tin phòng ngang (`.tf-room-row` — mật độ cao):**
       - **Ảnh trái (`220px × 165px`, `object-fit: cover`, bo góc `10px`):** Lấy từ `GET /media?id=<coverImageId>`; badge góc dưới trái hiển thị số ảnh (`4 ảnh`) nếu có; badge góc trên trái `Còn phòng` (`.tf-badge--success`) hoặc `Đã cho thuê` (`.tf-badge--neutral`). Nếu chưa có ảnh, dùng khung fallback SVG biểu tượng phòng trọ.
       - **Nội dung phải:**
         - Dòng 1: Tiêu đề (`<a href="/room?id=${room.id}">`, tối đa 2 dòng) + nút Lưu yêu thích (`POST /user/favorites/toggle` khi `USER` đăng nhập).
         - Dòng 2: **Giá thuê nổi bật** (vd `1.800.000 đ/tháng`, chữ đậm màu `--tf-primary` hoặc nhấn mạnh rõ ràng) · **Diện tích** (`20.0 m²`) · **Khu vực** (`Liên Chiểu`).
         - Dòng 3: Địa chỉ (`room.address`) + tóm tắt mô tả ngắn (1–2 dòng trên desktop, ẩn trên `360px` để thẻ gọn).
         - Dòng 4: Tối đa 3–4 chip tiện nghi ngắn + thời gian đăng/cập nhật.
    4. **Phân trang (`layout/pagination.jsp`):** Giữ toàn bộ query params hiện có (`keyword`, `areaId`, `minPrice`, `maxPrice`, `minArea`, `maxArea`, `amenityId`, `sort`, `includeRented`) khi chuyển `page`.
- **Tablet / Mobile (`< 1024px`):**
  - Ẩn sidebar lọc cố định; đặt nút `Bộ lọc` (hiển thị số tiêu chí đang lọc) + select `Sắp xếp` ngay đầu danh sách. Bấm `Bộ lọc` mở **drawer/modal bộ lọc** (tái sử dụng cơ chế `inert` + `Tab`/`Escape` focus-trap của V02!).
  - Thẻ tin tự động xếp ảnh lên trên (tỷ lệ `16:10` full-width card) hoặc giữ thumbnail nhỏ gọn + thông tin giá/diện tích/địa chỉ không bị cắt chữ ở `360px`.

#### A3. Chi tiết phòng (`GET /room?id=` → `WEB-INF/views/public/room-detail.jsp`)
Kết hợp **Batdongsan.com.vn (album ảnh & hộp liên hệ sticky) + Phongtro123 (bảng thông số & checklist tiện nghi) + Nhà Tốt (thông tin người đăng)**:

- **Breadcrumb:** `Trang chủ > Phòng trọ > <Khu vực> > <Tiêu đề>`.
- **Desktop (`>= 1024px`) — 2 cột (`minmax(0, 1fr)` trái + `330px` phải):**
  - **Cột trái (Nội dung chi tiết):**
    1. **Album ảnh (`images`):**
       - Khung ảnh chính `16:10` nền tối `#0F172A`, có bộ đếm `1 / N`, nút Trước/Sau (`aria-label`) và bấm mở modal xem ảnh lớn (vanilla JS).
       - Dải thumbnail cuộn ngang ngay bên dưới để chuyển ảnh tức thì (highlight thumbnail đang chọn).
       - Nếu phòng không có ảnh (`images` rỗng): hiển thị 1 khung trống lịch sự *"Chủ tin chưa tải ảnh phòng"*.
    2. **Tiêu đề & Thanh 3 chỉ số nổi bật:**
       - Badge trạng thái `Còn phòng` / `Đã cho thuê`, `H1` tiêu đề, địa chỉ + khu vực (`address`, `areaName`).
       - Khối 3 ô ngang (`.tf-kv-grid`): **Giá thuê/tháng** | **Diện tích (m²)** | **Ngày cập nhật** (cùng mã tin `#${room.id}`).
    3. **Mô tả chi tiết (`description`):** Xuất văn bản an toàn bằng `<c:out>` giữ xuống dòng (`white-space: pre-line`).
    4. **Tiện nghi đi kèm (`amenities`):** Lưới 2–3 cột các badge/icon xác nhận từng tiện nghi của phòng.
    5. **Lưu ý xem phòng an toàn:** Khung thông tin nhẹ (`.tf-alert--info`) nhắc người thuê xem phòng trực tiếp và kiểm tra hợp đồng trước khi đặt cọc.
  - **Cột phải (Sticky Sidebar Liên hệ & Hành động):**
    - Thẻ thông tin người đăng: Avatar chữ cái đầu (CSS thuần), tên chủ tin (`ownerName`), vai trò `Chủ tin / Thành viên`.
    - **Số điện thoại liên hệ (theo `PROJECT_DESIGN.md` §12 #7):**
      - *Guest:* Hiển thị số đã che một phần (vd `0905 *** ***`) + CTA chính `"Đăng nhập để xem SĐT đầy đủ"` -> `/login`.
      - *User/Admin đã đăng nhập:* Hiển thị đầy đủ `contactPhone` + nút `<a href="tel:..." class="tf-btn tf-btn--primary tf-btn--full">Gọi ngay: ...</a>` + nút `Sao chép số` (vanilla JS).
    - Nút **Lưu tin yêu thích** (`POST /user/favorites/toggle` với `roomId` và `csrfToken` cho `USER`; với Guest dẫn tới `/login`).
- **Mobile (`< 1024px`):**
  - Xếp 1 cột theo thứ tự: Album ảnh -> Tiêu đề & Giá/Diện tích -> Mô tả -> Tiện nghi -> Thông tin chủ tin.
  - Bổ sung **thanh hành động cố định dưới đáy** (sticky bottom bar) hiển thị `Giá/tháng` bên trái + nút `Gọi` / `Xem SĐT` và `Lưu` bên phải (padding-bottom tương ứng cho `<body>` để không che footer).

---

### 3.2 Module B — Tài khoản User, Hồ sơ, Quản lý tin, Upload ảnh & Yêu thích

Toàn bộ trang Module B sử dụng lại khung `.tf-workspace` + `user-sidebar.jsp` + `workspace-topbar.jsp` (giữ đúng 1 form POST `/logout` trên topbar và đặt `activeWorkspaceNav` tương ứng cho `aria-current="page"` động!).

#### B1. Hồ sơ & Đổi mật khẩu (`GET/POST /user/profile` → `user/profile.jsp`)
- `activeWorkspaceNav = "profile"`.
- Hiển thị flash alert (`flashSuccess` / `flashError`).
- Bố cục 2 card rõ ràng (`max-width: 880px`):
  - **Card 1 — Thông tin cá nhân:** `fullName`, `phone`, `email` (chỉ đọc để tránh đổi định danh tài khoản), nút `Lưu thông tin`.
  - **Card 2 — Đổi mật khẩu:** `currentPassword`, `newPassword`, `confirmation` (tái sử dụng nút hiện/ẩn mật khẩu + checklist 12–128 ký tự từ V02).
  - Bảo toàn `data-tf-field-error="<field>"` và `<c:out>`.

#### B2. Tin phòng của tôi (`GET /user/rooms` → `user/my-rooms.jsp`)
- `activeWorkspaceNav = "my-rooms"`.
- Header khu vực: `H2` *"Tin phòng của tôi"* + nút primary `Đăng tin mới` -> `/user/rooms/create`.
- **Desktop (`>= 1024px`):** Bảng quản lý gọn (`.tf-table-wrap` + `.tf-table`):
  - `Ảnh` (`64×48` thumbnail từ `/media?id=...`)
  - `Thông tin phòng` (Tiêu đề, Khu vực, Giá + m²)
  - `Kiểm duyệt` (`PENDING` vàng *"Chờ duyệt"*, `APPROVED` xanh *"Đã duyệt"*, `REJECTED` đỏ *"Từ chối"* kèm hiển thị rõ `rejectReason` ngay dưới badge để chủ tin biết lý do sửa lại!)
  - `Tình trạng` (Form POST `/user/rooms/availability` chuyển nhanh `Còn phòng` ↔ `Đã cho thuê` mà không ảnh hưởng duyệt!)
  - `Thao tác` (`Xem`, `Sửa` -> `/user/rooms/edit?id=...`, `Xóa` -> mở hộp thoại xác nhận POST `/user/rooms/delete`).
- **Mobile (`< 1024px`):** Tự động chuyển thành danh sách card dọc (ẩn bảng rộng) để thao tác `Sửa`, `Đổi trạng thái`, `Xóa` thuận tiện bằng ngón tay mà không phải kéo ngang.

#### B3. Đăng / Sửa tin & Quản lý ảnh (`GET/POST /user/rooms/create`, `/user/rooms/edit` → `user/room-form.jsp`)
- `activeWorkspaceNav = "my-rooms"`.
- `enctype="multipart/form-data"` với **duy nhất 1** `<input type="hidden" name="csrfToken">` trong body form (khớp contract multipart F02), và trên `edit` có thêm `id` + `contentRevision`.
- Nếu đang sửa tin đã duyệt (`APPROVED`), hiện alert thông báo quy tắc nghiệp vụ: *"Thay đổi thông tin hoặc hình ảnh sẽ đưa tin về trạng thái Chờ duyệt để kiểm tra lại."*
- Bố cục form chia 4 nhóm trực quan (`max-width: 840px`):
  1. **Thông tin cơ bản:** `title` (tối đa 150 ký tự), `areaId` (select từ `areas`), `address` (tối đa 255 ký tự).
  2. **Giá thuê, diện tích & liên hệ:** `price` (VNĐ/tháng + hiển thị gợi ý định dạng tiền trực tiếp bằng JS), `areaM2`, `contactPhone`.
  3. **Mô tả & Tiện nghi:** `description` (textarea nhiều dòng, gợi ý viết về chi phí điện/nước/giờ giấc), lưới checkbox `amenityId` (2–4 cột từ `amenities`).
  4. **Hình ảnh phòng (tối đa 5 ảnh, JPG/PNG, `<= 5 MiB`/ảnh):**
     - Khu chọn file `<input type="file" name="images" multiple accept="image/jpeg,image/png">` kèm xem trước ảnh vừa chọn bằng JS (`URL.createObjectURL` / `FileReader`) và báo ngay nếu vượt 5 ảnh hoặc > 5 MiB.
     - Trên trang `edit`: hiển thị lưới ảnh hiện có (`GET /media?id=...`) kèm badge `Ảnh bìa` cho `isCover=true`, nút `Đặt ảnh bìa` (`POST /user/rooms/images/cover`) và nút `Xóa ảnh` (`POST /user/rooms/images/delete`) tách form riêng (không lồng form!).

#### B4. Phòng đã lưu (`GET /user/favorites` → `user/favorites.jsp`)
- `activeWorkspaceNav = "favorites"`.
- Tái sử dụng layout danh sách thẻ phòng từ `/rooms`, bổ sung nút `Bỏ lưu` (`POST /user/favorites/toggle` với `roomId` + `csrfToken`, có thể nâng cấp `XMLHttpRequest` tùy chọn nhưng giữ fallback POST 303 chuẩn).
- Với tin bị ẩn do mất điều kiện công khai (`MODULE_CONTRACTS.md` dòng 27): hiển thị một dòng trạng thái *"Tin tạm ẩn hoặc không còn hiển thị công khai"* kèm nút `Bỏ khỏi yêu thích` để User tự dọn được danh sách.

---

### 3.3 Module C — Quản trị Admin (`Dashboard`, `Người dùng`, `Duyệt tin`, `Danh mục`)

Toàn bộ trang Module C sử dụng lại khung `.tf-workspace` + dark `admin-sidebar.jsp` + `workspace-topbar.jsp`, giữ nguyên chỉ 1 form POST `/logout` trên topbar và đặt `activeWorkspaceNav` động (`dashboard`, `users`, `rooms`, `catalog`).

#### C1. Dashboard (`GET /admin/dashboard` → `admin/dashboard.jsp` qua `DashboardServlet`)
- `activeWorkspaceNav = "dashboard"`.
- **4 KPI Cards (`.tf-grid--4`):** Số liệu thật từ `StatsBO`: `Tổng người dùng (hoạt động / khóa)`, `Tin chờ duyệt` (nhấn để đi thẳng tới `/admin/rooms?status=PENDING`), `Tin đã duyệt`, `Khu vực & Tiện nghi`.
- **2 Khối biểu đồ (`StatsBO`):** `Phân bố phòng theo khu vực` và `Tin đăng theo tháng` (vẽ bằng Chart.js host local trong `assets/js/` hoặc thanh CSS/SVG thuần không dùng CDN).
- **Bảng `Tin chờ duyệt mới nhất`:** Hiển thị 5 tin `PENDING` gần nhất kèm thao tác nhanh `Xem`, `Duyệt`, `Từ chối` để Admin xử lý ngay từ Dashboard.

#### C2. Quản lý người dùng (`GET /admin/users` → `admin/users.jsp`)
- `activeWorkspaceNav = "users"`.
- Thanh tìm kiếm & lọc ngang (`keyword`, `status`: Tất cả / `ACTIVE` / `LOCKED`).
- Bảng trên desktop / card trên mobile: `Họ tên`, `Email`, `SĐT`, `Vai trò`, `Trạng thái`, `Ngày tạo`, `Thao tác` (`Khóa` POST `/admin/users/lock` hoặc `Mở khóa` POST `/admin/users/unlock` với `id` + `csrfToken`; khóa nút tự khóa chính mình theo quy tắc contract).

#### C3. Duyệt & Quản lý tin (`GET /admin/rooms` → `admin/rooms.jsp`)
- `activeWorkspaceNav = "rooms"`.
- Dãy tab lọc trạng thái (`PENDING` mặc định ưu tiên kiểm duyệt, `APPROVED`, `REJECTED`, `Tất cả`) + phân trang.
- Mỗi dòng hiển thị: Ảnh bìa, Tiêu đề + Khu vực + Giá/m², Chủ tin, `contentRevision`, Trạng thái duyệt & còn phòng, cùng các thao tác:
  - `Xem nhanh` (chi tiết/ảnh kiểm duyệt qua `/media?id=...` có quyền Admin preview).
  - `Duyệt` (`POST /admin/rooms/approve` gửi `id`, `contentRevision`, `csrfToken`).
  - `Từ chối` (mở modal/panel có focus-trap nhập bắt buộc `reason`, gửi `POST /admin/rooms/reject` với `id`, `contentRevision`, `reason`, `csrfToken`).
  - `Xóa` (có xác nhận, gửi `POST /admin/rooms/delete` dùng chung BO xóa của B).
  - Xử lý thông báo rõ ràng khi gặp `409 Conflict` (chủ tin vừa sửa làm tăng `contentRevision`, yêu cầu tải lại danh sách).

#### C4. Danh mục Khu vực & Tiện nghi (`GET/POST /admin/catalog/areas`, `/admin/catalog/amenities` → `admin/catalog.jsp`)
- `activeWorkspaceNav = "catalog"`.
- Tab chuyển đổi giữa `Khu vực (areas)` và `Tiện nghi (amenities)`.
- Form `Thêm mới` gọn ở đầu + bảng danh sách cho phép sửa tên trực tiếp (`POST .../update`) và xóa (`POST .../delete`).
- Khi gặp `409 Conflict` do khu vực hoặc tiện nghi đang được tin phòng tham chiếu (`FK RESTRICT`), hiển thị `.tf-alert--danger` giải thích rõ ràng lý do không thể xóa.

---

## 4. Phụ thuộc dữ liệu Backend cần phối hợp với Codex trước khi code Frontend

Trước khi Antigravity triển khai JSP cho Module A/B/C, Codex cần xác nhận cách cung cấp các trường hiển thị sau trong Servlet / Bean (giữ nguyên rule `contract-change` nếu bổ sung thuộc tính trên `RoomBean`):

1. **Cho thẻ phòng (`home.jsp`, `rooms.jsp`, `my-rooms.jsp`, `favorites.jsp`, `admin/rooms.jsp`):**
   - `areaName` (tên khu vực thay vì chỉ `areaId`) — qua field bổ sung trên `RoomBean` hoặc `Map<Integer, String> areaNames`.
   - `coverImageId` (`room_images.id` của ảnh bìa hoặc ảnh đầu tiên theo `sort_order, id`) và `imageCount` (số ảnh của phòng để hiển thị badge `N ảnh` trên thẻ) — phòng chưa có ảnh trả `null`/`0`.
   - `amenityNames` hoặc `Map<Integer, List<AmenityBean>>` nếu muốn gắn 2–3 tag tiện nghi ngắn trên card kết quả.
   - `favoriteRoomIds` (`Set<Integer>`) khi User đã đăng nhập để tô sáng nút `Đã lưu` trên `/home`, `/rooms`, `/room`.
2. **Cho trang chi tiết (`GET /room?id=`):**
   - `ownerName` (họ tên người đăng từ bảng `users`) để hiển thị ở hộp liên hệ theo phong cách Nhà Tốt / Batdongsan.
   - Che một phần `contactPhone` ở phía server hoặc truyền cờ để Guest không nhận số đầy đủ trong mã nguồn HTML trả về.
3. **Cho kiểm duyệt & thao tác (Module B/C):**
   - Flash `flashSuccess` / `flashError` nhất quán sau mọi PRG `303`.
   - Với `user/room-form.jsp` (Module B): xử lý tách form ảnh (`POST .../images/cover`, `POST .../images/delete`) riêng khỏi form `multipart` chính để tránh lồng form HTML và giữ đúng 1 `csrfToken` mỗi form.

---

## 5. Lộ trình triển khai Frontend (sau khi Backend sẵn sàng)

1. **Giai đoạn 1 (Module A):** Cập nhật `home.jsp` (Search-First + phòng mới nhất), tạo `layout/room-card.jsp` & `layout/pagination.jsp`, triển khai `public/rooms.jsp` và `public/room-detail.jsp`, bổ sung CSS thẻ ngang, filter sidebar/drawer và album ảnh JS thuần.
2. **Giai đoạn 2 (Module B):** Triển khai `user/profile.jsp`, `user/my-rooms.jsp`, `user/room-form.jsp` (kèm JS preview/validate số lượng & dung lượng ảnh) và `user/favorites.jsp`; mở các liên kết thật trong `user-sidebar.jsp`.
3. **Giai đoạn 3 (Module C):** Triển khai `admin/dashboard.jsp` (kết nối `StatsBO` & biểu đồ offline), `admin/users.jsp`, `admin/rooms.jsp` (kèm modal lý do từ chối có focus-trap) và `admin/catalog.jsp`; mở các liên kết thật trong `admin-sidebar.jsp`.
4. **Nghiệm thu cuối từng module:** Kiểm thử trên `360px`–`1440px`, kiểm tra lại `session="false"` ở trang công khai, escape `<c:out>`, `0` lỗi console, `0` link 404 và chạy lại regression Foundation.
