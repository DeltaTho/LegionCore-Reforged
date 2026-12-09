-- Azshara, Shore Leave (24449): the Military Gyrocopter behind Captain Tork summons the rider's own copter.
-- Port of MoP (2026_12_16_27), rebuilt for Legion.
-- Legion today: the parked copter 37145 (guid 100004) is itself the ride (VehicleId 564, click 46598; SmartAI:
-- passenger boarded -> path 37145; point 15 -> 68576 Eject All Passengers -> despawn). One rider at a time, the copter
-- is gone for its whole flight and respawn, and anybody can take it. TDB 12.1.0: 37145 has VehicleId 0, unit_flags
-- 0x200, speed_run 4.28571 (4.4.2 the same): it is not a vehicle. The 7.3.5 DB2 has 69946 Summon Military Gyrocopter
-- (summons 37147, SummonProperties 1201 = control 4 "vehicle": Spell::EffectSummonType seats the caster on it).
-- Now: clicking the parked copter makes the clicker cast 69946; his own 37147 flies Legion's 15 waypoints (kept, path
-- 37145) and sets him down beside Uncle Bedlam. The parked copter stays for the next player; only a player with Shore
-- Leave in the log can click it.
-- Sourced: Wowhead 24449 2010-12-02 [+12] (the copter behind the quest giver is the way back); 69946 and TDB's
-- template. Ours: the quest condition, 3.5 run speed (mop_world's), the ending rows (Legion's own, moved to 37147).
-- Not ported: MoP's hiding of the parked copter for 10 s (ours there, no source).

-- 1. The parked copter. Legion rows removed: smart_scripts 37145/0/0-2 (the ride, moved to 37147 below) and
--    npc_spellclick_spells (37145, 46598).
UPDATE `creature_template` SET `VehicleId` = 0, `unit_flags` = `unit_flags` | 512, `speed_run` = 4.28571, `AIName` = '' WHERE `entry` = 37145;
DELETE FROM `smart_scripts` WHERE `entryorguid` = 37145 AND `source_type` = 0;
DELETE FROM `npc_spellclick_spells` WHERE `npc_entry` = 37145;
INSERT INTO `npc_spellclick_spells` (`npc_entry`,`spell_id`,`cast_flags`,`user_type`,`add_npc_flag`) VALUES
(37145, 69946, 1, 0, 1);
--    Shore Leave is complete from the accept (its one objective is its own start item), so both states are named.
--    MoP's CONDITION_QUESTSTATE 47 is TERRAIN_SWAP in Legion.
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId` = 18 AND `SourceGroup` = 37145;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`,`SourceGroup`,`SourceEntry`,`SourceId`,`ElseGroup`,`ConditionTypeOrReference`,`ConditionTarget`,`ConditionValue1`,`ConditionValue2`,`ConditionValue3`,`NegativeCondition`,`ErrorTextId`,`ScriptName`,`Comment`) VALUES
(18,37145,69946,0,0,9,0,24449,0,0,0,0,'','Military Gyrocopter (parked): the ride needs Shore Leave in the log (incomplete)'),
(18,37145,69946,0,1,28,0,24449,0,0,0,0,'','Military Gyrocopter (parked): the ride needs Shore Leave in the log (complete)');

-- 2. The rider's copter 37147 (never spawned; summoned by 69946 only). IMMUNE_TO_NPC as the parked one: SmartAI holds
--    a path while its creature is in combat.
UPDATE `creature_template` SET `minlevel` = 20, `maxlevel` = 20, `VehicleId` = 564, `unit_flags` = `unit_flags` | 512,
    `speed_run` = 3.5, `AIName` = 'SmartAI' WHERE `entry` = 37147;
DELETE FROM `creature_template_movement` WHERE `CreatureId` = 37147;
INSERT INTO `creature_template_movement` (`CreatureId`,`Ground`,`Swim`,`Flight`,`Rooted`,`Random`) VALUES
(37147, 1, 1, 1, 0, 0);
DELETE FROM `smart_scripts` WHERE `entryorguid` = 37147 AND `source_type` = 0;
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`Difficulties`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_param4`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(37147,0,0,0,'',27,0,100,0,0,0,0,0,0,53,1,37145,0,0,0,0,1,0,0,0,0,0,0,0,0,
 'Military Gyrocopter - On passenger boarded - Start path 37145 (run)'),
(37147,0,1,2,'',40,0,100,0,15,37145,0,0,0,11,68576,0,0,0,0,0,1,0,0,0,0,0,0,0,0,
 'Military Gyrocopter - On waypoint 15 reached - Cast Eject All Passengers'),
(37147,0,2,0,'',61,0,100,0,0,0,0,0,0,41,5000,0,0,0,0,0,1,0,0,0,0,0,0,0,0,
 'Military Gyrocopter - Linked - Despawn in 5 s');

-- 3. Shore Leave 24449 opens after all five Eldarath quests: that is NextQuestID 24449 + ExclusiveGroup -14480 on
--    14480, 14484-14487, written by 2026_12_30_65 (F2). Legion's own PrevQuestID 14487 on 24449 names one of the five
--    again; mop_world has 0. Without file 65 the quest is still held by 14487's NextQuestID 24449 (Legion's row).
UPDATE `quest_template_addon` SET `PrevQuestID` = 0 WHERE `ID` = 24449 AND `PrevQuestID` = 14487;
