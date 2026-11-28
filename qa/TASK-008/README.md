# TASK-008 — TroFinder Commercial Public UI QA Report

- **Branch:** `feature/public-ui` (branched from `origin/develop` at `2deece1c5b3bf77c383cb0e23ea7cd64aad22b8d`)
- **Dataset:** Isolated disposable MariaDB 10.4.32 + Tomcat 10.1.61 (`schema.sql`, `seed.sql`, and `qa/TASK-007/fixture.sql` for multi-page/amenity/image-metadata coverage)
- **Verification Status:** `BUILD SUCCESS` (8 unit tests, 0 failures) · `Verify-Foundation.ps1 -ModuleA` (`exit 0`, 68 PASS lines) · Live Chromium verification across `360px`, `390px`, `768px`, `1024px`, `1440px`. Acceptance pending Supervisor review.

## 1. Automated Verification Summary

- `mvn -B -ntp clean verify`: `8` unit tests (`SharedBeansTest`, `AuthBOTest`, `ContactPhoneTest`, `PasswordUtilTest`), `0` failures, `0` errors, `0` skipped. Packaged `trofinder.war` cleanly. (See [build.txt](build.txt))
- `scripts/Verify-Foundation.ps1 -ModuleA`: `exit 0` with all Foundation checks (39 PASS lines) and all Module A checks (`A07-01` .. `A07-29`, 29 PASS lines) passing with zero unexpected Tomcat errors. (See [runtime.txt](runtime.txt))
- Zero backend Java, SQL schema/seed, `pom.xml`, `web.xml`, `AuthFilter`, or `CsrfFilter` files modified.

## 2. Scope Implemented

- **Shared Navigation & Styles:**
  - `src/main/webapp/WEB-INF/views/layout/head.jsp`: conditionally loads `/assets/css/public.css` only when `requestScope.usePublicCss` is set (preserving Login/Register/User/Admin CSS unchanged).
  - `src/main/webapp/WEB-INF/views/layout/header.jsp`: added `Tìm phòng trọ` (`/rooms`) navigation item with dynamic `is-active` and `aria-current="page"`.
  - `src/main/webapp/WEB-INF/views/layout/footer.jsp`: replaced academic scope wording (`Phạm vi đồ án`, `Đề tài 14`, `JSP–Servlet MVC`) with end-user support links and commercial TroFinder copy.
  - `src/main/webapp/assets/css/public.css` & `src/main/webapp/assets/js/public.js`: dedicated commercial styles and progressive vanilla JS (price preset buttons, auto-submit sort dropdown, accessible mobile filter drawer with `inert` + keyboard focus trap, and phone copy helper when `showFullContactPhone` is true).
- **Public Views & Tags (`session="false"` preserved):**
  - `WEB-INF/views/public/home.jsp`: search-first hero (`keyword`, `areaId`, `minPrice`, `maxPrice`, quick price preset buttons, advanced filter link), real area explorer grid from `${areas}`, latest 6 room grid cards, and renter benefits section without technical jargon.
  - `WEB-INF/views/public/rooms.jsp`: 2-column desktop layout (`296px` sticky filter sidebar + horizontal list feed), active filter chip bar with per-filter removal links, sort toolbar, distinct empty-result and out-of-range page (`page=99`) states, numbered pagination, and mobile/tablet `<1024px` accessible filter drawer.
  - `WEB-INF/views/public/room-detail.jsp`: breadcrumb navigation, 2-column detail layout with honest media placeholder/metadata state (preserving exact `"Chưa có ảnh."` and zero `/media` requests), 3-metric highlight bar (responsive full-width price row on mobile), overview specs table, sticky owner/contact card honoring Guest/Admin masking (`data-tf-contact-phone="masked"`, zero `tel:` links) vs Active User full phone (`data-tf-contact-phone="full"`, `tel:` link, copy button), safety tips, and mobile sticky bottom CTA bar with footer clearance.
  - `WEB-INF/tags/room-card.tag` & `WEB-INF/tags/search-page-link.tag`: commercial grid/row card variants using `RoomCardBean` fields cleanly (`availability == 'AVAILABLE'`, `descriptionPreview`, `amenities`), plus pagination preserving `page` first and all query filters.

## 3. Browser & Responsive Verification Matrix

| Scenario / Check | Viewport(s) | Observed Result |
|---|---|---|
| Home Search-First, Price Presets, Area Links | `1440x900`, `1024x768`, `768x1024`, `360x780` | PASS — HTTP 200, 0 console/network errors, presets set/clear `minPrice`/`maxPrice`, 0 horizontal overflow |
| `/rooms` Default 2-Col List & Sorting (`price_asc`) + Page 2 | `1440x900` | PASS — 14 total, 9 on page 1, single `sort` param on submit, `?page=2&sort=price_asc` loads 5 remaining rooms |
| Combined Filter, Active Chips (`×`), RENTED Opt-in | `1440x900` | PASS — Active chips strip updates count (`12` -> `15` after removing amenity chip); `?page=2&includeRented=true` renders `id=3` `Đã cho thuê` amber badge |
| Empty Search (`?keyword=khongtontai99999`) & Out-of-Range (`?page=99`) | `1440x900` | PASS — Distinct states (`0 phòng phù hợp` reset CTA; `Trang 99 không có dữ liệu` + `Về trang 1` link) |
| Mobile Filter Drawer (`#tf-filter-drawer`) Accessibility & Resize | `390x844`, `360x780`, `1440->390` | PASS — `inert` + hidden when closed; `role="dialog"` + `aria-modal="true"` when open; focus moves to close button, `Tab`/`Shift+Tab` stay trapped inside drawer, `Escape` closes & restores focus to toggle |
| Room Detail Media Metadata & No-Image States | `1440x900`, `390x844` | PASS — `id=19` & `id=3` show exact `"Chưa có ảnh."`; `id=8` shows `3 ảnh đính kèm` metadata slots (`Ảnh #1..3`) with `0` `/media` requests and `0` `<img>` tags in `<main>` |
| Contact Phone Protection (Guest vs Active User vs Admin) | `1440x900`, `390x844` | PASS — Guest (`000****` / `090****`, Login CTA, `0` `tel:` links); Active User `an@example.test` (`0900000041`, `tel:` + `"Gọi ngay"` + `"Sao chép số điện thoại"` -> `"Đã sao chép số"`); Admin `admin@example.test` (`090****`, calm note, `0` `tel:` links) |
| Mobile Detail Sticky CTA Bar & Footer Clearance | `390x844` | PASS — Fixed bottom bar readable; `.tf-footer` cleared above sticky bar with 0 overlap |
| Foundation Regression Views (`/login`, `/register`, `/user/account`, `/admin/dashboard`, 404) | `1440x900` | PASS — Zero layout regression, zero console errors |

## 4. BEFORE / AFTER Screenshots

All captured PNGs are stored under `qa/TASK-008/screenshots/`:

- `before-home-desktop.png`, `before-rooms-desktop.png`, `before-rooms-mobile-360.png`, `before-detail-desktop.png`
- `after-home-desktop.png`, `after-home-mobile-360.png`
- `after-rooms-desktop.png`, `after-rooms-filtered.png`, `after-rooms-mobile-360.png`, `after-rooms-mobile-drawer.png`
- `after-detail-guest-desktop.png`, `after-detail-user-desktop.png`, `after-detail-mobile-390.png`
