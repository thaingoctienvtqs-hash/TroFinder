# Chuẩn bị dữ liệu demo portable

RC1 dùng `database/schema.sql` và `database/seed.sql`. Seed tạo tài khoản và tin minh họa trong database mới, với kho ảnh trống. Trưởng nhóm có thể upload ảnh được phép sử dụng trong lúc trình diễn. Bằng chứng thử nghiệm dùng ảnh tổng hợp trên kho tạo riêng.

## Tạo bản demo riêng

1. Tạo một instance MariaDB cô lập, import schema/seed vào schema mới và cấu hình kho ảnh trống. Tạo User demo với email `example.test` và dùng Admin demo của seed. Dùng dữ liệu liên hệ minh họa, mô tả, địa chỉ và tiện nghi do nhóm duyệt.
2. Chọn riêng các tin có quyền chia sẻ. Nhập qua chức năng đăng/sửa của User để dùng validation, revision và lưu ảnh của ứng dụng. Admin duyệt hoặc từ chối theo kịch bản. Cập nhật trạng thái thuê bằng action availability. Dùng ảnh nhóm có quyền sử dụng, bỏ thông tin định danh và metadata nhạy cảm trước khi upload.
3. Kiểm từng album và ảnh bìa. Ghi manifest với khóa tin, basename, SHA-256, nguồn ảnh, quyền sử dụng và ghi chú dữ liệu minh họa. Kiểm tiêu đề, mô tả và tiện nghi theo nội dung ảnh.

## Xuất và xác minh

1. Tạm dừng ghi trên **instance demo** trong lúc chụp cặp SQL và media. Dùng client MariaDB hoặc phpMyAdmin để xuất dữ liệu của các bảng demo đã duyệt. Giữ thứ tự phụ thuộc `users`, `areas`, `amenities`, `rooms`, `room_amenities`, `room_images` và `favorites` nếu cần. Dùng ID của snapshot demo hoặc ánh xạ quan hệ khi đổi ID. Chỉ dùng hash mật khẩu do nhóm tạo cho tài khoản demo. Rà SQL để bỏ thông tin cá nhân, thông tin kết nối, giá trị có đường dẫn máy và dữ liệu phiên.
2. Tạo `demo-media/` với đúng các basename UUID trong `room_images.file_name` của snapshot, giữ nguyên tên và byte. Loại file staging, file mồ côi và ảnh ngoài phạm vi đã duyệt khỏi thư mục bàn giao. So sánh hai tập basename và SHA-256 với manifest.
3. Import bản xuất thử vào một schema **mới** trên instance dùng một lần. Với dump gồm dữ liệu đầy đủ, nạp schema rồi dump demo. Với phần bổ sung tương thích seed, áp dụng schema và seed rồi mới nạp phần bổ sung. Kiểm tra FK, số hàng, cover, thứ tự album, danh sách file và mở ảnh qua MediaServlet cho Guest, owner và Admin.
4. Sau khi trưởng nhóm duyệt bản export, bàn giao SQL demo, kho ảnh và manifest như một bộ. Hướng người nhận kiểm tra instance đích trống trước khi import. [Hướng dẫn cài đặt](INSTALLATION.md) · [Contract lưu ảnh và quyền truy cập](MODULE_CONTRACTS.md#ảnh--implemented-b)
