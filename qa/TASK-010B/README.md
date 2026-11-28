# TASK-010B — Premium User Workspace & Public Integration QA Report

- **Branch:** `feature/user-workspace-ui` (branched from `origin/develop` at `200b7bb7241004c5dd9c87e718907f4d3c061bf8`)
- **Dataset:** Isolated disposable MariaDB 10.4.32 + Tomcat 10.1.61 (`schema.sql`, `seed.sql`, `qa/TASK-007/fixture.sql`, `qa/TASK-009/fault-fixture.sql`, plus temporary synthetic JPEG/PNG fixtures stored outside webroot)
- **Verification Status:** `BUILD SUCCESS` (`8` unit tests, `0` failures) · `Verify-Foundation.ps1 -ModuleB -PublicFavorite enabled` (`exit 0`, `95` PASS lines) · `Verify-Foundation.ps1 -SharedMedia outside` (`exit 0`, `44` PASS lines) · `Verify-Foundation.ps1 -SharedMedia webroot` (`exit 0`, `41` PASS lines) · Live Chrome CDP & No-JS verification (`0` console/page errors, `0` horizontal overflow across `360px`–`1440px`). Acceptance pending Supervisor review.

## 1. Automated Verification Summary

- `mvn -B -ntp clean verify`: `8` unit tests (`SharedBeansTest`, `AuthBOTest`, `ContactPhoneTest`, `PasswordUtilTest`), `0` failures, `0` errors, `0` skipped. Packaged `target/trofinder.war` (`143` entries, verified absent QA probes and DB configs). See [build.txt](build.txt).
- `node --check` on `common.js`, `public.js`, and `user-workspace.js`: `exit 0`.
- `scripts/Verify-Foundation.ps1 -ModuleB -PublicFavorite enabled`: `exit 0` (`39` Foundation PASS + `29` Module A PASS + `5` Public Favorite PASS + `19` Module B PASS + `3` Storage Root PASS = `95` PASS lines; updated `A07-24`/`A07-25`/`A07-26` and `F10A-03` to verify live `/media?id=...` and role-restricted `/user/favorites/toggle` while preserving all security checks). See [runtime.txt](runtime.txt).
- `scripts/Verify-Foundation.ps1 -SharedMedia outside` (`44` PASS lines) and `-SharedMedia webroot` (`41` PASS lines): `exit 0`.

## 2. Scope Implemented

- **Activation (`WEB-INF/web.xml`):** enabled `<context-param>` `publicFavoriteForms=true`.
- **Shared Media Fallback & Assets (`common.js`, `common.css`, `head.jsp`):**
  - Added shared `.tf-media-frame` / `.tf-media-img` + `initMediaFallbacks()` in `common.js` so broken or 404 `/media?id=...` images seamlessly reveal SVG fallbacks without layout shift or console-breaking UI.
  - Added conditional `requestScope.useWorkspaceJs` script inclusion in `head.jsp` and generalized password rule checklist selectors (`data-tf-pwd-guide`) in `common.js`.
- **Public Views & Tags (`room-card.tag`, `home.jsp`, `rooms.jsp`, `room-detail.jsp`, `public.css`, `public.js`):**
  - Integrated real `/media?id=...` cover photos on cards (`loading="lazy"`) and interactive stage + thumbnail strip + `ArrowLeft`/`ArrowRight` navigation + accessible modal Lightbox (`Escape`, focus trap, focus restoration, `inert` background) on `room-detail.jsp` while preserving exact `"Chưa có ảnh."` copy when `images` is empty.
  - Added `POST /user/favorites/toggle` forms (`returnTo=home|search|detail`, single `csrfToken`, preserving search filters/page/sort/amenities) strictly for `ACTIVE` `USER` when `requestScope.csrfToken` is present; Guests see login CTA links with zero session creation; Admin sees no Favorite controls; empty pages expose no token.
- **User Workspace (`my-rooms.jsp`, `room-form.jsp`, `favorites.jsp`, `profile.jsp`, `user-account-shell.jsp`, `user-page.tag`, `status.jsp`, `workspace.css`, `user-workspace.js`):**
  - `/user/rooms`: responsive table/mobile-card layout, `/media` cover thumbnails, `vi-VN` price/area/date formatting, independent `APPROVED`/`PENDING`/`REJECTED` & `AVAILABLE`/`RENTED` badges, `rejectReason`, availability toggle POST, and accessible `<details>` delete confirmation with `Escape` and Cancel support.
  - `/user/rooms/create` & `/user/rooms/edit`: 7-section layout, inline `fieldErrors`, preserved inputs on `400`, live `vi-VN` VND preview, progressive drag-and-drop & multi-file `URL.createObjectURL` image preview with individual remove (`Bỏ chọn`), client 5-image / 5 MiB / JPG-PNG validation, `ObjectURL` revocation on removal and `pagehide`, dirty-edit warning before image actions, separate non-nested Cover/Delete POST forms, `APPROVED` → `PENDING` warning, and `409 Conflict` guidance in `status.jsp`.
  - `/user/favorites`: reuses commercial `tf:room-card` grid (`usePublicCss="true"`), empty state CTA to `/rooms`, and strict generic unavailable cards (`data-tf-hidden-favorite`) with zero leaked details for hidden rooms.
  - `/user/profile`: 2-section Profile + optional Password panel with eye toggles, password checklist, read-only Email display, and zero password prefill on `400` errors.

## 3. Browser, Accessibility & No-JS Verification Matrix

| Scenario | Viewport(s) | Observed Result |
|---|---|---|
| Guest Home / Search / Empty Room Detail (`id=1`) | `1440x900`, `360x780`, `390x844` | PASS — Zero session cookies, zero `/user/favorites/toggle` or CSRF token, Guests see login CTA, `id=1` preserves `"Chưa có ảnh."` |
| Profile Eye Toggles, Rule Guide, `400` Error & Save | `1440x900` | PASS — Password inputs clear on `400`, never echo wrong password; phone saves cleanly |
| Create Form `400`, Client MIME/5 MiB, `URL.createObjectURL` Preview, Remove Item & Submit Real JPG/PNG | `1440x900`, `390x844` | PASS — Validation errors preserved title; bad `.txt` and `>5 MiB` caught inline; 3 previews -> remove 1 -> re-add -> created real room with 3 images |
| My Rooms List, Thumbnails, Badges, Delete Disclosure Escape | `1440x900`, `360x780` | PASS — Real `/media?id=` cover loaded (`naturalWidth > 0`), `vi-VN` formatting, zero overflow |
| Edit Form, Dirty-Edit Guard, Cover Switch, Image Delete & Stale `409` | `1440x900` | PASS — Unsaved edit protected on canceled `confirm`, Cover & Delete updated `contentRevision` cleanly, stale revision POST returned HTTP `409` |
| Public Gallery, Keyboard Nav, Lightbox `Escape` & Focus Restore | `1440x900`, `390x844` | PASS — `ArrowRight` advanced slide `1 / 2` -> `2 / 2`; `Escape` closed Lightbox and restored focus to `[data-tf-gallery-zoom]` |
| Favorite Toggle on Home / Search (All Filters Preserved) / Detail / Hidden Favorites | `1440x900`, `360x780` | PASS — Search params (`keyword`, `minPrice`, `sort`) preserved across `303`; hidden favorite rendered generic notice with zero leaked title/link |
| Missing `/media` File on Disk (`404`) Fallback | `1440x900` | PASS — Deleting disk file triggered `.is-media-fallback` cleanly |
| Progressive Enhancement Without JS (`setScriptExecutionDisabled=true`) | `1440x900` | PASS — Created room, deleted room, and unsaved hidden favorite purely with HTML forms |

## 4. BEFORE / AFTER Screenshots

Saved in [screenshots/](screenshots):
- **Before (7):** `before-home-desktop.png`, `before-rooms-desktop.png`, `before-detail-desktop.png`, `before-my-rooms-desktop.png`, `before-room-form-desktop.png`, `before-favorites-desktop.png`, `before-profile-desktop.png`
- **After (15):** `after-home-desktop.png`, `after-home-user-desktop.png`, `after-rooms-desktop.png`, `after-rooms-user-desktop.png`, `after-detail-user-desktop.png`, `after-detail-lightbox-desktop.png`, `after-detail-mobile-390.png`, `after-my-rooms-desktop.png`, `after-my-rooms-mobile-360.png`, `after-room-form-desktop.png`, `after-room-form-mobile-390.png`, `after-room-edit-desktop.png`, `after-favorites-desktop.png`, `after-favorites-mobile-360.png`, `after-profile-desktop.png`
