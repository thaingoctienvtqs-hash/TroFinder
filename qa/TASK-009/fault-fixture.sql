-- Only loaded by Verify-Foundation.ps1 into its disposable loopback database.
DELIMITER //
CREATE TRIGGER qa009_fail_second_image BEFORE INSERT ON room_images
FOR EACH ROW
BEGIN
    IF NEW.sort_order = 1 AND EXISTS (
        SELECT 1 FROM rooms WHERE id = NEW.room_id AND title = 'B09 forced rollback'
    ) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'QA009 intentional image metadata failure';
    END IF;
END//
DELIMITER ;
