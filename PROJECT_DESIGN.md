# TroFinder — Phase 0: Kiến trúc và thiết kế

> Môn Công nghệ Web, ĐH Bách khoa – ĐH Đà Nẵng · Đề tài 14: Website tìm kiếm nhà trọ · Nhóm 3 người (40/30/30)
>
> **Trạng thái:** ĐỀ XUẤT, chưa khóa kiến trúc. Chưa có source code, chưa tạo database. Chưa có rubric nên không cam kết điểm số.
>
> **Nhãn nguồn:** `[GV]` yêu cầu giảng viên · `[ĐH]` đã học · `[NC]` đề xuất nâng cao, cần giải trình · `[GĐ]` giả định chưa xác minh.

---

## 1. Đánh giá yêu cầu và phạm vi MVP

**Nhận xét:**
- Yêu cầu `[GV]` (JSP–Servlet MVC, 3 vai trò, 5 nhóm chức năng) đủ rõ và khả thi cho 3 người.
- Ba chỗ dễ vượt phạm vi: upload ảnh, tiện nghi, thống kê biểu đồ. Ba chỗ này được tách MUST/SHOULD để có thể cắt khi thiếu thời gian.
- Chưa biết: deadline, rubric, định dạng báo cáo, phiên bản Java/Tomcat. Các mục này nằm ở phần 12.

**Đáp ứng 5 chức năng của thầy:**

| Chức năng | Thể hiện ở |
|---|---|
| Xem | Danh sách, chi tiết, hồ sơ, tin của tôi, yêu thích |
| Chèn | Đăng ký, đăng tin, thêm ảnh, thêm khu vực |
| Cập nhật | Sửa hồ sơ, sửa tin, đổi trạng thái còn/hết phòng, duyệt tin, khóa user |
| Xóa | Xóa tin, xóa ảnh, bỏ yêu thích, xóa khu vực/tiện nghi |
| Tìm kiếm | Từ khóa + giá + diện tích + khu vực + tiện nghi + sắp xếp + phân trang |

**MoSCoW:**

| Mức | Chức năng |
|---|---|
| **MUST** | Đăng ký/đăng nhập/đăng xuất · Trang chủ · Danh sách + tìm kiếm + lọc + sắp xếp + phân trang · Chi tiết · Hồ sơ · Đăng/sửa/xóa tin của mình · Upload ≥1 ảnh · Trạng thái duyệt + trạng thái còn phòng · Yêu thích (có trong luồng demo) · Admin: duyệt/từ chối, quản lý user (khóa/mở), quản lý khu vực, dashboard số liệu cơ bản · Filter phân quyền · Bảo mật cơ bản |
| **SHOULD** | Tiện nghi (bảng + lọc) · Nhiều ảnh/ảnh bìa · Biểu đồ Chart.js · Che một phần SĐT với Guest · Trang lỗi 403/404/500 |
| **COULD** | AJAX bật/tắt yêu thích (XMLHttpRequest) · Xem trước ảnh bằng JS · DataSource pool |
| **WON'T** | Bản đồ, dark mode, AI/chatbot, thanh toán, chat, quên mật khẩu qua email, đánh giá/bình luận, vai trò chủ trọ riêng |

---

## 2. Đối chiếu kiến thức → chức năng → file → owner

| Kiến thức | Áp dụng | File/lớp dự kiến | Owner |
|---|---|---|---|
| S1 Client/Server, HTTP | Luồng request qua Tomcat, mô tả trong báo cáo | `docs/PROJECT_DESIGN.md`, sequence diagram | A |
| S2 HTML form | Login, register, search/filter, đăng tin, sửa hồ sơ; bảng admin | `views/**/*.jsp` | A/B/C theo module |
| S3 JavaScript | Validate form, hiện/ẩn mật khẩu, confirm xóa, preview ảnh, menu responsive | `assets/js/common.js` (A), `room-form.js` (B), `admin.js` (C) | A/B/C |
| S4 SQL, GET/POST | SELECT/INSERT/UPDATE/DELETE, LIKE, điều kiện động | `*DAO.java` | A/B/C |
| S4 AJAX | Toggle yêu thích `[COULD]`, dùng XMLHttpRequest | `favorite.js` | B |
| S5 JSP, đối tượng mặc định | request/session/forward/redirect | Mọi Servlet + JSP | Tất cả |
| S5 JDBC | PreparedStatement, ResultSet, executeUpdate | `util/DBUtil`, DAO | A tạo, mọi DAO dùng |
| S5 Web Server | Tomcat, log, deploy WAR | `docs/`, README | A |
| Ví dụ MVC của thầy | Servlet → BO → DAO → Bean → forward JSP | Cấu trúc package `controller/model/(bean,bo,dao)` | A |
| Thực hành CNWebUserMVC | Login/Register/Search/Update/Delete/Logout tái sử dụng | `AuthBO/AuthDAO`, `ProfileBO/ProfileDAO` | A, B |

**Phần ngoài nội dung đã xác nhận (`[NC]`, cần giải trình khi bảo vệ):**
- JSTL/EL: cần để escape XSS bằng `<c:out>`.
- Filter: encoding, auth, CSRF.
- Servlet 3.0 `@MultipartConfig` cho upload.
- Chart.js.
- PBKDF2 từ JDK để băm mật khẩu.
- Transaction JDBC (`setAutoCommit(false)`) khi đăng tin ghi nhiều bảng.
- `@WebServlet` annotation (nếu thầy chưa dùng thì chuyển sang `web.xml`).

---

## 3. Technology stack và kiến trúc

| Hạng mục | Chọn | Ghi chú |
|---|---|---|
| Ngôn ngữ/UI | Java, JSP + JSTL/EL, HTML/CSS (Grid/Flexbox), JS thuần | `[GV]` + `[NC]` |
| Server | Tomcat | `[GĐ]` phiên bản chưa xác minh |
| DB | MySQL hoặc MariaDB (InnoDB, utf8mb4) | MariaDB đã chạy ở bài thực hành |
| Build | Maven (WAR) | |
| Servlet API | `javax.*` (Tomcat ≤ 9) hoặc `jakarta.*` (Tomcat ≥ 10) | **Phải xác minh trước Phase 1** bằng `pom.xml` của CNWebUserMVC |
| Không dùng | Spring, React, Hibernate, REST/DTO layer, ORM | |

```mermaid
flowchart LR
  B[Browser] -->|HTTP| F[Filters: Encoding, Auth, CSRF]
  F --> S[Servlet - Controller]
  S -->|gọi| BO[BO - nghiệp vụ, validate, phân quyền dữ liệu]
  BO --> DAO[DAO - JDBC PreparedStatement]
  DAO --> DB[(MySQL/MariaDB)]
  DAO -. Bean .-> BO -. Bean .-> S
  S -->|setAttribute + forward| J[JSP trong WEB-INF/views]
  J -->|HTML| B
```

### Cấu trúc project (Maven)

```
src/main/java/
    controller/
    model/
        bean/
        bo/
        dao/
    filter/
    util/
src/main/webapp/
    WEB-INF/
        views/
    assets/
        css/
        js/
        images/
database/
docs/
pom.xml
```

### Quy tắc kiến trúc

1. Servlet chỉ đọc tham số, gọi BO, đặt attribute rồi forward hoặc redirect. Không có SQL.
2. BO chứa validate nghiệp vụ, kiểm tra ownership, quy tắc trạng thái. DAO chỉ truy cập dữ liệu.
3. JSP nằm trong `WEB-INF/views`, chỉ truy cập qua Servlet. Không có scriptlet SQL.
4. POST thành công thì redirect (PRG). Lỗi validate thì forward kèm dữ liệu cũ.
5. Mỗi module có BO/DAO riêng, không dùng chung class giữa người này với người kia.
6. Không tạo Service Layer, vì BO đã là tầng nghiệp vụ.

### Sequence diagram

**Login**

```mermaid
sequenceDiagram
  actor U as Browser
  participant S as LoginServlet
  participant BO as AuthBO
  participant D as AuthDAO
  participant DB as MySQL
  U->>S: POST /login (email, password, csrf)
  S->>BO: login(email, password)
  BO->>D: findByEmail(email)
  D->>DB: SELECT ... WHERE email=? (PreparedStatement)
  DB-->>D: row
  D-->>BO: UserBean
  BO->>BO: verify hash, kiểm tra status ACTIVE
  BO-->>S: UserBean / lỗi
  alt thành công
    S->>S: session mới, setAttribute("loggedUser")
    S-->>U: redirect /home hoặc /admin/dashboard
  else sai thông tin / bị khóa
    S-->>U: forward login.jsp + error
  end
```

**Search**

```mermaid
sequenceDiagram
  actor U as Browser
  participant S as RoomSearchServlet
  participant BO as PublicRoomBO
  participant D as PublicRoomDAO
  participant J as rooms.jsp
  U->>S: GET /rooms?keyword&areaId&price&sort&page
  S->>S: gom tham số thành RoomFilterBean
  S->>BO: search(filter)
  BO->>BO: chuẩn hóa (page>=1, sort theo whitelist, min<=max)
  BO->>D: search(filter) và count(filter)
  D-->>BO: List<RoomBean> + tổng số
  BO-->>S: PageResult
  S->>J: setAttribute(rooms, page, filter, areas) + forward
  J-->>U: HTML
```

**Đăng tin → Admin duyệt → Guest thấy**

```mermaid
sequenceDiagram
  actor U as User
  actor A as Admin
  actor G as Guest
  participant RF as RoomFormServlet
  participant MB as MyRoomBO/DAO
  participant AR as AdminRoomServlet
  participant AB as AdminRoomBO/DAO
  participant PS as RoomSearchServlet
  U->>RF: POST /user/rooms/create (multipart + csrf)
  RF->>MB: create(ownerId, room, amenityIds, images)
  MB->>MB: validate + lưu ảnh + transaction insert
  MB-->>RF: roomId (approval=PENDING)
  RF-->>U: redirect /user/rooms (thấy "Chờ duyệt")
  A->>AR: POST /admin/rooms/approve (id, csrf)
  AR->>AB: approve(id)
  AB-->>AR: ok (approval=APPROVED)
  G->>PS: GET /rooms
  PS-->>G: danh sách có tin mới
```

---

## 4. Database

### 4.1 ERD (7 bảng)

```mermaid
erDiagram
  USERS ||--o{ ROOMS : owns
  AREAS ||--o{ ROOMS : located_in
  ROOMS ||--o{ ROOM_IMAGES : has
  USERS ||--o{ FAVORITES : saves
  ROOMS ||--o{ FAVORITES : saved_in
  ROOMS ||--o{ ROOM_AMENITIES : has
  AMENITIES ||--o{ ROOM_AMENITIES : tagged
```

### 4.2 Trường dữ liệu

| Bảng | Cột chính | Ràng buộc/Index |
|---|---|---|
| **users** | id PK, full_name, email, password_hash, phone, role (`USER`/`ADMIN`), status (`ACTIVE`/`LOCKED`), created_at | UNIQUE(email) |
| **areas** | id PK, name | UNIQUE(name). Phẳng, không phân cấp |
| **rooms** | id PK, owner_id FK, area_id FK, title, description, price (INT, VND/tháng), area_m2 DECIMAL(5,1), address, contact_phone, **approval_status** (`PENDING`/`APPROVED`/`REJECTED`), reject_reason, **availability** (`AVAILABLE`/`RENTED`), created_at, updated_at | INDEX(approval_status, availability, price), INDEX(area_id), INDEX(owner_id), CHECK price>0 và area_m2>0 |
| **room_images** | id PK, room_id FK, file_name, is_cover, sort_order | INDEX(room_id) |
| **favorites** | user_id FK, room_id FK, created_at | PK(user_id, room_id) |
| **amenities** | id PK, name | UNIQUE(name) |
| **room_amenities** | room_id FK, amenity_id FK | PK(room_id, amenity_id) |

Không dùng FULLTEXT; từ khóa tìm bằng `LIKE` trên title/address (đúng kiến thức S4).

### 4.3 Quy tắc nghiệp vụ

| Vấn đề | Quy tắc đề xuất |
|---|---|
| Hai trạng thái | `approval_status` do Admin quyết định. `availability` do chủ tin quyết định. Độc lập nhau |
| **Hiển thị công khai** | `approval_status='APPROVED'` **và** chủ tin `ACTIVE`. Mặc định danh sách chỉ hiện `AVAILABLE`; có tùy chọn "gồm cả đã cho thuê" |
| Sửa tin đã duyệt | Đổi nội dung (tiêu đề, mô tả, giá, diện tích, địa chỉ, khu vực, ảnh) → về `PENDING`. Chỉ đổi `availability` → không cần duyệt lại |
| Bị từ chối | Chủ tin sửa lại rồi gửi lại, tin về `PENDING`. Bắt buộc có `reject_reason` |
| Ownership | DAO dùng `WHERE id=? AND owner_id=?`. Nếu executeUpdate trả 0 dòng thì BO báo 403. Không tin ID từ form |
| Tài khoản khóa | Không đăng nhập được. Tin bị ẩn công khai. AuthFilter kiểm tra lại status mỗi request vào `/user/*`, `/admin/*` để khóa có hiệu lực ngay |
| Quy tắc xóa | users→rooms **RESTRICT** (dùng khóa, không xóa user) · rooms→images/favorites/room_amenities **CASCADE** (xóa cả file ảnh trên đĩa) · areas→rooms **RESTRICT** · amenities→room_amenities **CASCADE** |
| Admin | Tạo bằng seed, không có form đăng ký admin |
| Mật khẩu | PBKDF2WithHmacSHA256 (JDK) + salt riêng, lưu `salt:hash` `[NC]` |
| Ảnh | Lưu ngoài webapp (đường dẫn cấu hình), phục vụ qua `MediaServlet`. Chỉ jpg/png/webp, ≤5MB, kiểm tra magic bytes, đổi tên UUID, tối đa 5 ảnh/tin |
| Encoding | utf8mb4 + `CharacterEncodingFilter` + `pageEncoding="UTF-8"` |

### 4.4 Dữ liệu demo (seed)

- 1 Admin, 3 User (trong đó 1 bị khóa).
- 6–7 khu vực, 8 tiện nghi.
- ~30 tin gồm: 20 đã duyệt còn phòng, 4 đã cho thuê, 4 chờ duyệt, 2 bị từ chối. Mỗi tin đã duyệt có ≥2 ảnh.
- Mật khẩu seed được sinh bằng chính hàm băm của project (một tool nhỏ trong `util`).

---

## 5. Sitemap, wireframe, UI/UX

### 5.1 Sitemap

```mermaid
flowchart TD
  H[Trang chủ] --> L[Danh sách/Tìm kiếm] --> D[Chi tiết phòng]
  H --> LG[Đăng nhập] --> RG[Đăng ký]
  D -->|User| FV[Yêu thích]
  subgraph User
    P[Hồ sơ]
    MR[Tin của tôi] --> RF[Đăng/Sửa tin] --> IM[Quản lý ảnh]
    FV
  end
  subgraph Admin
    DB1[Dashboard] --> AU[Người dùng]
    DB1 --> AR[Duyệt/Quản lý tin]
    DB1 --> AC[Khu vực + Tiện nghi]
  end
```

### 5.2 Wireframe (rút gọn)

```
TRANG CHỦ
┌──────────────────────────────────────────────┐
│ Logo TroFinder   Phòng trọ  Yêu thích  [Đăng nhập] │
├──────────────────────────────────────────────┤
│   Tìm phòng trọ gần trường của bạn           │
│  [ Từ khóa........ ][ Khu vực ▾ ][ Giá ▾ ][Tìm] │
├──────────────────────────────────────────────┤
│  Mới đăng:  [card] [card] [card] [card]      │
│  Khu vực:   [Liên Chiểu] [Thanh Khê] ...     │
└──────────────────────────────────────────────┘

DANH SÁCH
┌─────────────┬────────────────────────────────┐
│ BỘ LỌC      │ 23 kết quả      Sắp xếp: [Mới ▾]│
│ Từ khóa     │ ┌──────┐ ┌──────┐ ┌──────┐     │
│ Khu vực     │ │ ảnh  │ │ ảnh  │ │ ảnh  │     │
│ Giá min/max │ │ giá  │ │ giá  │ │ giá  │     │
│ Diện tích   │ │ m²,KV│ │ m²,KV│ │ m²,KV│     │
│ Tiện nghi ☐ │ └──────┘ └──────┘ └──────┘     │
│ [Áp dụng]   │      « 1 2 3 4 »                │
└─────────────┴────────────────────────────────┘

CHI TIẾT
┌──────────────────────┬─────────────────────┐
│ Ảnh chính + thumbnails│ Giá/tháng, Diện tích│
│ Mô tả                 │ Khu vực, Địa chỉ    │
│ Tiện nghi (badge)     │ Liên hệ: 09xx***    │
│                       │ [♡ Lưu] [Gọi]       │
└──────────────────────┴─────────────────────┘

TIN CỦA TÔI (bảng)
 Ảnh | Tiêu đề | Giá | Duyệt (badge) | Phòng (còn/đã thuê) | [Sửa][Xóa][Đổi trạng thái]

ADMIN DASHBOARD
 [Tổng user][Tin chờ duyệt][Tin đã duyệt][Tin đã thuê]
 [Biểu đồ tin theo khu vực]  [Biểu đồ tin theo tháng]
 Bảng "Tin chờ duyệt" → [Xem][Duyệt][Từ chối]
```

### 5.3 Design system

| Thành phần | Đề xuất |
|---|---|
| Màu chính | Teal `#0F766E` (hover `#115E59`), điểm nhấn Amber `#F59E0B` |
| Trung tính | Nền `#F8FAFC`, chữ `#0F172A`, viền `#E2E8F0`, chữ phụ `#475569` |
| Trạng thái | Success `#16A34A`, Warning `#D97706`, Danger `#DC2626`, Info `#2563EB` |
| Font | Be Vietnam Pro hoặc Inter (hỗ trợ tiếng Việt). **Host file font trong `assets/`** để demo không cần Internet |
| Spacing/Radius | Thang 4/8/12/16/24/32/48 px · bo 8px (input), 12px (card) · bóng nhẹ |
| Breakpoint | 640 / 1024 px. Danh sách: 1 → 2 → 3 cột |
| Component JSP include | `header`, `footer`, `alert` (success/error), `pagination`, `room-card`, `status-badge`, `empty-state`, `confirm-delete` |
| Trạng thái UI | Empty ("Không tìm thấy, thử bỏ bớt bộ lọc"), validation inline, success sau PRG (flash), error page 403/404/500 |

Tránh gradient lòe loẹt, hiệu ứng thừa, icon emoji tràn lan. Ưu tiên khoảng trắng và phân cấp chữ rõ.

---

## 6. Route, Servlet, BO, DAO, JSP và contract

### 6.1 Route/Servlet

| Method + URL | Servlet | View/Kết quả | Quyền | Owner |
|---|---|---|---|---|
| GET `/home` | HomeServlet | `public/home.jsp` | Guest+ | A |
| GET `/rooms` | RoomSearchServlet | `public/rooms.jsp` | Guest+ | A |
| GET `/room?id=` | RoomDetailServlet | `public/room-detail.jsp` | Guest+ | A |
| GET/POST `/login` | LoginServlet | `public/login.jsp` | Guest | A |
| GET/POST `/register` | RegisterServlet | `public/register.jsp` | Guest | A |
| POST `/logout` | LogoutServlet | redirect `/home` | User, Admin | A |
| GET `/media?f=` | MediaServlet | stream ảnh | Guest+ | B |
| GET/POST `/user/profile` | ProfileServlet | `user/profile.jsp` | User | B |
| GET `/user/rooms` · POST `/user/rooms/delete`, `/user/rooms/availability` | MyRoomsServlet | `user/my-rooms.jsp` | User | B |
| GET/POST `/user/rooms/create`, `/user/rooms/edit` | RoomFormServlet | `user/room-form.jsp` | User | B |
| POST `/user/rooms/images/delete`, `/cover` | RoomImageServlet | redirect | User | B |
| GET `/user/favorites` · POST `/user/favorites/toggle` | FavoriteServlet | `user/favorites.jsp` | User | B |
| GET `/admin/dashboard` | DashboardServlet | `admin/dashboard.jsp` | Admin | C |
| GET `/admin/users` · POST `/admin/users/lock`, `/unlock` | AdminUserServlet | `admin/users.jsp` | Admin | C |
| GET `/admin/rooms` · POST `/approve`, `/reject`, `/delete` | AdminRoomServlet | `admin/rooms.jsp` | Admin | C |
| GET/POST `/admin/catalog/*` (khu vực + tiện nghi CRUD) | CatalogServlet | `admin/catalog.jsp` | Admin | C |

**Filter (owner A):** `CharacterEncodingFilter` (`/*`), `AuthFilter` (`/user/*`, `/admin/*`; kiểm tra đăng nhập, role, status), `CsrfFilter` (mọi POST).

### 6.2 BO/DAO/Bean

| Owner | BO | DAO | Nghiệp vụ chính |
|---|---|---|---|
| A | `AuthBO` | `AuthDAO` | Đăng ký (trùng email, độ mạnh mật khẩu), đăng nhập, hash |
| A | `PublicRoomBO` | `PublicRoomDAO` | search, count, findPublicById, latest, điều kiện hiển thị công khai |
| B | `ProfileBO` | `ProfileDAO` | Cập nhật hồ sơ, đổi mật khẩu |
| B | `MyRoomBO` | `MyRoomDAO` | create/update/delete/list của owner, đổi availability, rule PENDING |
| B | `RoomImageBO` | `RoomImageDAO` | Validate + lưu/xóa ảnh, ảnh bìa |
| B | `FavoriteBO` | `FavoriteDAO` | toggle, list |
| C | `AdminUserBO` | `AdminUserDAO` | list/search user, khóa/mở (không tự khóa mình) |
| C | `AdminRoomBO` | `AdminRoomDAO` | list theo trạng thái, approve/reject (bắt buộc lý do), delete |
| C | `CatalogBO` | `CatalogDAO` | CRUD khu vực + tiện nghi (chặn xóa khu vực đang dùng) |
| C | `StatsBO` | `StatsDAO` | Đếm, GROUP BY khu vực/tháng |

**Bean (owner A, đóng băng sau Phase 1):** `UserBean`, `RoomBean`, `RoomImageBean`, `AreaBean`, `AmenityBean`, `RoomFilterBean`, `PageResult`. Không có `FavoriteBean` (chỉ cần id), không DTO riêng.

**Bàn giao:** `CatalogDAO.findAllAreas()` và `findAllAmenities()` do A viết bản đọc ở Phase 1, sau đó chuyển sang C. A và B chỉ gọi hai hàm này.

### 6.3 Contract chính

| Hạng mục | Quy ước |
|---|---|
| Session | `loggedUser` = `UserBean` (không chứa hash). Flash message: `flashSuccess`, `flashError` (đọc rồi xóa) |
| Request attribute (list) | `rooms`, `page` (PageResult: items, pageNo, pageSize, total), `filter`, `areas`, `amenities` |
| Request attribute (form) | `room`, `fieldErrors` (Map tên-trường → lỗi), `areas`, `amenities` |
| CSRF | Hidden input `csrfToken`, helper `CsrfUtil`, lỗi → 403 |
| Sắp xếp | Tham số `sort` ∈ {`newest`, `price_asc`, `price_desc`, `area_desc`}. Whitelist trong BO, không nối chuỗi vào SQL |
| Phân trang | `page` mặc định 1, pageSize 9 |
| Lỗi nghiệp vụ | BO ném `BusinessException(message)`. Servlet bắt và đặt `flashError` hoặc `fieldErrors` |
| Kết nối DB | `DBUtil.getConnection()`; cấu hình trong `db.properties` (gitignore) + `db.properties.example` |
| Chữ ký ví dụ | `PageResult PublicRoomBO.search(RoomFilterBean f)` · `int MyRoomBO.create(int ownerId, RoomBean r, int[] amenityIds, List<Part> images)` · `void AdminRoomBO.reject(int roomId, String reason)` |

Thay đổi contract phải qua PR gắn nhãn `contract-change` và cả 3 người duyệt.

### 6.4 JSP

```
WEB-INF/views/
  layout/   header.jsp footer.jsp alert.jsp pagination.jsp room-card.jsp status-badge.jsp
  public/   home.jsp rooms.jsp room-detail.jsp login.jsp register.jsp
  user/     profile.jsp my-rooms.jsp room-form.jsp favorites.jsp
  admin/    dashboard.jsp users.jsp rooms.jsp catalog.jsp
  error/    403.jsp 404.jsp 500.jsp
```

---

## 7. Phân công 40/30/30 (WBS + Story Points)

Story Points chỉ để ước lượng độ phức tạp tương đối, không phải số giờ.

| ID | Công việc (end-to-end) | SP |
|---|---|---|
| **A: System Core & Search** | | **60** |
| A1 | Skeleton Maven, Tomcat chạy được, `DBUtil`, cấu hình | 5 |
| A2 | Schema + seed + script chạy lại | 5 |
| A3 | Auth: register/login/logout, PBKDF2, session | 8 |
| A4 | Filters: encoding, auth/role/status, CSRF | 5 |
| A5 | Layout JSP include + CSS nền (design system) | 5 |
| A6 | Tìm kiếm + lọc + sắp xếp + phân trang (SQL động, PreparedStatement) | 13 |
| A7 | Trang chủ + danh sách + card | 5 |
| A8 | Chi tiết phòng, che SĐT với Guest | 5 |
| A9 | Tích hợp, quản lý GitHub, build WAR, thử deploy máy khác | 5 |
| A10 | Test + báo cáo phần A | 4 |
| **B: User & Room Management** | | **45** |
| B1 | Hồ sơ + đổi mật khẩu | 5 |
| B2 | Đăng tin (form, validate client/server, tiện nghi) | 8 |
| B3 | Sửa/xóa tin + ownership + rule quay về PENDING | 8 |
| B4 | Tin của tôi + theo dõi trạng thái + đổi availability | 5 |
| B5 | Upload/quản lý ảnh + MediaServlet + validate file | 10 |
| B6 | Yêu thích (AJAX là COULD) | 5 |
| B7 | Test + báo cáo phần B | 4 |
| **C: Admin & Moderation** | | **45** |
| C1 | Admin layout + Dashboard số liệu + Chart.js | 8 |
| C2 | Quản lý user (tìm, khóa/mở) | 8 |
| C3 | Duyệt/từ chối/xóa tin (lý do từ chối) | 10 |
| C4 | CRUD khu vực (quy tắc RESTRICT) | 5 |
| C5 | CRUD tiện nghi | 3 |
| C6 | Truy vấn thống kê (GROUP BY) | 5 |
| C7 | Test + báo cáo phần C | 6 |

**Tổng 150 SP: A 60 (40%) · B 45 (30%) · C 45 (30%).**

**Phản biện:**
- A giữ hạ tầng và tích hợp (phần ít thấy khi chấm) nhưng đổi lại sở hữu tìm kiếm (13 SP, nhiều nội dung kỹ thuật để bảo vệ). 40% là hợp lý **với điều kiện** A không phải sửa lỗi hộ B/C.
- B có rủi ro kỹ thuật cao nhất (upload) và nằm trên đường demo. Nếu B5 chậm, tạm cho 1 ảnh, nhiều ảnh dời sang SHOULD.
- C nhẹ về rủi ro nhưng dễ thành copy-paste CRUD, nên logic duyệt/khóa/thống kê phải có nghiệp vụ thực sự.
- Nếu thực tế lệch, điều chỉnh bằng cách chuyển C5/C6 ↔ A8/B6, không chuyển module.

**Quy tắc sở hữu file:**

| Loại | Owner | Cách sửa |
|---|---|---|
| `pom.xml`, `database/schema.sql`, `filter/`, `util/`, `model/bean/*`, `layout/*`, `common.css/js` | A | Người khác tạo PR hoặc nhờ A |
| Servlet/BO/DAO/JSP/CSS/JS của module | Chủ module | Chỉ chủ module sửa |
| `docs/MODULE_CONTRACTS.md` | A | Qua PR `contract-change` |
| Thay đổi DB | A | Thêm file `database/changes/NNN_mota.sql`, không sửa seed cũ |

Mỗi người chịu trách nhiệm end-to-end: Servlet, BO, DAO, JSP, test, báo cáo của module mình. Công bằng dựa trên WBS/SP, không dựa trên số dòng code hay số commit.

---

## 8. Roadmap triển khai song song

Chưa biết deadline nên dùng giai đoạn tương đối.

| Giai đoạn | A | B | C | Điều kiện nghiệm thu |
|---|---|---|---|---|
| **P1 Nền tảng** | A1–A5 + stub `CatalogDAO` | Đọc contract, dựng mockup form/bảng | Đọc contract, dựng mockup admin | `mvn package` ra WAR, deploy Tomcat, đăng nhập được seed admin/user, đúng role chuyển hướng, contract được cả nhóm ký |
| **P2 Module song song** | A6–A8 | B1–B6 | C1–C6 | Mỗi module chạy riêng với DB thật, tự test checklist module |
| **P3 Tích hợp** | A9, ghép nhánh | Sửa lỗi liên module | Sửa lỗi liên module | Chạy được trọn luồng demo trên DB thật |
| **P4 Bảo mật, test, giao diện** | Test CSRF/XSS/phân quyền | Test upload, ownership | Test duyệt, khóa | Test plan thực thi đủ, responsive ổn |
| **P5 Báo cáo, demo, bảo vệ** | Báo cáo A, deploy máy khác | Báo cáo B | Báo cáo C | Demo trơn tru, mỗi người trả lời được câu hỏi module mình |

**Dependency chính:**
- P1 (A) chặn B và C, nên giữ P1 ngắn và cho B/C làm mockup song song.
- C3 phụ thuộc B2 (phải có tin để duyệt); dùng seed để C không phải chờ.
- A6 phụ thuộc seed.

---

## 9. GitHub và phối hợp AI

**GitHub:**
- `main` luôn build được. Nhánh `feature/<module>-<mô-tả>` (vd. `feature/search-filter`). Không push thẳng `main`.
- Mỗi PR có người khác trong nhóm review, mô tả: module, AI nào hỗ trợ, ai đã test.
- `CODEOWNERS` theo bảng sở hữu file. `db.properties`, thư mục upload, `target/` nằm trong `.gitignore`.
- Merge `main` vào nhánh mình trước khi tạo PR.

**Phối hợp AI:**

| Công cụ | Phạm vi | Không làm |
|---|---|---|
| ChatGPT | Giám sát, phản biện, QA | Sửa source trực tiếp |
| Claude | Kiến trúc, review độc lập | Sửa file ngoài module được giao |
| Codex | Servlet, BO, DAO, Bean, SQL | JSP/CSS |
| Antigravity | JSP, HTML, CSS, JS | SQL/DAO |

Mỗi phiên AI phải đọc `README.md`, `AGENTS.md`, `docs/MODULE_CONTRACTS.md` và chỉ làm trên nhánh của người phụ trách, một AI một module tại một thời điểm. Người phụ trách phải hiểu và chạy thử được mọi đoạn code AI viết.

**Tài liệu:** giữ 8 file (`README.md`, `AGENTS.md`, `CLAUDE.md`, `PROJECT_TREE.md`, `docs/PROJECT_DESIGN.md`, `docs/TEAM_ASSIGNMENT.md`, `docs/MODULE_CONTRACTS.md`, `docs/TEST_PLAN.md`), nhưng `CLAUDE.md` chỉ là một dòng trỏ tới `AGENTS.md` (nguồn duy nhất cho quy tắc AI). `PROJECT_TREE.md` cập nhật trong cùng PR khi thêm/xóa file.

---

## 10. Test plan, rủi ro, demo, câu hỏi bảo vệ

### 10.1 Test (chưa thực thi, không ghi PASS)

| # | Test | Kỳ vọng |
|---|---|---|
| T1 | Đăng ký email trùng/mật khẩu yếu | Từ chối, báo lỗi |
| T2 | Đăng nhập sai/đúng/bị khóa | Báo lỗi/vào được/chặn |
| T3 | Guest vào `/user/*`, `/admin/*` | Chuyển login hoặc 403 |
| T4 | User vào `/admin/*` | 403 |
| T5 | User A sửa/xóa tin của B (sửa id trên URL/form) | 403, không thay đổi DB |
| T6 | Tin PENDING/REJECTED | Không xuất hiện ở danh sách, chi tiết (Guest) |
| T7 | Tin của user bị khóa | Ẩn công khai |
| T8 | Tìm kết hợp từ khóa + giá + diện tích + khu vực + tiện nghi + sort + trang | Kết quả đúng, đếm khớp |
| T9 | Nhập `' OR 1=1 --` vào từ khóa/login | Không lỗi SQL, không lộ dữ liệu |
| T10 | Nhập `<script>` vào tiêu đề/mô tả | Hiển thị dạng text, không chạy |
| T11 | POST thiếu/sai CSRF token | 403 |
| T12 | Upload .exe đổi đuôi .jpg, file >5MB, >5 ảnh | Từ chối |
| T13 | Sửa tin đã duyệt | Về PENDING, biến mất khỏi công khai |
| T14 | Xóa khu vực đang có tin | Bị chặn |
| T15 | Tắt DB khi đang chạy | Trang lỗi thân thiện, không lộ stack trace |
| T16 | Thu nhỏ màn hình 360/768/1280 | Layout không vỡ |
| T17 | Clone repo máy khác, build, deploy | Chạy được theo README |

### 10.2 Rủi ro

| Rủi ro | Giảm thiểu |
|---|---|
| javax/jakarta không khớp Tomcat | Xác minh ở P1, chốt trong README |
| P1 trễ làm chặn B/C | Giữ P1 nhỏ, B/C làm mockup trước |
| Upload lỗi trên máy khác (đường dẫn, quyền) | Đường dẫn cấu hình, hướng dẫn trong README, test T17 |
| Xung đột merge ở file chung | Quy tắc sở hữu file, `CODEOWNERS` |
| AI sinh code lệch kiến trúc | `AGENTS.md`, review PR bắt buộc |
| Quá tải vì thêm tính năng | Cắt theo MoSCoW, WON'T cố định |
| Seed/demo hỏng giờ chót | Script reset DB một lệnh, rehearsal trước |
| Mất font/CDN khi demo | Host font và Chart.js cục bộ |

### 10.3 Chiến lược demo (database thật)

Reset DB bằng script → **User đăng tin** (có ảnh) → thấy "Chờ duyệt" → **Admin duyệt** (dashboard cập nhật) → **Guest tìm kiếm** kết hợp lọc → xem chi tiết → **đăng nhập, lưu yêu thích** → vào "Yêu thích".

Chuẩn bị sẵn kịch bản phụ: tin bị từ chối, user bị khóa, thử sửa tin người khác.

### 10.4 Câu hỏi bảo vệ dự kiến

1. Vì sao BO không đặt trong Servlet, DAO khác BO ở đâu?
2. Forward khác redirect thế nào, vì sao dùng PRG sau POST?
3. PreparedStatement chống SQL Injection ra sao? Câu SQL động của tìm kiếm có an toàn không?
4. Vì sao validate cả client lẫn server?
5. Session lưu gì, vì sao không lưu mật khẩu/hash?
6. Làm sao đảm bảo user không sửa tin của người khác?
7. CSRF là gì, token hoạt động thế nào? XSS được chặn ở đâu?
8. Vì sao tách `approval_status` và `availability`?
9. Vì sao khóa user thay vì xóa? Tin của họ xử lý sao?
10. Ảnh lưu ở đâu, vì sao không để trong webapp?
11. Filter chạy trước hay sau Servlet? Vì sao dùng Filter cho phân quyền?
12. Connection pool để làm gì, dự án dùng chưa?

---

## 11. Tự phản biện và loại bỏ overengineering

**Đã cắt:** Service Layer, DTO/REST/JSON API, front controller tự chế, bảng audit, soft-delete, phân cấp phường/xã, FULLTEXT, đánh giá/bình luận, thư viện pool riêng (bắt đầu bằng `DBUtil` đơn giản), `FavoriteBean`.

**Điểm còn yếu cần theo dõi:**
- Các cặp BO/DAO của C khá mỏng (CRUD); logic duyệt/khóa/thống kê phải thực sự có nghiệp vụ.
- Kiểm tra status mỗi request tốn thêm một truy vấn, chấp nhận được ở quy mô demo.
- DriverManager mỗi request không bền vững; giữ `DBUtil.getConnection()` làm điểm duy nhất để đổi sang DataSource mà không đụng DAO.

---

## 12. Quyết định cần xác nhận trước Phase 1

| # | Quyết định | Đề xuất mặc định |
|---|---|---|
| 1 | Phiên bản Java, Tomcat, MySQL/MariaDB và javax vs jakarta (xem `pom.xml` CNWebUserMVC) | Dùng đúng bộ đã chạy thành công |
| 2 | Thầy cho phép JSTL, Filter, `@MultipartConfig`, `@WebServlet`? | Dùng; nếu không, chuyển sang `web.xml`/Scriptlet có escape |
| 3 | Phạm vi khu vực (thành phố/quận nào) và nguồn danh sách | Quận/huyện Đà Nẵng, quản trị được qua Admin |
| 4 | Deadline, rubric, định dạng báo cáo, số buổi demo | Cần cung cấp |
| 5 | Sửa tin đã duyệt → về PENDING | Chấp nhận |
| 6 | Khóa user thay vì xóa user | Chấp nhận |
| 7 | SĐT: che một phần với Guest, đầy đủ khi đăng nhập | Chấp nhận (điểm nhấn cho Auth) |
| 8 | Ảnh lưu ngoài webapp, tối đa 5 ảnh/tin, ≤5MB | Chấp nhận |
| 9 | Băm mật khẩu bằng PBKDF2 của JDK (không thêm thư viện) | Chấp nhận |
| 10 | DBUtil + DriverManager trước, DataSource sau | Chấp nhận |
| 11 | Tỷ lệ 150 SP (60/45/45) và quyền A sở hữu `bean/`, `schema.sql` | Cần cả nhóm đồng ý |
| 12 | Quy tắc review PR chéo | Mỗi PR một người khác duyệt |
