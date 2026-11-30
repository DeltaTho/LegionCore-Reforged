-- Hillsbrad Foothills, Stormpike Apocalypse (28616): at the Headland, Corrahn's Dagger and Sofera's Naze the view went under the
-- ground while the nuke there went off; at Gavin's Naze (the first stop) it was fine.
-- Stormpike Apocalypse Camera 49152 (vehicle 1379) has one seat per finger: 9249/9262/9263/9264 -> CameraMode 133/136/137/138
-- ("Stormpike Apocalypse Camera 01-04"), each locked on a fixed world point (LockedTargetOffsetBase 2) beside that finger's nuke,
-- eye offset 0,2,1. The rows are the same in 7.3.5's CameraMode.db2 and 5.4.8's CameraMode.dbc, and the seats and the terrain
-- (extracted maps) are the same too, so this is not a data regression.
-- The stops are high enough: the camera arrives 27-50 yd above the terrain (Headland -92,-235,190 over 140.2; Corrahn's Dagger
-- -38,-490,190 over 150.8; Sofera's Naze 175,-865,185 over 157.8), and the line from each stop to its look-at point is above the
-- terrain all the way. What sets the first stop apart is the look-at point: mode 133's (-103.8,-70.6,147.0) is 5.0 yd above the
-- terrain, on the nuke's platform at Gavin's Naze, while 136's, 137's and 138's lie on the ground (0.0, 0.0 and 0.9 yd above it).
-- Inferred from those numbers (the client code was not read): the 7.3.5 client places the eye from the look-at point towards the
-- vehicle and stops it at the first terrain it meets (camera collision); from a point on the ground it stops at once, on the
-- point, and the view goes into the terrain. The eye would be 1-2 yd above the ground there, as the report describes.
-- Lift those three look-at points 5 yd, so that they are as high above the terrain as the first stop's (ours): TargetOffset z
-- 143.78 -> 148.78, 151.191 -> 156.191, 147.565 -> 152.565. The line from each stop to its new point then stays 5-6 yd or more
-- above the terrain, and the view's centre moves up about 4 degrees at the nuke (field of view 120). Mode 133 is left as it is.
-- Everything else is the 7.3.5 DB2 row.
DELETE FROM `camera_mode` WHERE `ID` IN (136, 137, 138);
INSERT INTO `camera_mode` (`ID`, `PositionOffset1`, `PositionOffset2`, `PositionOffset3`, `TargetOffset1`, `TargetOffset2`, `TargetOffset3`, `PositionSmoothing`, `RotationSmoothing`, `FieldOfView`, `Flags`, `Type`, `LockedPositionOffsetBase`, `LockedPositionOffsetDirection`, `LockedTargetOffsetBase`, `LockedTargetOffsetDirection`, `VerifiedBuild`) VALUES
(136, 0, 2, 1, -107.684, -287.81, 148.78, 1, 1, 120, 359, 2, 0, 0, 2, 0, 26972),
(137, 0, 2, 1, -33.4911, -553.033, 156.191, 1, 1, 120, 359, 2, 0, 0, 2, 0, 26972),
(138, 0, 2, 1, 232.359, -849.162, 152.565, 1, 1, 120, 359, 2, 0, 0, 2, 0, 26972);
DELETE FROM `hotfix_data` WHERE `Id` IN (9100410, 9100411, 9100412) AND `TableHash` = 4253494973;
INSERT INTO `hotfix_data` (`Id`, `TableHash`, `RecordID`, `Timestamp`, `Deleted`) VALUES
(9100410, 4253494973, 136, 0, 0),
(9100411, 4253494973, 137, 0, 0),
(9100412, 4253494973, 138, 0, 0);

UPDATE `world_legion`.`version` SET `hotfix_cache_id` = `hotfix_cache_id` + 1;
