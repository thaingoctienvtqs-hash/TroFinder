-- Disposable QA database only. IDs come from seeded and inserted rows.
INSERT INTO users (full_name, email, password_hash, role, status)
SELECT 'QA012 Admin', 'qa012-admin@example.test', password_hash, 'ADMIN', 'ACTIVE'
FROM users WHERE email = 'admin@example.test';

INSERT INTO users (full_name, email, password_hash, role, status)
SELECT CONCAT('QA012 Member ', n), CONCAT('qa012-member-', n, '@example.test'), u.password_hash, 'USER',
       IF(n = 1, 'LOCKED', 'ACTIVE')
FROM users u CROSS JOIN (
    SELECT 1 AS n UNION ALL SELECT 2 UNION ALL SELECT 3 UNION ALL SELECT 4
    UNION ALL SELECT 5 UNION ALL SELECT 6 UNION ALL SELECT 7 UNION ALL SELECT 8
    UNION ALL SELECT 9 UNION ALL SELECT 10 UNION ALL SELECT 11 UNION ALL SELECT 12
) fixture WHERE u.email = 'an@example.test';
UPDATE users SET full_name = 'QA012 Member 1 %_! <QA>' WHERE email = 'qa012-member-1@example.test';

INSERT INTO areas (name) VALUES ('QA012 Area in use'), ('QA012 Zero rooms');
INSERT INTO amenities (name) VALUES ('QA012 Amenity in use');

INSERT INTO rooms (owner_id, area_id, title, description, price, area_m2, address, contact_phone,
                   approval_status, availability, created_at)
SELECT u.id, a.id, CONCAT('QA012 Room ', n), 'Mô tả phòng kiểm thử <QA>', 1700000, 22.5, 'Số 31/5 Đường QA',
       '0900000112', IF(n IN (8,9), 'APPROVED', 'PENDING'),
       IF(n = 1, 'RENTED', 'AVAILABLE'),
       IF(n = 9, DATE_SUB(CURRENT_DATE, INTERVAL 2 MONTH), CURRENT_DATE)
FROM users u CROSS JOIN areas a CROSS JOIN (
    SELECT 1 AS n UNION ALL SELECT 2 UNION ALL SELECT 3 UNION ALL SELECT 4
    UNION ALL SELECT 5 UNION ALL SELECT 6 UNION ALL SELECT 7 UNION ALL SELECT 8 UNION ALL SELECT 9
) fixture WHERE u.email = 'an@example.test' AND a.name = 'QA012 Area in use' ORDER BY n;
INSERT INTO room_amenities (room_id, amenity_id)
SELECT r.id, a.id FROM rooms r CROSS JOIN amenities a
WHERE r.title LIKE 'QA012 Room %' AND a.name = 'QA012 Amenity in use';
INSERT INTO favorites (user_id, room_id)
SELECT u.id, r.id FROM users u CROSS JOIN rooms r
WHERE u.email = 'qa012-member-2@example.test' AND r.title IN ('QA012 Room 8','QA012 Room 9');
