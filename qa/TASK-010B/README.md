# TASK-010B & TASK-010B-F — Premium User Workspace & Public Integration QA Report

- **Branch:** `feature/user-workspace-ui` (branched from `origin/develop` at `200b7bb7241004c5dd9c87e718907f4d3c061bf8`)
- **Dataset:** Isolated disposable MariaDB 10.4.32 + Tomcat 10.1.61 (`schema.sql`, `seed.sql`, `qa/TASK-007/fixture.sql`, `qa/TASK-009/fault-fixture.sql`, plus temporary synthetic JPEG/PNG fixtures generated dynamically outside webroot)
- **Verification Status:** `BUILD SUCCESS` (`8` unit tests, `0` failures) · `Verify-Foundation.ps1 -ModuleB -PublicFavorite enabled` (`exit 0`, `95` PASS lines) · `Verify-Foundation.ps1 -SharedMedia outside` (`exit 0`, `44` PASS lines) · `Verify-Foundation.ps1 -SharedMedia webroot` (`exit 0`, `41` PASS lines) · Live Chrome CDP & No-JS verification including `F01–F04` (`0` console/page errors, `0` horizontal overflow across `360px`–`1440px`). Acceptance pending Supervisor review.

## 1. Automated Verification Summary

- `mvn -B -ntp clean verify`: `8` unit tests (`SharedBeansTest`, `AuthBOTest`, `ContactPhoneTest`, `PasswordUtilTest`), `0` failures, `0` errors, `0` skipped. Packaged `target/trofinder.war` (`143` entries, verified absent QA probes and DB configs). See [build.txt](build.txt).
- `node --check` on `common.js`, `public.js`, `user-workspace.js`, `qa/TASK-010B/browser/cdp.mjs`, and `qa/TASK-010B/browser/verify-e2e.mjs`: `exit 0`.
- `scripts/Verify-Foundation.ps1 -ModuleB -PublicFavorite enabled`: `exit 0` (`39` Foundation PASS + `29` Module A PASS + `5` Public Favorite PASS + `19` Module B PASS + `3` Storage Root PASS = `95` PASS lines; updated `A07-24`/`A07-25`/`A07-26` and `F10A-03` to verify live `/media?id=...` and role-restricted `/user/favorites/toggle` while preserving all security checks). See [runtime.txt](runtime.txt).
- `scripts/Verify-Foundation.ps1 -SharedMedia outside` (`44` PASS lines) and `-SharedMedia webroot` (`41` PASS lines): `exit 0`.

## 2. Scope Implemented (Including TASK-010B-F Polish)

- **Activation (`WEB-INF/web.xml`):** enabled `<context-param>` `publicFavoriteForms=true`.
- **F01 — Upload Preview Consistency (`user-workspace.js`, `room-form.jsp`, `workspace.css`):**
  - `probeInputFilesWritable()` and `syncInputFiles()` verify both `DataTransfer` availability and actual `input.files` assignment + length consistency without silent failure.
  - When `DataTransfer` is unavailable or `input.files` rejects assignment at runtime, the manager switches immediately to native fallback mode (`is-native-fallback`), updates prompt wording without claiming drag-and-drop, syncs previews 1:1 with the real `input.files`, omits fake `Bỏ chọn` removal controls, and alerts the user clearly if any file violates JPG/PNG, `5 MiB`, or max-5 limits.
  - Polished native file picker button via `.tf-upload-input::file-selector-button` in TroFinder palette.
- **F02 — Gallery Progressive Enhancement (`room-detail.jsp`, `public.css`, `public.js`):**
  - Main hero image wraps in `<a href="/media?id=...">` and thumbnails use real `<a href="/media?id=...">` links (`aria-current="true"` on active item).
  - Previous/Next/Counter/Zoom controls carry `.tf-gallery-js-only` (`display: none` when JS fails/is disabled) and are revealed cleanly once `public.js` attaches `.tf-pub-gallery-ready`; Lightbox stays `hidden`. Clicking main image or thumbnails without JS opens full images via `MediaServlet`.
  - With JS enabled, keeps slide switching, `ArrowLeft`/`ArrowRight` navigation, Lightbox `Escape`, focus trap, `inert` background, and focus restoration.
- **F03 — Vietnamese UX Polish (`header.jsp`, `footer.jsp`, `workspace-topbar.jsp`, `user-sidebar.jsp`, `account-check.jsp`, `user-account-shell.jsp`, `my-rooms.jsp`, `room-form.jsp`, `status.jsp`):**
  - Replaced customer-facing `Khu vực User` / `USER` / `ACTIVE` copy with `Khu vực cá nhân`, `Thành viên`, and `Đang hoạt động` while keeping `data-tf-role="USER"` and all QA markers intact.
  - Removed prominent `Phiên bản` revision labels from `my-rooms.jsp` and `room-form.jsp` while keeping hidden `<input type="hidden" name="contentRevision">` fields intact across edit and image actions.
- **F04 — Reproducible Browser QA (`qa/TASK-010B/browser/`):**
  - Stored portable isolated verification scripts (`run-browser-qa.ps1`, `cdp.mjs`, `make-fixtures.ps1`, `verify-e2e.mjs`) with zero hardcoded user machine paths, runtime binaries, or credentials.

## 3. Reproducible Browser QA Instructions

Prerequisites: JDK 17, Maven 3.9+, Tomcat 10.1.x, MariaDB binaries with `mysql_install_db.exe`, Node 24+, and Chromium/Chrome/Edge. Run from repository root after building WAR:

```powershell
$tomcatHome = Read-Host 'Path to Tomcat 10.1 directory'
$mariaDbBin = Read-Host 'Path to MariaDB bin directory'
$chromeExe = Read-Host 'Optional path to chrome.exe or msedge.exe (leave blank for default install lookup)'
mvn -B -ntp clean verify
powershell.exe -NoProfile -ExecutionPolicy Bypass -File .\qa\TASK-010B\browser\run-browser-qa.ps1 -TomcatHome $tomcatHome -MariaDbBin $mariaDbBin -ChromePath $chromeExe -SeedFixture007
```

Notes:
- Runs isolated MariaDB on `127.0.0.1:13307`, Tomcat on `127.0.0.1:18082`, headless Chrome CDP on `19222`, and temporary `TROFINDER_MEDIA_ROOT` outside webroot; creates a disposable random-password DB account and cleans up processes and temporary directories on exit.
- Pass `-OutDir <path>` to save refreshed screenshots.

## 4. Browser, Accessibility & No-JS Verification Matrix

| Scenario | Viewport(s) | Observed Result |
|---|---|---|
| Guest Home / Search / Empty Room Detail (`id=1`) | `1440x900`, `360x780`, `390x844` | PASS — Zero session cookies, zero `/user/favorites/toggle` or CSRF token, Guests see login CTA, `id=1` preserves `"Chưa có ảnh."` |
| Profile Eye Toggles, Rule Guide, `400` Error & Save | `1440x900` | PASS — Password inputs clear on `400`, never echo wrong password; phone saves cleanly |
| `F01` Upload Fallback (`DataTransfer` missing + runtime `input.files` rejection) | `1440x900` | PASS — Adds `is-native-fallback`, drops drag-drop wording, renders exact `input.files` previews (`2/2`), 0 fake remove buttons, error notice shown |
| Create Form `400`, Client MIME/5 MiB, `URL.createObjectURL` Preview, Remove Item & Submit Real JPG/PNG | `1440x900`, `390x844` | PASS — Preserved title on `400`; bad `.txt` and `>5 MiB` caught; 3 previews -> remove 1 -> re-add -> created room with 3 real images |
| My Rooms List, Thumbnails, Badges, `F03` Labels | `1440x900`, `360x780` | PASS — Real `/media?id=` cover loaded, `vi-VN` formatting, `Khu vực cá nhân`/`Thành viên`, no `Phiên bản` display clutter, 0 overflow |
| Edit Form, Dirty-Edit Guard, Cover Switch, Image Delete & Stale `409` | `1440x900` | PASS — Unsaved edit protected, hidden `contentRevision` intact, Cover/Delete updated revision cleanly, stale POST returned `409` |
| `F02` Gallery No-JS (`setScriptExecutionDisabled=true`) & JS Mode | `1440x900`, `390x844` | PASS — No-JS shows main & thumb images via real `/media?id=` anchors with prev/next/zoom/lightbox hidden; JS mode enables `ArrowRight`, Lightbox `Escape` & focus restore |
| Favorite Toggle on Home / Search (All Filters Preserved) / Detail / Hidden Favorites | `1440x900`, `360x780` | PASS — Search params preserved across `303`; hidden favorite rendered generic notice with zero leaked details |
| Missing `/media` File on Disk (`404`) Fallback | `1440x900` | PASS — Deleting disk file triggered `.is-media-fallback` cleanly |
| No-JS Forms (`Create` / `Delete` / `Hidden Unsave`) | `1440x900` | PASS — Pure HTML forms succeeded without JavaScript |

## 5. BEFORE / AFTER Screenshots

Saved in [screenshots/](screenshots):
- **Before (7):** `before-home-desktop.png`, `before-rooms-desktop.png`, `before-detail-desktop.png`, `before-my-rooms-desktop.png`, `before-room-form-desktop.png`, `before-favorites-desktop.png`, `before-profile-desktop.png`
- **After (15):** `after-home-desktop.png`, `after-home-user-desktop.png`, `after-rooms-desktop.png`, `after-rooms-user-desktop.png`, `after-detail-user-desktop.png`, `after-detail-lightbox-desktop.png`, `after-detail-mobile-390.png`, `after-my-rooms-desktop.png`, `after-my-rooms-mobile-360.png`, `after-room-form-desktop.png`, `after-room-form-mobile-390.png`, `after-room-edit-desktop.png`, `after-favorites-desktop.png`, `after-favorites-mobile-360.png`, `after-profile-desktop.png`
