-- Hillsbrad Foothills, Stormpike Apocalypse (28616): put CameraModes 136, 137 and 138 back to the 7.3.5 DB2 rows.
-- 2026_12_06_20 lifted their look-at points 5 yd on the guess that the client's camera collision stopped the eye at a point on
-- the ground. It did not fix the view going under the ground at the Headland, Corrahn's Dagger and Sofera's Naze (tested), and
-- mode 133's point (the first stop, which was always fine) lies on a surface too: on the nuke's platform at Gavin's Naze
-- (vmap surface 147.0), not 5 yd above it. The cause was the rider's gravity on the seat change (zone_hillsbrad_scene.cpp,
-- ChangeRiderSeat), so the data goes back to Blizzard's.
-- The clients that took the 2026_12_06_20 hotfix keep those values in their hotfix cache until told otherwise: the rows are
-- sent again with the DB2's values under new hotfix ids (a row taken out of hotfix_data would not reach those clients, and a
-- Deleted row would take the camera mode away).
DELETE FROM `camera_mode` WHERE `ID` IN (136, 137, 138);
INSERT INTO `camera_mode` (`ID`, `PositionOffset1`, `PositionOffset2`, `PositionOffset3`, `TargetOffset1`, `TargetOffset2`, `TargetOffset3`, `PositionSmoothing`, `RotationSmoothing`, `FieldOfView`, `Flags`, `Type`, `LockedPositionOffsetBase`, `LockedPositionOffsetDirection`, `LockedTargetOffsetBase`, `LockedTargetOffsetDirection`, `VerifiedBuild`) VALUES
(136, 0, 2, 1, -107.68399810791, -287.80999755859, 143.7799987793, 1, 1, 120, 359, 2, 0, 0, 2, 0, 26972),
(137, 0, 2, 1, -33.49110031128, -553.03302001953, 151.1909942627, 1, 1, 120, 359, 2, 0, 0, 2, 0, 26972),
(138, 0, 2, 1, 232.35899353027, -849.16198730469, 147.56500244141, 1, 1, 120, 359, 2, 0, 0, 2, 0, 26972);
DELETE FROM `hotfix_data` WHERE `Id` IN (9100410, 9100411, 9100412, 9100420, 9100421, 9100422) AND `TableHash` = 4253494973;
INSERT INTO `hotfix_data` (`Id`, `TableHash`, `RecordID`, `Timestamp`, `Deleted`) VALUES
(9100420, 4253494973, 136, 0, 0),
(9100421, 4253494973, 137, 0, 0),
(9100422, 4253494973, 138, 0, 0);

UPDATE `world_legion`.`version` SET `hotfix_cache_id` = `hotfix_cache_id` + 1;
