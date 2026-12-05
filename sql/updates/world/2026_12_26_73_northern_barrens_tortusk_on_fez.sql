-- Northern Barrens, The Tortusk Takedown (13968): Tortusk rides Fez (Legion's own accessory); when Fez dies he gets down and
-- fights on foot, using Quilboar Rush (comments 2010-11-25 [+4], 2010-12-07, 2012-09-08: "kill the raptor and Tortusk fights
-- on"; Wowhead abilities: Quilboar Rush). Killing him still gives the credit.
-- Legion before: the accessory row had minion = 1, and Unit::_ExitVehicle kills a minion accessory with its vehicle
-- (setDeathState JUST_DIED, no kill, no credit): killing Fez first killed Tortusk without credit. His Rush row was dormant
-- (AIName '') and an on-aggro row, which fails while he rides (seat 4386 has no CAN_ATTACK).
-- Overwrites vehicle_template_accessory (34543, 34544, seat 0): minion 1 -> 0, summontype 8 (manual) -> 6 (corpse timed
-- despawn), summontimer 0 -> 60000 (his corpse stays 60 s; under 8 it never went); creature_template 34544 AIName '' -> SmartAI;
-- smart_scripts 34544 id 0 from "on aggro, once" to an in-combat timer; Fez's spawn 146765438 respawn 300 -> 120 s (both TDBs,
-- comment 2010-11-26 [+4] "1-2 min"). Keeps the accessory's offsets, Fez's spellclick 46598, its spot, SmartAI and wander.
-- Ours: the Rush timer (3-5 s, then every 12-16 s), and his despawn when he gets home with no living Fez within 10 yd (a
-- Tortusk left alive after Fez died would otherwise stay for good beside the next Fez's rider).
UPDATE `vehicle_template_accessory` SET `minion` = 0, `summontype` = 6, `summontimer` = 60000
WHERE `EntryOrAura` = 34543 AND `accessory_entry` = 34544 AND `seat_id` = 0;
UPDATE `creature` SET `spawntimesecs` = 120 WHERE `guid` = 146765438 AND `id` = 34543;
UPDATE `creature_template` SET `AIName` = 'SmartAI' WHERE `entry` = 34544 AND `ScriptName` = '';
UPDATE `smart_scripts` SET `event_type` = 0, `event_flags` = 0, `event_param1` = 3000, `event_param2` = 5000, `event_param3` = 12000, `event_param4` = 16000,
  `target_type` = 2, `comment` = 'Tortusk - In Combat - Cast Quilboar Rush'
WHERE `entryorguid` = 34544 AND `source_type` = 0 AND `id` = 0 AND `action_type` = 11 AND `action_param1` = 82610;
DELETE FROM `smart_scripts` WHERE `entryorguid` = 34544 AND `source_type` = 0 AND `id` = 1;
INSERT INTO `smart_scripts` (`entryorguid`, `source_type`, `id`, `link`, `Difficulties`, `event_type`, `event_phase_mask`, `event_chance`, `event_flags`, `event_param1`, `event_param2`, `event_param3`, `event_param4`, `event_param5`, `action_type`, `action_param1`, `action_param2`, `action_param3`, `action_param4`, `action_param5`, `action_param6`, `target_type`, `target_param1`, `target_param2`, `target_param3`, `target_param4`, `target_x`, `target_y`, `target_z`, `target_o`, `comment`) VALUES
(34544, 0, 1, 0, '', 21, 0, 100, 0, 0, 0, 0, 0, 0, 41, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 'Tortusk - On Reached Home without Fez - Despawn');
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId` = 22 AND `SourceGroup` = 2 AND `SourceEntry` = 34544 AND `SourceId` = 0;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`, `SourceGroup`, `SourceEntry`, `SourceId`, `ElseGroup`, `ConditionTypeOrReference`, `ConditionTarget`, `ConditionValue1`, `ConditionValue2`, `ConditionValue3`, `NegativeCondition`, `ErrorTextId`, `ScriptName`, `Comment`) VALUES
(22, 2, 34544, 0, 0, 29, 1, 34543, 10, 0, 1, 0, '', 'Tortusk - despawn at home only when no living Fez is within 10 yd');
