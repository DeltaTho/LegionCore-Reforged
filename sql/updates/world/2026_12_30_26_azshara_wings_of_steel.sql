-- Azshara (Legion port, scope C3), Airborne Again 24497: Wings of Steel flies with its Airborne Priest pilot and gives its
-- rider a parachute. MoP (2026_12_16_80), rebuilt on Legion's own rows.
-- Legion (read 2026-12-08): VehicleId 490 = one seat (5466); no accessory; the ten sniffed pilots stand 0.55 yd beside and
-- 1 yd below their planes; SmartAI 0 starts path 37139 (17 points) on PASSENGER_BOARDED, 1-3 at point 17 (2998,-4136,141.6,
-- 40 yd over Valormok): INVOKER_CAST Slow Fall 12438 on OWNER_OR_SUMMONER, Eject All Passengers 68576, despawn. A spawned
-- plane has no owner (SmartScript.cpp:3299 GetAnyOwner), so the target list is empty and the rider fell the 40 yd bare.
-- Both TDBs: VehicleId 576 (7.3.5 Vehicle.db2: seats 6786 pilot, 6787 passenger) and the accessory row.

-- 1. Vehicle 576 and the pilot (Legion's table: EntryOrAura and four offset columns).
UPDATE `creature_template` SET `VehicleId` = 576 WHERE `entry` = 37139 AND `VehicleId` = 490;
DELETE FROM `vehicle_template_accessory` WHERE `EntryOrAura` = 37139;
INSERT INTO `vehicle_template_accessory` (`EntryOrAura`,`accessory_entry`,`seat_id`,`offsetX`,`offsetY`,`offsetZ`,`offsetO`,`minion`,`description`,`summontype`,`summontimer`) VALUES
(37139,37140,0,0,0,0,0,1,'Wings of Steel - Airborne Priest',5,0);

-- 2. The ten static pilots, by Legion guid (each 0.55 yd from a plane at z 69.4-69.5; no addon, formation or script names
--    them): with the accessory they would double the pilot and stay behind when the plane leaves. The other eight
--    Airborne Priests stay.
DELETE FROM `creature` WHERE `id` = 37140 AND `guid` IN (101058,101060,101076,101081,101084,101086,101095,101100,101104,101106);

-- 3. Take-off only when a player boards (the accessory boards at spawn and raises the same event: Vehicle.cpp
--    InstallAccessory -> HandleSpellClick); the plane remembers its rider and gives him Parachute 61243 before it empties
--    its seats. Removes: smart_scripts 37139/0/0 and 0/1 (Legion's, rewritten); 0/2 and 0/3 (eject, despawn) stay.
DELETE FROM `smart_scripts` WHERE `entryorguid` = 37139 AND `source_type` = 0 AND `id` IN (0,1,4);
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_param4`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(37139,0,0,4,27,0,100,0,0,0,0,0,0,53,1,37139,0,0,0,0,1,0,0,0,0,0,0,0,0,'Wings of Steel - On Passenger Boarded (player) - Waypoint Start'),
(37139,0,4,0,61,0,100,0,0,0,0,0,0,64,1,0,0,0,0,0,7,0,0,0,0,0,0,0,0,'Wings of Steel - Linked - Store Rider As Target 1'),
(37139,0,1,2,40,0,100,0,17,37139,0,0,0,11,61243,2,0,0,0,0,12,1,0,0,0,0,0,0,0,'Wings of Steel - On Waypoint 17 Reached - Cast ''Parachute'' On Stored Rider');
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId` = 22 AND `SourceGroup` = 1 AND `SourceEntry` = 37139 AND `SourceId` = 0;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`,`SourceGroup`,`SourceEntry`,`SourceId`,`ElseGroup`,`ConditionTypeOrReference`,`ConditionTarget`,`ConditionValue1`,`ConditionValue2`,`ConditionValue3`,`NegativeCondition`,`ErrorTextId`,`ScriptName`,`Comment`) VALUES
(22,1,37139,0,0,31,0,4,0,0,0,0,'','Wings of Steel - the flight starts only when a player boards (not the pilot accessory)');
-- Speeds as both TDBs (Legion 1.2 / 2: UWOW values; the path was timed by nobody).  Kept: Legion's, the flight is a taxi.
