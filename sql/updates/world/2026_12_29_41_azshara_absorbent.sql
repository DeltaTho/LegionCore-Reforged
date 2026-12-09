-- Azshara, quest 14323 Absorbent: Vile Splashes dissolve toward the sponge and pay out when tagged; quest gate C7.
-- Ships with npc_azshara_vile_splash (event brief in B1-sea-shrine-ergll-and-xylem-intro.md).
-- Adapted from MoP (2026_12_15_01_world.sql) for Legion 7.3.5:
--   - Quest 14323 already has Flags = 65536 (log turn-in) in Legion.
--   - Does NOT set flags_extra = 4194304 (0x400000 is EVENT_LOOT in Legion; Creature::IsDamageEnoughForLootingAndReward
--     at Creature.h:833 already rewards on any 1+ player damage).
--   - Replaces UWOW's broken 4-row SmartAI on 36131 (triggered on AGGRO, cast 68419 self-kill before 68413/68412 and
--     FORCE_DESPAWN 1000) and its orphaned source-22 condition (22, 1, 36131) with SPELLHIT 68411 -> 68412 + 68419
--     plus combat Water Bolt 32011.
--   - Fixes quest-checks.md C7: 14323 requires 14130 Friends Come In All Colors (offered in parallel with 14131/14132).

-- 1. 68411 (Spongy! pulse): hit only Vile Splash 36131, and only while caster carries fewer than 20 Simmering Water Droplets.
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId` = 13 AND `SourceGroup` = 1 AND `SourceEntry` = 68411;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`, `SourceGroup`, `SourceEntry`, `SourceId`, `ElseGroup`, `ConditionTypeOrReference`,
 `ConditionTarget`, `ConditionValue1`, `ConditionValue2`, `ConditionValue3`, `NegativeCondition`, `ErrorTextId`, `ScriptName`, `Comment`) VALUES
(13, 1, 68411, 0, 0, 31, 0, 3, 36131, 0, 0, 0, '', 'Absorb Water Elemental - target Vile Splash only'),
(13, 1, 68411, 0, 0, 2, 1, 49172, 20, 0, 1, 0, '', 'Absorb Water Elemental - caster carries fewer than 20 Simmering Water Droplets');

-- 2. Vile Splash 36131: replace broken UWOW AGGRO SmartAI (ids 0-3) and its condition with SPELLHIT 68411 + Water Bolt.
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId` = 22 AND `SourceGroup` = 1 AND `SourceEntry` = 36131;
DELETE FROM `smart_scripts` WHERE `entryorguid` = 36131 AND `source_type` = 0 AND `id` IN (0, 1, 2, 3);
INSERT INTO `smart_scripts` (`entryorguid`, `source_type`, `id`, `link`, `Difficulties`, `event_type`, `event_phase_mask`, `event_chance`, `event_flags`,
 `event_param1`, `event_param2`, `event_param3`, `event_param4`, `event_param5`, `action_type`, `action_param1`, `action_param2`, `action_param3`,
 `action_param4`, `action_param5`, `action_param6`, `target_type`, `target_param1`, `target_param2`, `target_param3`, `target_param4`,
 `target_x`, `target_y`, `target_z`, `target_o`, `comment`) VALUES
(36131, 0, 0, 1, '', 8, 0, 100, 0, 68411, 0, 0, 0, 0, 11, 68412, 2, 0, 0, 0, 0, 7, 0, 0, 0, 0, 0, 0, 0, 0, 'Vile Splash - On Spellhit Absorb Water Elemental - Cast Credit on Invoker (triggered)'),
(36131, 0, 1, 0, '', 61, 0, 100, 0, 0, 0, 0, 0, 0, 11, 68419, 3, 0, 0, 0, 0, 7, 0, 0, 0, 0, 0, 0, 0, 0, 'Vile Splash - Linked - Cast Absorb Water Elemental Channel on Invoker (dissolve + self-kill)'),
(36131, 0, 2, 0, '', 0, 0, 100, 0, 2000, 3000, 9000, 12000, 0, 11, 32011, 0, 0, 0, 0, 0, 2, 0, 0, 0, 0, 0, 0, 0, 0, 'Vile Splash - In Combat - Cast Water Bolt');

UPDATE `creature_template` SET `AIName` = 'SmartAI', `ScriptName` = 'npc_azshara_vile_splash' WHERE `entry` = 36131;

-- 3. Re-apply Spongy! 68413 on resurrection / login / zone entry in Azshara while 14323 is in the log (COMPLETE | INCOMPLETE = 10).
DELETE FROM `spell_area` WHERE `spell` = 68413;
INSERT INTO `spell_area` (`spell`, `area`, `quest_start`, `quest_end`, `aura_spell`, `racemask`, `classmask`, `active_event`, `gender`, `autocast`, `quest_start_status`, `quest_end_status`) VALUES
(68413, 16, 14323, 0, 0, 0, 0, 0, 2, 1, 10, 0);

-- 4. C7 prerequisite: 14323 opens after 14130 Friends Come In All Colors (parallel with 14131 and 14132).
UPDATE `quest_template_addon` SET `PrevQuestID` = 14130 WHERE `ID` = 14323;
