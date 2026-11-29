# TASK-015 · Hoàn thiện giao diện & UX thương mại (Final UI Polish)

Baseline: `19e2c86855578cf9979e647996751febe434705f` (`origin/develop`, PR #1–#11 đã tích hợp). Phạm vi giữ nguyên toàn bộ Java backend, SQL, cấu hình và nghiệp vụ; chỉ nâng cấp JSP View, CSS và JS phía frontend:

- **F01 (`room-form.jsp`, `workspace.css`, `user-workspace.js`)**: Nâng cấp vùng kéo-thả ảnh thành dropzone thương mại (desktop ≥ 196px, icon trung tâm, tiêu đề + hướng dẫn rõ ràng, nút CTA `Chọn ảnh từ máy`, trạng thái hover / `:focus-within` / `.is-dragover`, bộ đếm `Hiện có`, `Đã chọn mới`, `Còn thêm được`, trạng thái giới hạn `5 / 5 ảnh` không có nút giả, bảo toàn fallback khi `DataTransfer` không khả dụng và chế độ No-JS).
- **F02 (`room-form.jsp`, `workspace.css`, `user-workspace.js`)**: Chuẩn hóa grid thẻ xem trước & album ảnh đã lưu theo 3 cột cân đối trên desktop (`repeat(3, minmax(0, 1fr))`), 2 cột tablet, 1 cột mobile; cắt gọn tên tệp dài bằng `ellipsis` + tooltip `title`; phân biệt badge `Chờ tải lên`, `Ảnh bìa`, `Đã lưu` và cụm thao tác `Đặt ảnh bìa` / `Xóa ảnh` cân đối.
- **UI/Copy Polish (`login.jsp`, `register.jsp`, `my-rooms.jsp`, `workspace.css`)**: Chuẩn hóa văn phong tiếng Việt tự nhiên ở trang đăng nhập/đăng ký (loại bỏ thuật ngữ kỹ thuật `CSRF token`, `LOCKED`, `USER`), căn chỉnh lại bố cục sidebar auth trên trang đăng ký, và giữ nguyên dòng cho giá/diện tích trong bảng `Tin phòng của tôi`.

## Chạy lại kiểm thử trên môi trường cô lập

```powershell
# 1. Kiểm tra cú pháp JS/MJS và build WAR
Get-ChildItem src/main/webapp/assets/js/*.js, qa/TASK-015/browser/*.mjs | ForEach-Object { node --check $_.FullName; if ($LASTEXITCODE -ne 0) { exit 1 } }
mvn -B -ntp clean verify

# 2. Regression Foundation, Module A, B, Public Favorite enabled, Shared Media và Module C
$qa = '.\scripts\Verify-Foundation.ps1'
powershell.exe -NoProfile -ExecutionPolicy Bypass -File $qa -TomcatHome <TomcatHome> -MariaDbBin <MariaDbBin> -ModuleB -PublicFavorite enabled -ModuleC
powershell.exe -NoProfile -ExecutionPolicy Bypass -File $qa -TomcatHome <TomcatHome> -MariaDbBin <MariaDbBin> -SharedMedia outside
powershell.exe -NoProfile -ExecutionPolicy Bypass -File $qa -TomcatHome <TomcatHome> -MariaDbBin <MariaDbBin> -SharedMedia webroot

# 3. Browser E2E (User, Admin, Integration TASK-013 và Final UI Polish TASK-015)
powershell.exe -NoProfile -ExecutionPolicy Bypass -File .\qa\TASK-010B\browser\run-browser-qa.ps1 -TomcatHome <TomcatHome> -MariaDbBin <MariaDbBin> -SeedFixture007
powershell.exe -NoProfile -ExecutionPolicy Bypass -File .\qa\TASK-012B\browser\run-browser-qa.ps1 -TomcatHome <TomcatHome> -MariaDbBin <MariaDbBin>
powershell.exe -NoProfile -ExecutionPolicy Bypass -File .\qa\TASK-012B\browser\run-browser-qa.ps1 -TomcatHome <TomcatHome> -MariaDbBin <MariaDbBin> -Suite integration
powershell.exe -NoProfile -ExecutionPolicy Bypass -File .\qa\TASK-015\browser\run-browser-qa.ps1 -TomcatHome <TomcatHome> -MariaDbBin <MariaDbBin> -OutDir .\qa\TASK-015\screenshots
```

## Kết quả ghi nhận sau chỉnh sửa cuối cùng

| Phạm vi | Kết quả | Chi tiết |
|---|---|---|
| JS & MJS syntax (`node --check`) | PASS | 6 tệp (`common.js`, `public.js`, `user-workspace.js`, `admin-workspace.js`, `cdp.mjs`, `verify-final-polish.mjs`) |
| Maven `clean verify` | PASS | 8 unit test (`0` failures, `0` errors, `0` skipped), đóng gói `trofinder.war` ([build.txt](build.txt)) |
| Regression (`-ModuleB -PublicFavorite enabled -ModuleC`) | PASS | 104 dòng `PASS` (39 Foundation, 29 `A07`, 5 `F10A`, 19 `B09`, 3 `F09`, 9 `C01–C06`) |
| Shared Media (`outside` & `webroot`) | PASS | 44 dòng `PASS` (`outside`) + 41 dòng `PASS` (`webroot`) |
| `TASK-010B` User Workspace Browser E2E (`-SeedFixture007`) | PASS | 2 dòng `PASS` (`ALL_BROWSER_E2E_CHECKS_PASSED_OK` + Tomcat log sạch) |
| `TASK-012B` Admin Browser E2E (`E2E-C01..E2E-C07`) | PASS | 8 dòng `PASS` (`ALL_TASK012B_E2E_PASS` + Tomcat log sạch) |
| `TASK-013` Integration (`-Suite integration`) | PASS | 13 dòng `PASS` (`F02-ADMIN`, `F03-REJECT`, `F02-USER`, `E01..E09`, `INTEGRATION-TOMCAT`) |
| `TASK-015` Final UI Polish Browser QA (`T01..T05`) | PASS | 19 dòng `PASS`: Auth copy, Dropzone hero (219px), Focus, Drag-drop + preview, 3-col grid (`279/290px`), MIME/size/`>5` reject, Create + Edit + Cover + 5/5 limit + Delete unlock, Runtime fallback + No-JS upload, responsive `360..1440px`, zero console/page errors, zero Tomcat errors |
| Tổng kết PASS / FAIL / SKIP | PASS | Tổng cộng 236 dòng `PASS` trong [runtime.txt](runtime.txt), `0` FAIL, `0` SKIP |
| NOT TESTED / DEFERRED | Ghi nhận rõ | Eclipse/WTP & Clean Delivery Test trên máy khác: `NOT TESTED`; `TASK-011` Demo Dataset: `DEFERRED` |

## Ảnh chụp BEFORE / AFTER (`screenshots/`)

- **BEFORE (baseline trước TASK-015):** `before-room-create-desktop.png`, `before-room-create-previews-desktop.png`, `before-room-create-mobile.png`, `before-room-edit-desktop.png`, `before-login-desktop.png`, `before-register-desktop.png`.
- **AFTER (sau TASK-015):** `after-login-desktop.png`, `after-register-desktop.png`, `after-room-create-desktop.png`, `after-room-create-mobile-empty.png`, `after-drag-over-desktop.png`, `after-room-create-3-desktop.png`, `after-room-create-3-mobile.png`, `after-room-create-5-error-desktop.png`, `after-room-edit-3-desktop.png`, `after-room-edit-3-mobile.png`, `after-room-edit-limit5-desktop.png`, `after-native-fallback-desktop.png`, `after-my-rooms-desktop.png`, `after-room-detail-photos.png`.
