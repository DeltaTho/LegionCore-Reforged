-- Northern Barrens: Crossroads Caravan Delivery (13975), Rocco Whipshank's caravan ride from Grol'dom Farm to the Crossroads.
-- Legion before: Rocco's "Bring it on, Rocco." (menu 34578/0) had no condition, so anybody could summon a Head Caravan Kodo 34577;
-- anybody could board it (spellclick 46598, no condition); its route started on the click (ON_SPELLCLICK), which comes before the
-- player is seated (Vehicle::AddPassenger boards in a VehicleJoinEvent on the next update) and also when the boarding cast fails
-- (HandleSpellClick calls OnSpellClick whenever a click spell passed, e.g. a mounted player): the kodo set off without its rider,
-- or the boarding's vehicle charm (Unit::SetCharmedBy clears the active motion slot) dropped the first leg; at waypoint 23 the kodo
-- completed 13975 for every player within 10 yd, rider or not; a rider who left the seat (death, logout; no voluntary exit) left the kodo walking the road alone; the
-- pack kodo 34432 was never sent away (5 min) and the raiders could beat the lead kodo down.
-- Now:
--   * Rocco's option shows, and his SmartAI summon row runs, only with 13975 in the log and incomplete (MoP 04729e7eb's option
--     conditions on menu 10528/0, carried to the menu Legion uses); only such a player can board the kodo (source 18);
--   * the route starts when the passenger is seated (PASSENGER_BOARDED, as Legion's own Lead Caravan Kodo 34430 does);
--   * waypoint 23 completes 13975 for the kodo's passengers only (CALL_AREAEXPLOREDOREVENTHAPPENS on the vehicle itself credits
--     each seated player, SmartScript.cpp);
--   * when its rider leaves the seat (death, logout, teleport, or the native eject at waypoint 24; seat 5106 has no CAN_ENTER_OR_EXIT, so no voluntary exit) the kodo stops, can no longer be
--     boarded and fades 20 s later (the native finale still ends it 8 s after Balgor's data, as before), and its own pack kodo
--     (stored on SUMMONED_UNIT) is sent away (SmartAI rows of 34432 from 2026_12_26_30);
--   * the kodo takes no damage (Wowhead 13975: "No matter how many will attack you, you shouldn't die and caravan gets safely
--     to Xroads").
-- Overwrites Legion's smart_scripts 34577 id 1 (event ON_SPELLCLICK -> PASSENGER_BOARDED, same WP_START) and id 2 (target players
-- within 10 yd -> the kodo itself, i.e. its passengers). Keeps the native path 34577, ids 0 and 3-5 (pack kodo summon, eject,
-- Balgor 34431 and his lines, the 8 s despawn on his data), Rocco's lines and his fixed summon spot. 13975 after 13949 is S1's
-- file 2026_12_26_02.
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=15 AND `SourceGroup`=34578 AND `SourceEntry`=0 AND `ConditionTypeOrReference`=9 AND `ConditionValue1`=13975;
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=22 AND `SourceGroup`=1 AND `SourceEntry`=34578 AND `SourceId`=0 AND `ConditionTypeOrReference`=9 AND `ConditionValue1`=13975;
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=18 AND `SourceGroup`=34577 AND `SourceEntry`=46598 AND `ConditionTypeOrReference`=9 AND `ConditionValue1`=13975;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`,`SourceGroup`,`SourceEntry`,`SourceId`,`ElseGroup`,`ConditionTypeOrReference`,`ConditionTarget`,`ConditionValue1`,`ConditionValue2`,`ConditionValue3`,`NegativeCondition`,`ErrorTextId`,`ScriptName`,`Comment`) VALUES
(15,34578,0,0,0,9,0,13975,0,0,0,0,'','Rocco Whipshank: ride option while Crossroads Caravan Delivery is incomplete in the log'),
(22,1,34578,0,0,9,0,13975,0,0,0,0,'','Rocco Whipshank: summon the caravan only while Crossroads Caravan Delivery is incomplete in the log'),
(18,34577,46598,0,0,9,0,13975,0,0,0,0,'','Head Caravan Kodo: only a player on Crossroads Caravan Delivery can board it');

DELETE FROM `smart_scripts` WHERE `entryorguid`=34577 AND `source_type`=0 AND `id` IN (1,2,6,7,8,9,10,11);
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`Difficulties`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_param4`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(34577,0,1,0,'',27,0,100,0,0,0,0,0,0,53,1,34577,0,0,0,0,1,0,0,0,0,0,0,0,0,'Head Caravan Kodo - On passenger boarded - Start WP 34577'),
(34577,0,2,0,'',40,0,100,0,23,34577,0,0,0,15,13975,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Head Caravan Kodo - On WP 23 - Quest event 13975 for its passengers'),
(34577,0,6,0,'',17,0,100,0,34432,0,0,0,0,64,1,0,0,0,0,0,7,0,0,0,0,0,0,0,0,'Head Caravan Kodo - On summoned Far Watch Caravan Kodo - Store it as target 1'),
(34577,0,7,8,'',28,0,100,0,0,0,0,0,0,55,0,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Head Caravan Kodo - On passenger removed - Stop WP'),
(34577,0,8,9,'',61,0,100,0,0,0,0,0,0,83,16777216,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Head Caravan Kodo - Linked - Remove spellclick npcflag'),
(34577,0,9,10,'',61,0,100,0,0,0,0,0,0,41,20000,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Head Caravan Kodo - Linked - Despawn in 20 s'),
(34577,0,10,0,'',61,0,100,0,0,0,0,0,0,45,1,1,0,0,0,0,12,1,0,0,0,0,0,0,0,'Head Caravan Kodo - Linked - Set data 1 1 on its own pack kodo (despawn)'),
(34577,0,11,0,'',54,0,100,0,0,0,0,0,0,42,0,100,0,0,0,0,1,0,0,0,0,0,0,0,0,'Head Caravan Kodo - On just summoned - Takes no damage');
