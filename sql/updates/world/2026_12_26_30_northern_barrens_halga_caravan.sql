-- Northern Barrens: Crossroads Caravan Pickup (13949), Halga Bloodeye's caravan ride from Far Watch Post to Grol'dom Farm.
-- Legion before: Halga's option "Yes, I'm ready. Let's do this thing!" (menu 34258/0) had no condition, so anybody could summon a
-- Lead Caravan Kodo 34430 at any time; at the last waypoint (11) the kodo gave "Caravan Escorted"
-- (53613) to every player within 10 yd, rider or not; its cleanup row (FORCE_DESPAWN aimed at the pack kodo 34432) despawns only
-- the script owner in Legion (SmartScript.cpp SMART_ACTION_FORCE_DESPAWN ignores its targets), so the pack kodo stood where the
-- ride ended or was left for its full 5 min, and the raiders could beat the kodo down.
-- Now:
--   * Halga's ride option shows, and her SmartAI start row runs, only with 13949 in the log and incomplete (QUESTTAKEN is
--     incomplete-only in Legion; MoP's option conditions on menu 10514/0, carried to the menu Legion uses);
--   * the arrival credit goes to the kodo's own passengers (CALL_KILLEDMONSTER on the vehicle itself credits each seated player);
--   * the kodo keeps the guid of its own pack kodo (SUMMONED_UNIT -> stored target 1) and sends it away at the arrival and
--     when its rider leaves the seat (death, logout, teleport; seat 5106 has no CAN_ENTER_OR_EXIT, so no voluntary exit; the kodo itself is the player's vehicle minion and the core removes it
--     200 ms after its owner leaves the seat, Unit::_ExitVehicle);
--   * the kodo takes no damage (Wowhead 13975 / 13949 comments: "you shouldn't die and caravan gets safely to Xroads").
--   * the pack kodo 34432 gets SmartAI for one data row (despawn) and an evade row that keeps it following its lead kodo
--     (SmartAI would otherwise walk it to its summon spot after a fight; no static spawn of 34432 exists).
-- Overwrites Legion's smart_scripts 34430 id 4 (target: players within 10 yd -> the kodo's passengers) and id 5 (FORCE_DESPAWN
-- of "34432 within 20 yd", a no-op on the pack kodo in Legion -> SET_DATA to the stored pack kodo), and creature_template 34432
-- AIName '' -> 'SmartAI'. The quest's own gate (after 872 and 5041) is S1's file 2026_12_26_02. Keeps the native path 34430, ids 0-3 and 6, Halga's lines (SET_DATA -> her group 0) and her other rows.
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=15 AND `SourceGroup`=34258 AND `SourceEntry`=0 AND `ConditionTypeOrReference`=9 AND `ConditionValue1`=13949;
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=22 AND `SourceGroup`=1 AND `SourceEntry`=34258 AND `SourceId`=0 AND `ConditionTypeOrReference`=9 AND `ConditionValue1`=13949;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`,`SourceGroup`,`SourceEntry`,`SourceId`,`ElseGroup`,`ConditionTypeOrReference`,`ConditionTarget`,`ConditionValue1`,`ConditionValue2`,`ConditionValue3`,`NegativeCondition`,`ErrorTextId`,`ScriptName`,`Comment`) VALUES
(15,34258,0,0,0,9,0,13949,0,0,0,0,'','Halga Bloodeye: ride option while Crossroads Caravan Pickup is incomplete in the log'),
(22,1,34258,0,0,9,0,13949,0,0,0,0,'','Halga Bloodeye: summon the caravan only while Crossroads Caravan Pickup is incomplete in the log');

DELETE FROM `smart_scripts` WHERE `entryorguid`=34430 AND `source_type`=0 AND `id` IN (4,5,7,8,9);
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`Difficulties`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_param4`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(34430,0,4,5,'',40,0,100,0,11,34430,0,0,0,33,53613,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Lead Caravan Kodo - On WP 11 - Kill credit 53613 to its passengers'),
(34430,0,5,6,'',61,0,100,0,0,0,0,0,0,45,1,1,0,0,0,0,12,1,0,0,0,0,0,0,0,'Lead Caravan Kodo - Linked - Set data 1 1 on its own pack kodo (despawn)'),
(34430,0,7,0,'',17,0,100,0,34432,0,0,0,0,64,1,0,0,0,0,0,7,0,0,0,0,0,0,0,0,'Lead Caravan Kodo - On summoned Far Watch Caravan Kodo - Store it as target 1'),
(34430,0,8,0,'',28,0,100,0,0,0,0,0,0,45,1,1,0,0,0,0,12,1,0,0,0,0,0,0,0,'Lead Caravan Kodo - On passenger removed - Set data 1 1 on its own pack kodo (despawn)'),
(34430,0,9,0,'',54,0,100,0,0,0,0,0,0,42,0,100,0,0,0,0,1,0,0,0,0,0,0,0,0,'Lead Caravan Kodo - On just summoned - Takes no damage');

UPDATE `creature_template` SET `AIName`='SmartAI' WHERE `entry`=34432 AND `ScriptName`='';
DELETE FROM `smart_scripts` WHERE `entryorguid`=34432 AND `source_type`=0 AND `id` IN (0,1);
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`Difficulties`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_param4`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(34432,0,0,0,'',38,0,100,0,1,1,0,0,0,41,1000,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Far Watch Caravan Kodo - On data 1 1 (its lead kodo) - Despawn'),
(34432,0,1,0,'',7,0,100,0,0,0,0,0,0,29,3,3,0,0,0,0,23,0,0,0,0,0,0,0,0,'Far Watch Caravan Kodo - On evade - Follow its lead kodo again');
