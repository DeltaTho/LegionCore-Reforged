-- Hillsbrad Foothills: VehicleSeat 8929-8940 (the Infested Bear's egg seats) are the 7.3.5 DB2 rows again. The bear is drawn with
-- its MoP model now (world 2026_12_05_11, display 70191), whose ChestBloodBack holds the eggs upright with the seats' own
-- attachment and pitches, as on MoP. This removes the override of 2026_12_05_10 (rows and hotfix_data entries, not a "deleted"
-- hotfix, which would remove the seats from the client), and the new cache id makes clients drop the cached override.
DELETE FROM `vehicle_seat` WHERE `ID` IN (8929, 8930, 8932, 8935, 8937, 8938, 8939, 8940);
DELETE FROM `hotfix_data` WHERE `Id` BETWEEN 9100300 AND 9100307 AND `TableHash`=3567803627;

UPDATE `world_legion`.`version` SET `hotfix_cache_id` = `hotfix_cache_id` + 1;
