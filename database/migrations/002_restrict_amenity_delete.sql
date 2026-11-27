-- One-time upgrade for an existing TroFinder v0.1 database with the original CASCADE FK.
-- Verify SHOW CREATE TABLE trofinder.room_amenities before applying.
USE trofinder;

ALTER TABLE room_amenities
    DROP FOREIGN KEY fk_room_amenities_amenity,
    ADD CONSTRAINT fk_room_amenities_amenity_restrict
        FOREIGN KEY (amenity_id) REFERENCES amenities (id) ON DELETE RESTRICT;
