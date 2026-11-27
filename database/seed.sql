-- Optional local/test fixtures. Import into a fresh TroFinder schema.
USE trofinder;
SET NAMES utf8mb4;
START TRANSACTION;

INSERT INTO users (full_name, email, password_hash, role, status)
SELECT 'Quản trị viên demo', 'admin@example.test', 'pbkdf2-sha256$600000$azt3C6ANqkfba4wfJzjm6g==$N7TezHCj22T/AgLShVz+92gkAGsCqXGiRl3tD+Smtqc=', 'ADMIN', 'ACTIVE'
WHERE NOT EXISTS (SELECT 1 FROM users WHERE email = 'admin@example.test');

INSERT INTO users (full_name, email, password_hash, role, status)
SELECT 'Nguyễn An', 'an@example.test', 'pbkdf2-sha256$600000$o3WvEBYbXzMPDy2RbB7MQA==$ukYGXwKSa912+YM3jQroTpG/GzFE9/QKEcrqUB4NGE4=', 'USER', 'ACTIVE'
WHERE NOT EXISTS (SELECT 1 FROM users WHERE email = 'an@example.test');

INSERT INTO users (full_name, email, password_hash, role, status)
SELECT 'Trần Bình', 'binh@example.test', 'pbkdf2-sha256$600000$On0P8Y6PcIGIw177QGyDsw==$d/9e/AMBUKx+GtLaWMBqTgxrj/NtaiYaibq7b+XsEKk=', 'USER', 'ACTIVE'
WHERE NOT EXISTS (SELECT 1 FROM users WHERE email = 'binh@example.test');

INSERT INTO users (full_name, email, password_hash, role, status)
SELECT 'Lê Chi', 'chi@example.test', 'pbkdf2-sha256$600000$s9Dz5C/qv9jbSTAbr1rRbQ==$gGgyZIC+yfiw3anlfxQrSz2ITmzlsAcXBk6keVfxCBQ=', 'USER', 'LOCKED'
WHERE NOT EXISTS (SELECT 1 FROM users WHERE email = 'chi@example.test');

INSERT INTO areas (name)
SELECT seed.name FROM (
    SELECT 'Liên Chiểu' AS name UNION ALL SELECT 'Thanh Khê' UNION ALL SELECT 'Hải Châu'
    UNION ALL SELECT 'Sơn Trà' UNION ALL SELECT 'Ngũ Hành Sơn' UNION ALL SELECT 'Cẩm Lệ'
) AS seed
WHERE NOT EXISTS (SELECT 1 FROM areas a WHERE a.name = seed.name);

INSERT INTO amenities (name)
SELECT seed.name FROM (
    SELECT 'Wi-Fi' AS name UNION ALL SELECT 'Chỗ để xe' UNION ALL SELECT 'Máy lạnh'
    UNION ALL SELECT 'Máy giặt' UNION ALL SELECT 'Gác lửng' UNION ALL SELECT 'Bếp riêng'
    UNION ALL SELECT 'WC riêng' UNION ALL SELECT 'Ban công'
) AS seed
WHERE NOT EXISTS (SELECT 1 FROM amenities a WHERE a.name = seed.name);

INSERT INTO rooms (owner_id, area_id, title, description, price, area_m2, address, contact_phone,
                   approval_status, reject_reason, availability)
SELECT u.id, a.id, seed.title, 'Nội dung dùng để kiểm thử TroFinder.', seed.price, seed.area_m2,
       'Địa chỉ giả lập tại Đà Nẵng', '0000000000',
       seed.approval_status, seed.reject_reason, seed.availability
FROM (
    SELECT 'an@example.test' AS email, 'Liên Chiểu' AS area_name, 'Phòng gần trường' AS title,
           1800000 AS price, 20.0 AS area_m2, 'APPROVED' AS approval_status,
           CAST(NULL AS CHAR(100)) AS reject_reason, 'AVAILABLE' AS availability
    UNION ALL SELECT 'binh@example.test', 'Thanh Khê', 'Phòng có ban công', 2700000, 30.5, 'APPROVED', NULL, 'AVAILABLE'
    UNION ALL SELECT 'an@example.test', 'Liên Chiểu', 'Phòng đã cho thuê', 2100000, 24.0, 'APPROVED', NULL, 'RENTED'
    UNION ALL SELECT 'binh@example.test', 'Hải Châu', 'Phòng chờ duyệt', 2000000, 19.0, 'PENDING', NULL, 'AVAILABLE'
    UNION ALL SELECT 'an@example.test', 'Sơn Trà', 'Phòng chờ bổ sung', 1650000, 17.5, 'REJECTED', 'Cần bổ sung thông tin.', 'AVAILABLE'
    UNION ALL SELECT 'chi@example.test', 'Cẩm Lệ', 'Phòng của tài khoản khóa', 1500000, 18.0, 'APPROVED', NULL, 'AVAILABLE'
) AS seed
JOIN users u ON u.email = seed.email
JOIN areas a ON a.name = seed.area_name
WHERE NOT EXISTS (SELECT 1 FROM rooms r WHERE r.owner_id = u.id AND r.title = seed.title);

INSERT INTO favorites (user_id, room_id)
SELECT fan.id, r.id FROM rooms r
JOIN users owner ON owner.id = r.owner_id AND owner.email = 'binh@example.test'
JOIN users fan ON fan.email = 'an@example.test'
WHERE r.title = 'Phòng có ban công'
  AND NOT EXISTS (SELECT 1 FROM favorites f WHERE f.user_id = fan.id AND f.room_id = r.id);

INSERT INTO room_amenities (room_id, amenity_id)
SELECT r.id, a.id FROM rooms r
JOIN users u ON u.id = r.owner_id AND u.email = 'an@example.test'
JOIN amenities a ON a.name IN ('Wi-Fi', 'Chỗ để xe')
WHERE r.title = 'Phòng gần trường'
  AND NOT EXISTS (SELECT 1 FROM room_amenities ra WHERE ra.room_id = r.id AND ra.amenity_id = a.id);

COMMIT;
