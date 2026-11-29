-- Echo Isles: Breaking the Line 25035. Jornun at Darkspear Hold offers his raptor while the quest is in the log ("Yes. Do you have a
-- raptor that can take me there?"); the Bloodtalon Thrasher carries the player to Morakki at Spitescale Cove and leaves
-- (zone_echo_isles_rides.cpp: npc_echo_isles_jornun, npc_echo_isles_bloodtalon_thrasher, player_echo_isles_rides).
-- Sourced: Jornun's menu 11131 and its option (broadcast 38979), which Legion has but did not show (Jornun had npcflag 0 and
-- gossip_menu_id 0); the summon 73208 of 38991 as a vehicle (7.3.5 DB2 SummonProperties 161 = vehicle; the spell's name "Summon
-- Possessed Bloodtalon Thrasher"). Legion's 38991 had VehicleId 0, so the vehicle summon would have seated nobody.
-- Not sourced: VehicleId 664 (one seat, 7577, CAN_CONTROL | CAN_ENTER_OR_EXIT in the 7.3.5 DB2) is mop_world's value; both TDBs
-- have 0 for 38991 (and no script for it).
-- The option shows while 25035 is incomplete or complete (25035 has no objectives and completes on accept; MoP's condition 47
-- QUESTSTATE mask 10 is Legion's TERRAIN_SWAP, so it becomes QUESTTAKEN 9 or QUEST_COMPLETE 28 as two else-groups).
-- Ours (MoP's): the route and the server-driven ride (in the script). Jornun's "Just let me know when ya ready, mon." is Legion's
-- sniffed creature_text 38989 group 3 (broadcast 39243), said by the script: no text rows change.
UPDATE `creature_template` SET `npcflag` = 1, `gossip_menu_id` = 11131, `AIName` = '', `ScriptName` = 'npc_echo_isles_jornun' WHERE `entry` = 38989;
UPDATE `creature_template` SET `VehicleId` = 664, `AIName` = '', `ScriptName` = 'npc_echo_isles_bloodtalon_thrasher' WHERE `entry` = 38991;

DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId` = 15 AND `SourceGroup` = 11131 AND `SourceEntry` = 0;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`, `SourceGroup`, `SourceEntry`, `SourceId`, `ElseGroup`, `ConditionTypeOrReference`, `ConditionTarget`, `ConditionValue1`, `ConditionValue2`, `ConditionValue3`, `NegativeCondition`, `ErrorTextId`, `ScriptName`, `Comment`) VALUES
(15, 11131, 0, 0, 0, 9, 0, 25035, 0, 0, 0, 0, '', 'Jornun - raptor ride while Breaking the Line is taken'),
(15, 11131, 0, 0, 1, 28, 0, 25035, 0, 0, 0, 0, '', 'Jornun - raptor ride while Breaking the Line is complete');
