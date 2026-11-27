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
│   └── db.properties.example
├── database/
│   ├── schema.sql
│   ├── seed.sql
│   └── migrations/002_restrict_amenity_delete.sql
├── docs/
│   ├── MODULE_CONTRACTS.md
│   ├── PROJECT_DESIGN.md          # Rà soát TASK-001
│   ├── TEAM_ASSIGNMENT.md
│   ├── TEAM_HANDOVER.md           # Bàn giao Eclipse/XAMPP, UI Foundation và GitHub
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
├── scripts/
│   └── Verify-Foundation.ps1
└── src/
    ├── main/
    │   ├── java/vn/trofinder/
    │   │   ├── controller/
    │   │   │   ├── admin/DashboardServlet.java
    │   │   │   ├── auth/
    │   │   │   │   ├── AccountCheckServlet.java
    │   │   │   │   ├── LoginServlet.java
    │   │   │   │   ├── LogoutServlet.java
    │   │   │   │   └── RegisterServlet.java
    │   │   │   └── publicroom/HomeServlet.java
    │   │   ├── filter/
    │   │   │   ├── AuthFilter.java
    │   │   │   ├── CharacterEncodingFilter.java
    │   │   │   └── CsrfFilter.java
    │   │   ├── model/
    │   │   │   ├── bean/          # User, Room, RoomImage, Area, Amenity, RoomFilter, PageResult
    │   │   │   ├── bo/auth/AuthBO.java
    │   │   │   ├── bo/catalog/CatalogBO.java
    │   │   │   ├── dao/auth/AuthDAO.java
    │   │   │   └── dao/catalog/CatalogDAO.java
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
    │       │   │   └── workspace.css
    │       │   ├── images/
    │       │   │   └── favicon.svg
    │       │   └── js/
    │       │       └── common.js
    │       └── WEB-INF/
    │           ├── views/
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
    │           │   └── public/
    │           │       ├── home.jsp
    │           │       ├── login.jsp
    │           │       └── register.jsp
    │           └── web.xml
    └── test/java/vn/trofinder/
        ├── model/bean/SharedBeansTest.java
        ├── model/bo/auth/AuthBOTest.java
        └── util/PasswordUtilTest.java
```

`target/` chứa WAR do Maven tạo. `runtime/` và `releases/` chứa công cụ, instance thử nghiệm, bản gốc log và gói review; tất cả đều được Git ignore, cùng với `config/db.properties`, workspace Eclipse, metadata dự án và launch/server config local. Danh sách 68 file baseline nằm tại [baseline-files.txt](qa/TASK-002/baseline-files.txt); trạng thái tích hợp UI Foundation V02 trên `develop` giữ nguyên toàn bộ mã Java/SQL/Maven của baseline và bổ sung lớp View/Assets/QA/UI direction.

A giữ schema, config mẫu, Maven, filter, util, Bean, auth, API đọc `model.*.catalog`, layout/CSS/JS dùng chung và tài liệu tích hợp. B sẽ phát triển trên `feature/user-room`. C sở hữu `controller.admin.DashboardServlet` hiện có và sẽ phát triển trên `feature/admin`.
