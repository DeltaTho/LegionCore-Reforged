-- Hillsbrad Foothills, The Road to Purgation (28375) and Heroes of the Horde!: on Kasha's back (48467 vehicle 1329 seat 9110,
-- 48504 vehicle 1332 seat 9115) the camera sat too low: Kasha filled the top of the view and the player was cut off.
-- Both seats use CameraMode 122 (position -5,-14,5 from the vehicle, aimed at 0,0,2; FoV 110), and no other seat or vehicle in
-- the 7.3.5 DB2 uses it. The DB2 row is the same as 5.4.8's CameraMode.dbc, and Kasha's model (display 29794 -> model 2828,
-- RidingUndeadDrake.m2) and seats are too, so this is the 7.3.5 client framing the same data lower, not a data regression.
-- Raise the camera and its aim by 3-4 yd so that Kasha and her rider sit in the middle of the view: position z 5 -> 8, target z
-- 2 -> 6 (ours, tuned from the user's report; the server now loads CameraMode.db2 so that it can send this hotfix). Everything
-- else is the 7.3.5 DB2 row.
DELETE FROM `camera_mode` WHERE `ID` = 122;
INSERT INTO `camera_mode` (`ID`, `PositionOffset1`, `PositionOffset2`, `PositionOffset3`, `TargetOffset1`, `TargetOffset2`, `TargetOffset3`, `PositionSmoothing`, `RotationSmoothing`, `FieldOfView`, `Flags`, `Type`, `LockedPositionOffsetBase`, `LockedPositionOffsetDirection`, `LockedTargetOffsetBase`, `LockedTargetOffsetDirection`, `VerifiedBuild`) VALUES
(122, -5, -14, 8, 0, 0, 6, 0.2, 0.2, 110, 356, 2, 0, 0, 0, 0, 26972);
DELETE FROM `hotfix_data` WHERE `Id` = 9100400 AND `TableHash` = 4253494973;
INSERT INTO `hotfix_data` (`Id`, `TableHash`, `RecordID`, `Timestamp`, `Deleted`) VALUES
(9100400, 4253494973, 122, 0, 0);

UPDATE `world_legion`.`version` SET `hotfix_cache_id` = `hotfix_cache_id` + 1;
