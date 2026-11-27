# Environment Audit · 27/11/2026

Workspace `<project-root>` ban đầu chỉ có `PROJECT_DESIGN.md`. Đã tạo, đọc và dọn file probe trong workspace. SHA-256 của thiết kế trước và sau triển khai trùng nhau: `C730BB46BB99A37542767F0F254C5B546823EC646A8CFF04BDD30A17D785D908`.

| Hạng mục | Bằng chứng và kết quả |
|---|---|
| Windows | Windows 11 x64, OS build 26300 từ `[Environment]::OSVersion.Version`, PowerShell 5.1 |
| JDK | `java -version`, `javac -version`: Temurin 17.0.21+9, `<jdk-17-install>`. `JAVA_HOME` ban đầu trống, đặt trong tiến trình build. |
| Maven | `mvn` chưa có trên PATH. Eclipse m2e có Maven core 3.9.16. `mvn.cmd -version` của bản ZIP chạy thành công từ `runtime\tools\apache-maven-3.9.16`. |
| Eclipse | `<eclipse-install>\.eclipseproduct` báo Eclipse Platform 4.41.0. WTP của workspace web khai báo Tomcat 10.1, HTTP 8081. Việc deploy bằng Eclipse trong TASK-001 chưa chạy. |
| Tomcat | `org.apache.catalina.util.ServerInfo` kiểm chứng Tomcat 10.1.61 ở `<tomcat-install>` qua quyền đọc bổ sung. QA dùng ZIP 10.1.61 ở `runtime\tools\apache-tomcat-10.1.61`. Tomcat đi kèm XAMPP là 8.5.96, khác API ứng dụng. |
| Servlet / JSTL | `pom.xml` project tham khảo dùng Servlet 6.0. TroFinder đóng gói Jakarta Tags API 3.0.0 và implementation 3.0.1. `jar tf` và HTTP kiểm tra scope, taglib và JSP. |
| XAMPP / MariaDB | `<xampp-install>\readme_en.txt` ghi 8.2.12. `mysqld.exe --no-defaults --version` và client xác nhận 10.4.32. QA khởi tạo datadir mới từ binary đó. |
| JDBC | `pom.xml` project tham khảo và WAR TroFinder dùng MariaDB Connector/J 3.5.3. Kết nối và round trip đã chạy trên MariaDB QA. |
| Project tham khảo | `<previous-eclipse-project>\pom.xml` xác nhận Java 17, WAR, Servlet 6.0 và JDBC 3.5.3. Chỉ đọc thư mục và pom. |
| Git | `git --version` báo 2.55.0.windows.5 tại `<git-executable>`. [Kết quả kiểm tra metadata và secret](git.txt). |
| Cổng và tiến trình | `netstat -ano -p TCP` không thấy listener tại 3306, 8080 và 8081 lúc audit. `Get-Process` không thấy java, javaw, mysqld, mariadbd hoặc eclipse đang chạy. Truy vấn WMI `Get-CimInstance Win32_Process` bị từ chối, dùng netstat và Get-Process thay thế. |
| Cô lập QA | MariaDB chỉ ở 127.0.0.1:13306, Tomcat chỉ ở 127.0.0.1:18081, context `/trofinder`. Schema `trofinder` được tạo trong data directory mới. Không gửi lệnh SQL vào cổng 3306, không ghi vào cấu hình tool đã cài. [Runtime evidence](runtime.txt). |

Tham chiếu tương thích: [Apache Tomcat 10.1](https://tomcat.apache.org/migration-10.1.html), [Jakarta Tags 3.0](https://jakarta.ee/specifications/tags/3.0/), [OWASP Password Storage](https://cheatsheetseries.owasp.org/cheatsheets/Password_Storage_Cheat_Sheet.html).
