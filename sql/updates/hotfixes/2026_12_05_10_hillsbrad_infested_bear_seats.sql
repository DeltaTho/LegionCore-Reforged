-- Hillsbrad Foothills, Glorious Harvest (28114): the Creeper Eggs 47203 stand upright on the Infested Bear's back (vehicle 1251,
-- creature 47204; VehicleSeat 8929-8940 belong to no other vehicle in the 7.3.5 DB2, and only 47204 has VehicleId 1251).
--
-- The seats name AttachmentID 10, which the client maps through g_vehicleGeoComponentLinks[] (wowdev DB/VehicleSeat: 10 -> 0x10)
-- to the model's attachment 16, ChestBloodBack: the retail sniff's eggs sit exactly at the old bear model's ChestBloodBack.
-- On the bear model the client draws (7.3.5 display 31588 -> CreatureModelData 8575 -> file 1266661) that attachment hangs on a
-- spine bone, and the user saw every egg there tipped about 90 degrees forward, top along the bear's forward axis, whatever
-- facing the server sent (the facing only spins the egg about its own long axis).
-- The seats now use AttachmentID 2 (g_vehicleGeoComponentLinks[2] = 0x13: attachment 19, Base): it hangs on a root bone (no
-- parent) at the model origin, so its frame is the bear's own, upright, X forward. The offsets move the eggs from there to the
-- ChestBloodBack spot of model 1266661 (-0.44, 0, 1.78 in model units; the client scales them by the display's 1.5), keeping
-- each seat's own spread; PassengerPitch is 0 so that every egg stands straight up. Everything else is the 7.3.5 DB2 row
-- (-1 in the unsigned animation and bone columns is stored as 65535 / 255, the same bits).
-- The user's choice (2026-11-29): seat the eggs and hotfix the seats, over spawned eggs that cannot move with the bear.
-- seat 0, 8929: offset (0, 0, 0) -> (-0.44, 0, 1.78), pitch 0 -> 0
-- seat 1, 8930: offset (0.2, 0.2, -0.1) -> (-0.24, 0.2, 1.68), pitch -0.384 -> 0
-- seat 2, 8937: offset (0.2, -0.2, -0.1) -> (-0.24, -0.2, 1.68), pitch -0.384 -> 0
-- seat 3, 8932: offset (0.2, 0, 0) -> (-0.24, 0, 1.78), pitch -0.4363 -> 0
-- seat 4, 8938: offset (-0.2, 0.2, -0.1) -> (-0.64, 0.2, 1.68), pitch -0.8727 -> 0
-- seat 5, 8939: offset (-0.2, -0.2, -0.1) -> (-0.64, -0.2, 1.68), pitch -0.8727 -> 0
-- seat 6, 8935: offset (0, -0.25, 0) -> (-0.44, -0.25, 1.78), pitch -0.5236 -> 0
-- seat 7, 8940: offset (0, 0.25, 0) -> (-0.44, 0.25, 1.78), pitch -0.5236 -> 0
DELETE FROM `vehicle_seat` WHERE `ID` IN (8929, 8930, 8937, 8932, 8938, 8939, 8935, 8940);
INSERT INTO `vehicle_seat` (`ID`, `Flags`, `FlagsB`, `FlagsC`, `AttachmentOffsetX`, `AttachmentOffsetY`, `AttachmentOffsetZ`, `EnterPreDelay`, `EnterSpeed`, `EnterGravity`, `EnterMinDuration`, `EnterMaxDuration`, `EnterMinArcHeight`, `EnterMaxArcHeight`, `ExitPreDelay`, `ExitSpeed`, `ExitGravity`, `ExitMinDuration`, `ExitMaxDuration`, `ExitMinArcHeight`, `ExitMaxArcHeight`, `PassengerYaw`, `PassengerPitch`, `PassengerRoll`, `VehicleEnterAnimDelay`, `VehicleExitAnimDelay`, `CameraEnteringDelay`, `CameraEnteringDuration`, `CameraExitingDelay`, `CameraExitingDuration`, `CameraOffsetX`, `CameraOffsetY`, `CameraOffsetZ`, `CameraPosChaseRate`, `CameraFacingChaseRate`, `CameraEnteringZoom`, `CameraSeatZoomMin`, `CameraSeatZoomMax`, `UiSkinFileDataID`, `EnterAnimStart`, `EnterAnimLoop`, `RideAnimStart`, `RideAnimLoop`, `RideUpperAnimStart`, `RideUpperAnimLoop`, `ExitAnimStart`, `ExitAnimLoop`, `ExitAnimEnd`, `VehicleEnterAnim`, `VehicleExitAnim`, `VehicleRideAnimLoop`, `EnterAnimKitID`, `RideAnimKitID`, `ExitAnimKitID`, `VehicleEnterAnimKitID`, `VehicleRideAnimKitID`, `VehicleExitAnimKitID`, `CameraModeID`, `AttachmentID`, `PassengerAttachmentID`, `VehicleEnterAnimBone`, `VehicleExitAnimBone`, `VehicleRideAnimLoopBone`, `VehicleAbilityDisplay`, `EnterUISoundID`, `ExitUISoundID`, `VerifiedBuild`) VALUES
(8929, 33587209, 33554432, 0, -0.44, 0, 1.78, 0, 7, 19.2900009, 0, 0, 1, 4, 0, 7, 19.2900009, 0, 0, 1, 4, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 534043, 37, 38, 65535, 102, 128, 123, 37, 38, 39, 65535, 65535, 65535, 0, 0, 0, 0, 0, 0, 0, 2, 255, 255, 255, 255, 1, 0, 0, 26972),
(8930, 33587209, 33554432, 0, -0.24, 0.2, 1.68, 0, 7, 19.2900009, 0, 0, 1, 4, 0, 7, 19.2900009, 0, 0, 1, 4, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 534043, 37, 38, 65535, 102, 128, 123, 37, 38, 39, 65535, 65535, 65535, 0, 0, 0, 0, 0, 0, 0, 2, 255, 255, 255, 255, 1, 0, 0, 26972),
(8937, 33587209, 33554432, 0, -0.24, -0.2, 1.68, 0, 7, 19.2900009, 0, 0, 1, 4, 0, 7, 19.2900009, 0, 0, 1, 4, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 534043, 37, 38, 65535, 102, 128, 123, 37, 38, 39, 65535, 65535, 65535, 0, 0, 0, 0, 0, 0, 0, 2, 255, 255, 255, 255, 1, 0, 0, 26972),
(8932, 33587209, 33554432, 0, -0.24, 0, 1.78, 0, 7, 19.2900009, 0, 0, 1, 4, 0, 7, 19.2900009, 0, 0, 1, 4, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 534043, 37, 38, 65535, 102, 128, 123, 37, 38, 39, 65535, 65535, 65535, 0, 0, 0, 0, 0, 0, 0, 2, 255, 255, 255, 255, 1, 0, 0, 26972),
(8938, 33587209, 33554432, 0, -0.64, 0.2, 1.68, 0, 7, 19.2900009, 0, 0, 1, 4, 0, 7, 19.2900009, 0, 0, 1, 4, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 534043, 37, 38, 65535, 102, 128, 123, 37, 38, 39, 65535, 65535, 65535, 0, 0, 0, 0, 0, 0, 0, 2, 255, 255, 255, 255, 1, 0, 0, 26972),
(8939, 33587209, 33554432, 0, -0.64, -0.2, 1.68, 0, 7, 19.2900009, 0, 0, 1, 4, 0, 7, 19.2900009, 0, 0, 1, 4, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 534043, 37, 38, 65535, 102, 128, 123, 37, 38, 39, 65535, 65535, 65535, 0, 0, 0, 0, 0, 0, 0, 2, 255, 255, 255, 255, 1, 0, 0, 26972),
(8935, 33587209, 33554432, 0, -0.44, -0.25, 1.78, 0, 7, 19.2900009, 0, 0, 1, 4, 0, 7, 19.2900009, 0, 0, 1, 4, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 534043, 37, 38, 65535, 102, 128, 123, 37, 38, 39, 65535, 65535, 65535, 0, 0, 0, 0, 0, 0, 0, 2, 255, 255, 255, 255, 1, 0, 0, 26972),
(8940, 33587209, 33554432, 0, -0.44, 0.25, 1.78, 0, 7, 19.2900009, 0, 0, 1, 4, 0, 7, 19.2900009, 0, 0, 1, 4, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 534043, 37, 38, 65535, 102, 128, 123, 37, 38, 39, 65535, 65535, 65535, 0, 0, 0, 0, 0, 0, 0, 2, 255, 255, 255, 255, 1, 0, 0, 26972);

-- VehicleSeat: table hash 0xD4A85CEB (VehicleSeat.db2 WDC1 header)
DELETE FROM `hotfix_data` WHERE `Id` BETWEEN 9100300 AND 9100307;
INSERT INTO `hotfix_data` (`Id`, `TableHash`, `RecordID`, `Timestamp`, `Deleted`) VALUES
(9100300, 3567803627, 8929, 0, 0),
(9100301, 3567803627, 8930, 0, 0),
(9100302, 3567803627, 8937, 0, 0),
(9100303, 3567803627, 8932, 0, 0),
(9100304, 3567803627, 8938, 0, 0),
(9100305, 3567803627, 8939, 0, 0),
(9100306, 3567803627, 8935, 0, 0),
(9100307, 3567803627, 8940, 0, 0);

UPDATE `world_legion`.`version` SET `hotfix_cache_id` = `hotfix_cache_id` + 1;
