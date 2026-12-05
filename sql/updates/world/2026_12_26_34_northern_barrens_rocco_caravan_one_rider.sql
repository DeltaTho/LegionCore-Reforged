-- Northern Barrens: Rocco Whipshank's Head Caravan Kodo (13975) carries one rider, so the rider's leaving ends the ride.
-- Vehicle 463 has two seats a click can fill: 5106 (seat 0, CAN_CONTROL + CAN_CAST, FlagsB 0x2080001) and 5107 (seat 1, FlagsB
-- 0x2000000); both carry VEHICLE_SEAT_FLAG_B_USABLE_FORCED_4 (0x2000000), which VehicleSeatEntry::IsUsableByOverride
-- (DB2Structure.cpp) accepts, so the clicker takes seat 0 and a second quest holder could still click into seat 1 of a stranger's
-- kodo. With 2026_12_26_31 that second boarding restarted the route (WP_START on PASSENGER_BOARDED) and either rider's leaving
-- stopped the kodo and faded it under the other.
-- Now the kodo takes the spellclick flag off as its first rider sits down and starts its route only once (NOT_REPEATABLE), so it
-- never has a second passenger and PASSENGER_REMOVED (ids 7-10) means the kodo is empty. Rocco gives every player his own kodo.
-- Overwrites 34577 id 1 (from 2026_12_26_31: event_flags 0 -> 1, link 0 -> 12); adds id 12.
DELETE FROM `smart_scripts` WHERE `entryorguid`=34577 AND `source_type`=0 AND `id` IN (1,12);
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`Difficulties`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_param4`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(34577,0,1,12,'',27,0,100,1,0,0,0,0,0,53,1,34577,0,0,0,0,1,0,0,0,0,0,0,0,0,'Head Caravan Kodo - On first passenger boarded - Start WP 34577'),
(34577,0,12,0,'',61,0,100,0,0,0,0,0,0,83,16777216,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Head Caravan Kodo - Linked - Remove spellclick npcflag (one rider)');
