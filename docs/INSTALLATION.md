# Cài đặt TroFinder từ gói bàn giao

## 1. Chuẩn bị công cụ

1. Cài JDK 17, đặt `JAVA_HOME` tới thư mục JDK và kiểm tra `java -version`. [Eclipse Temurin 17](https://adoptium.net/temurin/releases/?version=17)
2. Nếu muốn chạy từ IDE, cài **Eclipse IDE for Enterprise Java and Web Developers**. Dùng runtime đi kèm để mở Eclipse nếu bản cài đã cung cấp. Trong project và Tomcat vẫn chọn JDK 17. Nếu muốn build WAR bằng dòng lệnh, cài Maven 3.9 và kiểm tra `mvn -v` báo Java 17. [Eclipse IDE packages](https://www.eclipse.org/downloads/packages/) · [Apache Maven](https://maven.apache.org/download.cgi)
3. Giải nén Tomcat 10.1 độc lập. Bản được kiểm thử là 10.1.61. [Apache Tomcat 10.1](https://tomcat.apache.org/download-10.cgi)
4. Cài XAMPP/MariaDB và bật **MySQL** trong XAMPP Control Panel. Bản được kiểm thử là MariaDB 10.4.32. [Apache Friends](https://www.apachefriends.org/download.html)

Giải nén ZIP vào thư mục mới. Hướng dẫn dưới đây dùng thư mục `TroFinder/` chứa `pom.xml` làm thư mục làm việc.

## 2. Nạp database và cấu hình

1. Mở phpMyAdmin trên XAMPP hoặc kết nối bằng client MariaDB. Kiểm tra instance đích chưa có schema `trofinder`. Hai file SQL dùng tên schema này. Nếu đã có schema đang dùng, tạo instance MariaDB riêng trên cổng khác cho bản bàn giao.
2. Trong phpMyAdmin, dùng **Import** ở cấp server để nạp `database/schema.sql`. Sau đó chọn schema `trofinder` vừa tạo và import `database/seed.sql` ở định dạng UTF-8. Cài mới dùng schema hiện tại. File migration chỉ áp dụng khi nâng cấp đúng schema cũ.
3. Tạo tài khoản ứng dụng riêng, ví dụ `trofinder_app` trên host kết nối tương ứng. Cấp quyền SELECT, INSERT, UPDATE, DELETE trên `trofinder.*`. Đặt mật khẩu local do người cài chọn.
4. Sao chép `config/db.properties.example` thành `config/db.properties`, sửa URL JDBC theo cổng, username và mật khẩu của tài khoản ứng dụng. Lưu file với UTF-8. Đặt biến môi trường `TROFINDER_DB_CONFIG` trỏ đến đường dẫn tuyệt đối của file này.
5. Tạo thư mục kho ảnh riêng có quyền đọc/ghi cho Tomcat. Ví dụ `trofinder-media` nằm cạnh thư mục dự án. Đặt `TROFINDER_MEDIA_ROOT` trỏ đến thư mục này. Kho nằm ngoài WAR, webroot, `webapps` và `wtpwebapps`. Với RC1, bắt đầu bằng thư mục trống. Sau khi đăng tin có ảnh, giữ kho và database đồng bộ.

## 3. Chạy bằng Eclipse

1. Chọn **File → Import → Maven → Existing Maven Projects** rồi chọn thư mục chứa `pom.xml`. Đợi m2e tải dependencies và đặt JDK project là Java 17.
2. Trong **Servers**, tạo **Tomcat v10.1 Server** trỏ tới thư mục Tomcat và JDK 17. Dùng **Add and Remove** để thêm project. Kiểm tra context trong cấu hình module là `/trofinder`. Nếu cổng mặc định bận, đổi sang cổng trống.
3. Mở launch configuration của server, thêm `TROFINDER_DB_CONFIG` và `TROFINDER_MEDIA_ROOT` ở tab **Environment**. Lưu, bấm **Start** và mở `http://localhost:<cổng>/trofinder/`.

## 4. Chạy WAR trực tiếp

1. Dùng `dist/trofinder.war` trong gói. Nếu chỉ có mã nguồn, chạy `mvn -B -ntp clean verify` và dùng `target/trofinder.war`.
2. Đặt WAR trong `webapps/` của một instance Tomcat riêng, giữ tên `trofinder.war` để có context `/trofinder`. Cấu hình hai biến môi trường ở bước 2 trong phiên shell khởi chạy Tomcat.
3. Chạy `bin\catalina.bat run` trên Windows hoặc `bin/catalina.sh run` trên macOS/Linux. Mở `http://localhost:<cổng>/trofinder/` và đăng nhập bằng tài khoản demo trong README. [Tài khoản demo](../README.md#tài-khoản-demo)

## 5. Kiểm tra khi chưa chạy được

| Triệu chứng | Điểm cần kiểm tra |
|---|---|
| Tomcat báo cổng bận | Chọn cổng HTTP trống trong Servers hoặc `conf/server.xml` của instance riêng. Mở lại URL đúng cổng. |
| Eclipse báo sai phiên bản Java hoặc `UnsupportedClassVersionError` | Đồng bộ JDK của Eclipse, Tomcat và Maven về Java 17. Kiểm tra `mvn -v`. |
| Tomcat không nạp Servlet/JSP hoặc trả 404 cả context | Dùng Tomcat 10.1 hỗ trợ Jakarta Servlet. Kiểm tra project đã publish, tên WAR và context `/trofinder`. |
| Trang trả HTTP 500 khi đọc dữ liệu | Xác nhận MariaDB đang chạy, schema/seed đã import, file config đọc được và URL/host/cổng/quyền tài khoản khớp. |
| Tin hiển thị nhưng ảnh bị thiếu | Seed RC1 chưa có ảnh. Với ảnh tự upload, kiểm tra media root, quyền đọc/ghi và file UUID tương ứng với SQL. Ảnh tin chưa duyệt chỉ xem được theo quyền owner/Admin. |
| Maven chưa resolve dependencies | Kiểm tra Internet/Maven Central hoặc cấu hình proxy hiện có. Trong Eclipse dùng **Maven → Update Project**. |

Các sự cố Aria và XML Catalog đã ghi nhận ở môi trường trưởng nhóm. Quy trình cài mới dùng cấu hình chuẩn ở trên. [Bằng chứng TASK-002](../qa/TASK-002/README.md)
