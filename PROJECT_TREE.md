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
│   ├── TEAM_HANDOVER.md           # Bàn giao Eclipse/XAMPP và giao diện Antigravity
│   └── TEST_PLAN.md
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
    │   └── webapp/WEB-INF/
    │       ├── views/
    │       │   ├── auth/account-check.jsp
    │       │   ├── error/status.jsp
    │       │   └── public/
    │       │       ├── home.jsp
    │       │       ├── login.jsp
    │       │       └── register.jsp
    │       └── web.xml
    └── test/java/vn/trofinder/
        ├── model/bean/SharedBeansTest.java
        ├── model/bo/auth/AuthBOTest.java
        └── util/PasswordUtilTest.java
```

`target/` chứa WAR do Maven tạo. `runtime/` chứa công cụ, instance thử nghiệm và bản gốc của log đã lọc đường dẫn. Cả hai được Git ignore, cùng với `config/db.properties`, workspace Eclipse, metadata dự án và launch/server config local. Danh sách 68 file baseline nằm tại [baseline-files.txt](qa/TASK-002/baseline-files.txt).

A giữ schema, config mẫu, Maven, filter, util, Bean, auth, API đọc `model.*.catalog` và tài liệu dùng chung. B sẽ thêm các package User. C sở hữu `controller.admin.DashboardServlet` hiện có và sẽ thêm các package admin còn lại cùng nghiệp vụ ghi catalog.
