-- Synthetic additions for the disposable MariaDB on port 13306 only. Import after FoundationCheck.
START TRANSACTION;

INSERT INTO areas (name) VALUES ('Khu QA007');
SET @qa_area = LAST_INSERT_ID();
SET @seed_area = (SELECT id FROM areas WHERE name = 'Sơn Trà');
SET @owner_id = (SELECT id FROM users WHERE email = 'an@example.test');

INSERT INTO rooms (owner_id, area_id, title, description, price, area_m2, address, contact_phone,
                   approval_status, availability, created_at)
SELECT @owner_id, IF(f.n = 12, @seed_area, @qa_area),
       CONCAT('QA007-', LPAD(f.n, 2, '0'), CASE f.n
           WHEN 1 THEN ' Phòng dấu %_! và ''cửa sổ'' (+84) 900 000 041'
           WHEN 2 THEN ' Phòng dấu XY! 12x'
           ELSE ' Phòng kiểm thử'
       END),
       CASE f.n
           WHEN 1 THEN 'Nội dung QA: 0900000041 / 0900.000-041 / (+84) 900 000 041 / 0084-900-000-041.'
           WHEN 2 THEN 'Nội dung QA: số lỗi 12x.'
           ELSE 'Mô tả fixture.'
       END,
       IF(f.n < 3, 1700000, 1700000 + f.n * 10000), IF(f.n < 3, 28.5, 15.0 + f.n),
       CASE f.n
           WHEN 1 THEN 'Số 123/45 Đường QA007-0900 000 041'
           WHEN 3 THEN 'Số 1234/5678 Đường QA007'
           ELSE 'Địa chỉ QA007'
       END,
       CASE f.n WHEN 1 THEN '0900000041' WHEN 2 THEN '12x' ELSE '0000000000' END,
       'APPROVED', 'AVAILABLE', '2030-01-01 00:00:00'
FROM (
    SELECT 1 AS n UNION ALL SELECT 2 UNION ALL SELECT 3 UNION ALL SELECT 4
    UNION ALL SELECT 5 UNION ALL SELECT 6 UNION ALL SELECT 7 UNION ALL SELECT 8
    UNION ALL SELECT 9 UNION ALL SELECT 10 UNION ALL SELECT 11 UNION ALL SELECT 12
) f ORDER BY f.n;

INSERT INTO room_images (room_id, file_name, is_cover, sort_order)
SELECT r.id, pic.name, pic.cover, pic.sort_order
FROM rooms r
JOIN (
    SELECT 'QA007-01' AS room_key, 'qa007-fallback-tie1.jpg' AS name, 0 AS cover, 1 AS sort_order
    UNION ALL SELECT 'QA007-01', 'qa007-fallback-tie2.jpg', 0, 1
    UNION ALL SELECT 'QA007-01', 'qa007-late.jpg', 0, 5
    UNION ALL SELECT 'QA007-02', 'qa007-first.jpg', 0, 0
    UNION ALL SELECT 'QA007-02', 'qa007-cover.jpg', 1, 9
) pic ON LEFT(r.title, 8) = pic.room_key
ORDER BY pic.room_key, pic.sort_order, pic.name;

INSERT INTO room_amenities (room_id, amenity_id)
SELECT r.id, a.id FROM rooms r JOIN amenities a ON a.name = 'Wi-Fi'
WHERE r.area_id = @qa_area;

INSERT INTO room_amenities (room_id, amenity_id)
SELECT r.id, a.id FROM rooms r JOIN amenities a ON a.name = 'Chỗ để xe'
WHERE r.area_id = @qa_area AND LEFT(r.title, 8) <> 'QA007-11';

COMMIT;
