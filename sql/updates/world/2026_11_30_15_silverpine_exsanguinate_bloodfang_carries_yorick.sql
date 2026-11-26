-- Silverpine Forest: Waiting to Exsanguinate (27045) - Packleader Ivar Bloodfang carries Deathstalker Rane Yorick out of hiding
-- instead of her walking out beside him (playtest).
-- Retail (TDB 4.4.2 and 12.1.0: 44884 VehicleId 1059; condition 13/83781 Reverse Cast Ride Vehicle targets Yorick) and MoP
-- (zone_silverpine_forest.cpp, armoire step 29: Yorick casts Ride Vehicle Hardcoded 46598 on Bloodfang; step 33: she leaves the seat
-- and dies) seat her on Bloodfang. Legion's 44884 had no VehicleId, and its Yorick, on Bloodfang's data 3 1, walked to his side
-- (action list 4488200) while he walked back.
-- 7.3.5 checks: Vehicle 1059 exists (seat 8420); 46598 effect 0 is aura 236 (control vehicle) on the target, unchanged from 5.4.8.
-- Legion's SmartAI already uses 11/46598 for creatures (35 rows). Unit::setDeathState exits the vehicle, but she is taken off first
-- (the seat is the control-vehicle aura of 46598 on Bloodfang, so removing it from him drops her at his feet) so she dies on the floor, as in MoP.
-- 1. 44884 VehicleId 0 -> 1059 (only this scene uses 44884: the armoire 44894 summons it; no spawns).
-- 2. 4488200 (Yorick, on data 3 1): Move to 1311.05 1205.92 + face -> cast 46598 (triggered) on Bloodfang.
-- 3. 4488401 (Bloodfang): waits 1 s with her before walking back (MoP: 1.1 s); the turn after it is 1 s sooner, so the scene's total
--    timing is unchanged.
-- 4. 4488201 (Yorick's death, on her last line): leaves the seat first, then the existing kill credit / die / despawn.

-- 1. Bloodfang is a vehicle
UPDATE `creature_template` SET `VehicleId` = 1059 WHERE `entry` = 44884;

-- 2. Bloodfang grabs Yorick
DELETE FROM `smart_scripts` WHERE `entryorguid` = 4488200 AND `source_type` = 9;
INSERT INTO `smart_scripts` (`entryorguid`, `source_type`, `id`, `link`, `Difficulties`, `event_type`, `event_phase_mask`, `event_chance`, `event_flags`, `event_param1`, `event_param2`, `event_param3`, `event_param4`, `event_param5`, `action_type`, `action_param1`, `action_param2`, `action_param3`, `action_param4`, `action_param5`, `action_param6`, `target_type`, `target_param1`, `target_param2`, `target_param3`, `target_param4`, `target_x`, `target_y`, `target_z`, `target_o`, `comment`) VALUES
(4488200, 9, 0, 0, '', 0, 0, 100, 0, 0, 0, 0, 0, 0, 11, 46598, 2, 0, 0, 0, 0, 19, 44884, 20, 0, 0, 0, 0, 0, 0, 'Deathstalker Rane Yorick - Action list - Cast Ride Vehicle Hardcoded on Packleader Ivar Bloodfang');

-- 3. He holds her a moment before carrying her off
UPDATE `smart_scripts` SET `event_param1` = 1000, `event_param2` = 1000 WHERE `entryorguid` = 4488401 AND `source_type` = 9 AND `id` = 2;
UPDATE `smart_scripts` SET `event_param1` = 5000, `event_param2` = 5000 WHERE `entryorguid` = 4488401 AND `source_type` = 9 AND `id` = 3;

-- 4. She is dropped before she dies
DELETE FROM `smart_scripts` WHERE `entryorguid` = 4488201 AND `source_type` = 9;
INSERT INTO `smart_scripts` (`entryorguid`, `source_type`, `id`, `link`, `Difficulties`, `event_type`, `event_phase_mask`, `event_chance`, `event_flags`, `event_param1`, `event_param2`, `event_param3`, `event_param4`, `event_param5`, `action_type`, `action_param1`, `action_param2`, `action_param3`, `action_param4`, `action_param5`, `action_param6`, `target_type`, `target_param1`, `target_param2`, `target_param3`, `target_param4`, `target_x`, `target_y`, `target_z`, `target_o`, `comment`) VALUES
(4488201, 9, 0, 0, '', 0, 0, 100, 0, 0, 0, 0, 0, 0, 28, 46598, 0, 0, 0, 0, 0, 19, 44884, 20, 0, 0, 0, 0, 0, 0, 'Deathstalker Rane Yorick - Action list - Leave Packleader Ivar Bloodfang''s seat'),
(4488201, 9, 1, 0, '', 0, 0, 100, 0, 0, 0, 0, 0, 0, 33, 44882, 0, 0, 0, 0, 0, 18, 30, 0, 0, 0, 0, 0, 0, 0, 'Deathstalker Rane Yorick - Action list - Kill credit to players within 30 yd'),
(4488201, 9, 2, 0, '', 0, 0, 100, 0, 1000, 1000, 0, 0, 0, 37, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 'Deathstalker Rane Yorick - Action list - Die'),
(4488201, 9, 3, 0, '', 0, 0, 100, 0, 0, 0, 0, 0, 0, 41, 1000, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 'Deathstalker Rane Yorick - Action list - Despawn in 1 s');
