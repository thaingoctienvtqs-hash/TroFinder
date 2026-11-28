# TASK-008 & TASK-008-F — TroFinder Commercial Public UI QA Report

- **Branch:** `feature/public-ui` (branched from `origin/develop` at `2deece1c5b3bf77c383cb0e23ea7cd64aad22b8d`)
- **Dataset:** Isolated disposable MariaDB 10.4.32 + Tomcat 10.1.61 (`schema.sql`, `seed.sql`, and `qa/TASK-007/fixture.sql` for multi-page/amenity/image-metadata coverage)
- **Verification Status:** `BUILD SUCCESS` (8 unit tests, 0 failures) · `Verify-Foundation.ps1 -ModuleA` (`exit 0`, 68 PASS lines) · Live Chromium & CDP verification (`360px`, `390px`, `768px`, `1024px`, `1440px`, plus JS-disabled & Clipboard failure states). Acceptance pending Supervisor review.

## 1. Automated Verification Summary

- `mvn -B -ntp clean verify`: `8` unit tests (`SharedBeansTest`, `AuthBOTest`, `ContactPhoneTest`, `PasswordUtilTest`), `0` failures, `0` errors, `0` skipped. Packaged `trofinder.war` cleanly. (See [build.txt](build.txt))
- `node --check src/main/webapp/assets/js/public.js`: `exit 0`.
- `scripts/Verify-Foundation.ps1 -ModuleA`: `exit 0` with all Foundation checks (39 PASS lines) and all Module A checks (`A07-01` .. `A07-29`, 29 PASS lines) passing cleanly (`PASS_LINES=68`). (See [runtime.txt](runtime.txt))
- Zero backend Java, SQL schema/seed, `pom.xml`, `web.xml`, `AuthFilter`, or `CsrfFilter` files modified.

## 2. Scope Implemented (Including TASK-008-F Polish)

- **Shared Navigation & Assets:**
  - `src/main/webapp/WEB-INF/views/layout/head.jsp`: conditionally loads `/assets/css/public.css` only when `requestScope.usePublicCss` is set (preserving Login/Register/User/Admin CSS unchanged).
  - `src/main/webapp/WEB-INF/views/layout/header.jsp`: added `Tìm phòng trọ` (`/rooms`) with dynamic `is-active` and `aria-current="page"`.
  - `src/main/webapp/WEB-INF/views/layout/footer.jsp`: end-user support links and commercial TroFinder copy without academic project jargon.
  - `src/main/webapp/assets/css/public.css` & `src/main/webapp/assets/js/public.js`: dedicated commercial styles (`tabular-nums`, refined sidebar spacing, chip hover feedback, progressive drawer visibility timing) and vanilla JS (price preset pills without highlighting idle `"Tất cả mức giá"`, auto-submit sort dropdown, progressive filter drawer, phone copy with strict error feedback).
- **Public Views & Tags (`session="false"` preserved):**
  - `home.jsp`: search-first hero (`keyword` `maxlength="255"`, `areaId`, `minPrice`, `maxPrice`, quick price presets), real area cards from `${areas}`, latest 6 rooms with `vi-VN` formatting, and renter benefits strip.
  - `rooms.jsp`: 2-col desktop layout (`296px` sticky filter sidebar + horizontal list feed), `keyword` `maxlength="255"`, `<fmt:setLocale value="vi_VN"/>` formatting on active filter chips while preserving raw `<input>`/`<c:param>` values (e.g. `1700000`, `28.5`), individual `×` removal links preserving remaining filters, progressive inline filter fallback when JS fails/is disabled on `<1024px`, and accessible off-canvas drawer when JS is active.
  - `room-detail.jsp`: breadcrumb, 2-col layout with natural renter-focused image metadata notice (`"Tin đăng có X ảnh đính kèm từ chủ trọ..."`, preserving exact `"Chưa có ảnh."` when empty and zero `/media` requests), `vi-VN` metric & spec formatting, sticky owner/contact sidebar enforcing Guest/Admin masking (`data-tf-contact-phone="masked"`, zero `tel:` links) vs Active User full phone (`tel:` link + copy button with live success/error feedback `#tf-copy-phone-status`), safety checklist, and mobile sticky CTA bar.
  - `room-card.tag` & `search-page-link.tag`: grid/row layouts, `vi-VN` price & area formatting (`1.820.000 đ/tháng`, `28,5 m²`), and pagination preserving `page` first plus all filter params.

## 3. Browser, Accessibility & Progressive Enhancement Verification Matrix

| Scenario / Check | Viewport(s) | Observed Result |
|---|---|---|
| Home Search-First, `maxlength="255"`, Idle/Active Price Presets, `vi-VN` Cards | `1440x900`, `360x780` | PASS — `#home-keyword` `maxlength="255"`, `"Tất cả mức giá"` stays outline when idle, `minPrice`/`maxPrice` update cleanly, cards show `1.820.000 đ/tháng` / `27 m²`, 0 overflow |
| `/rooms` Default 2-Col List, Sorting (`price_asc`), Page 2 | `1440x900` | PASS — 14 total, 9 on page 1, single `sort` param, `?page=2&sort=price_asc` renders 5 remaining rooms |
| Combined Filter, `vi-VN` Chips, Individual `×` Chip Links, Raw Inputs | `1440x900` | PASS — `#filter-keyword` `maxlength="255"`, `#filter-min-price="1700000"`, `#filter-max-area="28.5"` unchanged; all 9 chips displayed `vi-VN`; removing `Giá từ` and `Chỗ để xe` individually returned HTTP 200 preserving remaining params |
| Progressive Enhancement Without JS on `/rooms` (CDP `setScriptExecutionDisabled`) | `360x780` | PASS — `.tf-pub-filter-ready` absent, trigger/close buttons hidden (`none`), `#tf-filter-drawer` rendered `static` + `visible` (`scrollWidth === 360`), HTML `GET` submit filtered to `12` rooms cleanly |
| Mobile Filter Drawer Focus, Trap & Desktop/Mobile Transitions | `390x844` <-> `1440x900` | PASS — Instant open focus on `[data-tf-filter-close]:focus`, `Tab` x4 & `Shift+Tab` x4 trapped cleanly; `390->1440` moves focus to `#filter-keyword:focus`; `1440->390` sets `inert` + `aria-hidden="true"` and moves focus to `[data-tf-filter-toggle]:focus` |
| Empty (`khongtontai99999`), Out-of-Range (`page=99`), RENTED Opt-in (`id=3`) | `1440x900` | PASS — Distinct states verified (`0 phòng phù hợp`, `Trang 99 không có dữ liệu`, `Đã cho thuê` amber badge) |
| Room Detail Media Copy, `vi-VN` Metrics/Specs & Contact Phone Rules | `1440x900`, `390x844` | PASS — `id=19` shows `"Chưa có ảnh."` & `000****` (0 `tel:`); `id=8` shows natural 3-image notice (`0` `/media`), `1.700.000 đ/tháng`, `28,5 m²`; Active User sees full `0900000041` + `tel:`; Admin masked (`090****`, 0 `tel:`) |
| Phone Copy Success & Clipboard Failure UI Feedback (Live + CDP Override) | `1440x900` | PASS — Normal click sets `is-copied` (`"Đã sao chép số"`); simulated `clipboard.writeText` rejection + `execCommand=false` sets `is-copy-failed` (`"Không sao chép được"`) and `.is-error` helper text (zero false success) |
| Foundation Regression (`/login`, `/register`, `/user/account`, `/admin/dashboard`, 404) | `1440x900` | PASS — Zero layout regression, zero console errors |

## 4. BEFORE / AFTER Screenshots

All screenshots under `qa/TASK-008/screenshots/` were refreshed against the final `TASK-008-F` build:

- `before-home-desktop.png`, `before-rooms-desktop.png`, `before-rooms-mobile-360.png`, `before-detail-desktop.png`
- `after-home-desktop.png`, `after-home-mobile-360.png`
- `after-rooms-desktop.png`, `after-rooms-filtered.png`, `after-rooms-mobile-360.png`, `after-rooms-mobile-drawer.png`
- `after-detail-guest-desktop.png`, `after-detail-user-desktop.png`, `after-detail-mobile-390.png`
