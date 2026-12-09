-- Azshara, 14135 Up a Tree: Buzzsaw cuts an Azshara Sapling, three Talrendis Snipers drop and go for the shredder.
-- MoP: (2026_12_14_24), adapted. Needs nothing from the other files of this scope.
--
-- Legion before this file (verified 2026-12-08): the sapling's SmartAI summoned a Talrendis Scout 35095 (the wrong creature)
-- for 300 s and cast Summon Sniper 66822 once at 50 % chance; 13 Talrendis Snipers stood in the woods as static spawns, so the
-- quest was done on those; Buzzsaw 66811 had source-13 rows on all three effects that let it hit snipers and saplings only,
-- so its heavy cut never reached the Talrendis Ancient of 14155 and its light cone hit no raider or scout.
-- Sourced: Wowhead 14135 2010-11-27 [+20] (key 1 at the targetable sapling, it falls, 3 snipers come out), 2010-12-21 [+8],
-- 2012-05-12 [+3]; DB2 66811 (effect 0 damage on enemies in the cone, effects 1 dummy / 2 damage on TARGET_UNIT_CONE_ENTRY),
-- 66822 Summon Sniper (35149, SummonProperties 3395, 8 yd random); both TDBs: no static 35149, faction 84.
-- Ours (as on MoP): three casts per sapling, the 3 s corpse, snipers running at the nearest Reprogrammed Shredder.

-- Buzzsaw 66811. SourceGroup is the effect mask: 2 = effect 1 (dummy), 4 = effect 2 (heavy cut). Effect 0 is unconditioned again.
-- Legion rows removed: (13, 7, 66811) ElseGroup 0 -> 35149 and ElseGroup 1 -> 35162 ("Cast - Only Quest Creature").
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId` = 13 AND `SourceEntry` = 66811;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`, `SourceGroup`, `SourceEntry`, `SourceId`, `ElseGroup`, `ConditionTypeOrReference`,
    `ConditionTarget`, `ConditionValue1`, `ConditionValue2`, `ConditionValue3`, `NegativeCondition`, `ErrorTextId`, `ScriptName`, `Comment`) VALUES
(13, 2, 66811, 0, 0, 31, 0, 3, 35162, 0, 0, 0, '', 'Buzzsaw - dummy on Azshara Sapling'),
(13, 2, 66811, 0, 1, 31, 0, 3, 35198, 0, 0, 0, '', 'Buzzsaw - dummy on Talrendis Ancient'),
(13, 4, 66811, 0, 0, 31, 0, 3, 35198, 0, 0, 0, '', 'Buzzsaw - heavy cut on Talrendis Ancient');

-- Azshara Sapling 35162. Legion rows removed: ids 0-3 (invincibility at 1 %, summon Talrendis Scout 35095, one 50 % Summon
-- Sniper, die). The casts are triggered because the sapling carries UNIT_FLAG_STUNNED.
DELETE FROM `smart_scripts` WHERE `entryorguid` = 35162 AND `source_type` = 0;
INSERT INTO `smart_scripts` (`entryorguid`, `source_type`, `id`, `link`, `event_type`, `event_phase_mask`, `event_chance`, `event_flags`,
    `event_param1`, `event_param2`, `event_param3`, `event_param4`, `action_type`, `action_param1`, `action_param2`, `action_param3`,
    `action_param4`, `action_param5`, `action_param6`, `target_type`, `target_param1`, `target_param2`, `target_param3`,
    `target_x`, `target_y`, `target_z`, `target_o`, `comment`) VALUES
(35162, 0, 0, 1, 8, 0, 100, 1, 66811, 0, 0, 0, 11, 66822, 2, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Azshara Sapling - On Buzzsaw Hit - Summon Sniper (No Repeat)'),
(35162, 0, 1, 2, 61, 0, 100, 0, 0, 0, 0, 0, 11, 66822, 2, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Azshara Sapling - Linked - Summon Sniper'),
(35162, 0, 2, 3, 61, 0, 100, 0, 0, 0, 0, 0, 11, 66822, 2, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Azshara Sapling - Linked - Summon Sniper'),
(35162, 0, 3, 4, 61, 0, 100, 0, 0, 0, 0, 0, 37, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Azshara Sapling - Linked - Die (falls)'),
(35162, 0, 4, 0, 61, 0, 100, 0, 0, 0, 0, 0, 41, 3000, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Azshara Sapling - Linked - Despawn in 3 s');

-- Talrendis Sniper 35149: faction as both TDBs (84; Legion 14), and a summoned one goes for the shredder that cut its tree.
-- Legion's rows 0 (Shoot) and 1 (on summon, attack the closest player within 20 yd) stay; row 2 runs after row 1.
UPDATE `creature_template` SET `faction` = 84 WHERE `entry` = 35149;
DELETE FROM `smart_scripts` WHERE `entryorguid` = 35149 AND `source_type` = 0 AND `id` = 2;
INSERT INTO `smart_scripts` (`entryorguid`, `source_type`, `id`, `link`, `event_type`, `event_phase_mask`, `event_chance`, `event_flags`,
    `event_param1`, `event_param2`, `event_param3`, `event_param4`, `action_type`, `action_param1`, `action_param2`, `action_param3`,
    `action_param4`, `action_param5`, `action_param6`, `target_type`, `target_param1`, `target_param2`, `target_param3`,
    `target_x`, `target_y`, `target_z`, `target_o`, `comment`) VALUES
(35149, 0, 2, 0, 54, 0, 100, 0, 0, 0, 0, 0, 49, 0, 0, 0, 0, 0, 0, 19, 35129, 20, 0, 0, 0, 0, 0, 'Talrendis Sniper - On Summoned - Attack closest Reprogrammed Shredder');

-- The 13 static snipers (guids 343680-343692, base dump; neither TDB spawns 35149: they exist only as the saplings' summons).
-- They go in the same file as the sapling script: without it the quest would have no snipers.
DELETE FROM `creature_addon` WHERE `guid` BETWEEN 343680 AND 343692;
DELETE FROM `creature` WHERE `id` = 35149 AND `guid` BETWEEN 343680 AND 343692;

-- The six doubled saplings (L16b) are owned by S-F's 2026_12_30_50_azshara_doubled_spawns.sql: not deleted here (one owner per entry).
