# Cây thư mục TroFinder

```text
TroFinder/
├── .gitignore
├── AGENTS.md
├── CLAUDE.md
├── PROJECT_DESIGN.md              # Thiết kế gốc của Claude
├── PROJECT_TREE.md
├── README.md
├── pom.xml
├── config/
│   ├── db.properties.example
│   └── media.properties.example
├── database/
│   ├── schema.sql
│   ├── seed.sql
│   └── migrations/002_restrict_amenity_delete.sql
├── docs/
│   ├── MODULE_CONTRACTS.md        # Contract A/B/C và trạng thái triển khai
│   ├── INSTALLATION.md            # Java/MariaDB/Tomcat, Eclipse và WAR
│   ├── USER_GUIDE.md               # Guest, User, Admin
│   ├── SYSTEM_OVERVIEW.md          # MVC, ERD, phạm vi và luồng nghiệp vụ
│   ├── DEMO_DATA.md                # Quy trình tách và xuất demo
│   ├── PROJECT_DESIGN.md          # Rà soát TASK-001
│   ├── TEAM_ASSIGNMENT.md         # WBS và hướng dẫn riêng A/B/C
│   ├── TEAM_HANDOVER.md           # Setup local, bàn giao UI và thứ tự tích hợp
│   ├── TEST_PLAN.md
│   └── UI_PRODUCT_DIRECTION.md    # Khảo sát tham khảo và định hướng bố cục Module A/B/C
├── qa/TASK-001/
│   ├── FoundationCheck.java
│   ├── build.txt
│   ├── environment.md
│   ├── git.txt
│   └── runtime.txt
├── qa/TASK-001-F/
│   ├── README.md
│   ├── build.txt
│   ├── changes.txt
│   ├── portability.txt
│   ├── runtime.txt
│   └── ui-compatibility.txt
├── qa/TASK-002/
│   ├── LocalSmoke.java
│   ├── README.md
│   ├── baseline-files.txt
│   ├── eclipse-wtp.txt
│   ├── http-smoke.txt
│   ├── jdbc.txt
│   └── sql.txt
├── qa/TASK-004/
│   ├── README.md
│   ├── build.txt
│   ├── runtime.txt
│   └── screenshots/               # Ảnh trước/sau desktop và mobile (đã lọc secret)
├── qa/TASK-007/
│   ├── PublicRoomCheck.java
│   ├── fixture.sql
│   ├── README.md
│   └── runtime.txt
├── qa/TASK-008/
│   ├── build.txt
│   ├── README.md
│   ├── runtime.txt
│   └── screenshots/               # Ảnh trước/sau desktop và mobile TASK-008
├── qa/TASK-009/
│   ├── ModuleBCheck.java
│   ├── fault-fixture.sql
│   ├── README.md
│   └── runtime.txt
├── qa/TASK-009-F/
│   ├── README.md
│   ├── SharedMediaCheck.java
│   ├── StorageRootCheck.java
│   ├── shared.txt
│   └── module-b.txt
├── qa/TASK-010A/
│   ├── FavoriteViewProbe.java   # Chỉ cài vào bản sao WAR để kiểm thử
│   ├── PublicFavoriteCheck.java
│   ├── README.md
│   └── runtime.txt
├── qa/TASK-010B/
│   ├── browser/                   # Script Chrome CDP có tham số độc lập máy để tái lập kiểm thử
│   ├── README.md
│   ├── build.txt
│   ├── runtime.txt
│   └── screenshots/               # Ảnh trước/sau TASK-010B desktop và mobile (đã lọc secret)
├── qa/TASK-012A/
│   ├── AdminCheck.java            # Kiểm thử HTTP, JDBC và tranh chấp Admin
│   ├── fixture.sql
│   ├── README.md
│   ├── build.txt
│   └── runtime.txt
├── qa/TASK-012B/
│   ├── browser/                   # Script Chrome CDP độc lập máy cho UI Admin & E2E
│   ├── README.md
│   ├── build.txt
│   ├── runtime.txt
│   └── screenshots/               # Ảnh BEFORE/AFTER Admin desktop và mobile (đã lọc secret)
├── qa/TASK-013/
│   ├── verify-integration.mjs    # HTTP, đối chiếu SQL và tệp ảnh trên instance cô lập
│   ├── README.md
│   ├── build.txt
│   └── runtime.txt
├── qa/TASK-015/
│   ├── browser/                  # Bộ Browser QA tái lập (CDP, fixtures, drag-drop/fallback/5-limit/responsive)
│   ├── screenshots/              # Ảnh BEFORE/AFTER Upload, Auth và Workspace (đã lọc secret)
│   ├── README.md
│   ├── build.txt
│   └── runtime.txt
├── qa/TASK-016/
│   ├── README.md
│   └── verify-delivery.mjs         # Smoke từ seed cho WAR trong gói hoặc WAR rebuild
├── scripts/
│   └── Verify-Foundation.ps1
└── src/
    ├── main/
    │   ├── java/vn/trofinder/
    │   │   ├── controller/
    │   │   │   ├── admin/        # DashboardServlet, AdminUserServlet, AdminRoomServlet, AdminCatalogServlet, AdminView
    │   │   │   ├── auth/
    │   │   │   │   ├── AccountCheckServlet.java
    │   │   │   │   ├── LoginServlet.java
    │   │   │   │   ├── LogoutServlet.java
    │   │   │   │   └── RegisterServlet.java
    │   │   │   ├── publicroom/
    │   │   │   │   ├── HomeServlet.java
    │   │   │   │   ├── PublicFavoriteView.java
    │   │   │   │   ├── PublicRoomQuery.java
    │   │   │   │   ├── RoomDetailServlet.java
    │   │   │   │   └── RoomSearchServlet.java
    │   │   │   └── user/         # ProfileServlet, MyRoomServlet, MediaServlet, MediaDeployment, FavoriteServlet, UserView
    │   │   ├── filter/
    │   │   │   ├── AuthFilter.java
    │   │   │   ├── CharacterEncodingFilter.java
    │   │   │   └── CsrfFilter.java
    │   │   ├── model/
    │   │   │   ├── bean/          # User, Room, RoomImage, Area, Amenity, RoomFilter, PageResult, RoomCard, ManagedRoomRow, AdminStats
    │   │   │   ├── bo/admin/      # StatsBO, AdminUserBO, AdminRoomBO, AdminCatalogBO, AdminWrite, AdminException
    │   │   │   ├── bo/auth/AuthBO.java
    │   │   │   ├── bo/catalog/CatalogBO.java
    │   │   │   ├── bo/publicroom/    # PublicRoomBO, ContactPhone
    │   │   │   ├── bo/user/       # ProfileBO, MyRoomBO, RoomImageStore, UserRoomException, FavoriteBO
    │   │   │   ├── dao/admin/     # AdminStatsDAO, AdminUserDAO, AdminRoomDAO, AdminCatalogDAO, AdminSql
    │   │   │   ├── dao/auth/AuthDAO.java
    │   │   │   ├── dao/catalog/CatalogDAO.java
    │   │   │   ├── dao/publicroom/PublicRoomDAO.java  # Search loại số liên hệ trước LIKE
    │   │   │   └── dao/user/      # ProfileDAO, MyRoomDAO, FavoriteDAO
    │   │   └── util/
    │   │       ├── CsrfUtil.java
    │   │       ├── DBUtil.java
    │   │       ├── PasswordUtil.java
    │   │       └── WebUtil.java
    │   └── webapp/
    │       ├── assets/
    │       │   ├── css/
    │       │   │   ├── tokens.css
    │       │   │   ├── common.css
    │       │   │   ├── workspace.css
    │       │   │   ├── public.css
    │       │   │   └── admin-workspace.css
    │       │   ├── images/
    │       │   │   └── favicon.svg
    │       │   └── js/
    │       │       ├── common.js
    │       │       ├── public.js
    │       │       ├── user-workspace.js
    │       │       └── admin-workspace.js
    │       └── WEB-INF/
    │           ├── tags/
    │           │   ├── room-card.tag
    │           │   ├── search-page-link.tag
    │           │   ├── user-page.tag
    │           │   └── user-field-errors.tag
    │           ├── views/
    │           │   ├── admin/     # dashboard, users, rooms, catalog và các JSP fragment
    │           │   ├── auth/account-check.jsp
    │           │   ├── error/status.jsp
    │           │   ├── layout/
    │           │   │   ├── admin-dashboard-shell.jsp
    │           │   │   ├── admin-sidebar.jsp
    │           │   │   ├── alert.jsp
    │           │   │   ├── brand-logo.jsp
    │           │   │   ├── empty-state.jsp
    │           │   │   ├── footer.jsp
    │           │   │   ├── head.jsp
    │           │   │   ├── header.jsp
    │           │   │   ├── user-account-shell.jsp
    │           │   │   ├── user-sidebar.jsp
    │           │   │   └── workspace-topbar.jsp
    │           │   ├── user/      # profile, my-rooms, room-form và favorites
    │           │   └── public/
    │           │       ├── home.jsp
    │           │       ├── login.jsp
    │           │       ├── register.jsp
    │           │       ├── room-detail.jsp
    │           │       └── rooms.jsp
    │           └── web.xml
    └── test/java/vn/trofinder/
        ├── model/bean/SharedBeansTest.java
        ├── model/bo/auth/AuthBOTest.java
        ├── model/bo/publicroom/ContactPhoneTest.java
        └── util/PasswordUtilTest.java
```

`target/` chứa WAR do Maven tạo. `runtime/` và `releases/` chứa công cụ, instance thử nghiệm, bản gốc log và gói review; tất cả đều được Git ignore, cùng với `config/db.properties`, workspace Eclipse, metadata dự án và launch/server config local. Danh sách 68 file baseline nằm tại [baseline-files.txt](qa/TASK-002/baseline-files.txt); trạng thái tích hợp UI Foundation V02 trên `develop` giữ nguyên toàn bộ mã Java/SQL/Maven của baseline và bổ sung lớp View/Assets/QA/UI direction.

## Tệp local và bố cục gói RC1

| Vị trí | Mục đích và phạm vi bàn giao |
|---|---|
| `src/`, `pom.xml` | Mã ứng dụng, unit test và Maven. Có trong ZIP. |
| `database/`, `config/*.example` | Schema, seed, migration và mẫu cài. Có trong ZIP. |
| `docs/`, `scripts/`, `qa/` | Tài liệu, runner và fixture tái lập. QA lịch sử có ảnh chụp giữ ở repo. |
| `dist/trofinder.war` | Chỉ xuất hiện trong gói RC1. Maven xuất WAR ở `target/` trong checkout. |
| `demo-media/` | Thư mục trống trong RC1, tương ứng seed không có metadata ảnh. |
| `delivery/`, `releases/` | ZIP RC1 và các gói review local. |
| `runtime/`, `runtime/tools/` | Kho local, datadir QA, log và công cụ đã tải. |
| `config/db.properties`, Eclipse workspace, `.settings/`, `.metadata/`, Maven cache | Cấu hình hoặc cache thuộc máy cài đặt. |
| `backups/` hoặc backup ở ngoài checkout | Sao lưu local. |

## Vị trí theo module

Bảng ghi phạm vi sở hữu của A/B/C đã tích hợp.

| Chủ | Nhánh dự kiến | Vị trí |
|---|---|---|
| A | `feature/core-search-shared`, `feature/core-search` | A giữ schema, config mẫu, Maven, filter, util, Bean, auth, catalog đọc, layout và asset chung. Phần Search thêm `RoomCardBean`, Servlet trong `controller.publicroom`, BO/DAO trong `model.bo.publicroom` và `model.dao.publicroom`, View trong `WEB-INF/views/public/`. |
| B | `feature/user-room` | `controller.user`, `model.bo.user`, `model.dao.user`, `WEB-INF/views/user/` và asset riêng. B sở hữu `MediaServlet` map `/media`, Favorite và BO xóa tin dùng chung. |
| C | `feature/admin`, `feature/admin-workspace-ui` | `controller.admin`, `model.bo.admin`, `model.dao.admin`, `model.bean.AdminStatsBean`, View trong `WEB-INF/views/admin/`, asset `admin-workspace.css`/`admin-workspace.js` và QA trong `qa/TASK-012A/`, `qa/TASK-012B/`. |

[Hướng dẫn từng module](docs/TEAM_ASSIGNMENT.md) · [Thứ tự tích hợp](docs/TEAM_HANDOVER.md#thứ-tự-tích-hợp)
