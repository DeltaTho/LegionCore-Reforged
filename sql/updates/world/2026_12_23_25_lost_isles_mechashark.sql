-- The Lost Isles, 24817 A Goblin in Shark's Clothing: the Mechashark X-Steam gets The Hammer's 5-20 scaling row, warns
-- its driver at the edge of the Dire Strait and throws him onto the beach when it falls apart or is destroyed.
-- Legion today: 38318 (VehicleAI, no script) has no creature_template_scaling row while The Hammer 36682 has a 5-20 row
-- (sniffed, VerifiedBuild 27602; legion_lint L9). The row changes little in the fight: a scaling creature fights another
-- creature at the level it computes against that creature (Creature::GetLevelForTarget), and its own level is its
-- template maxlevel, so The Hammer hits the shark at the shark's 7 with or without the row, and the shark now hits The
-- Hammer at 8 instead of 7; the player's level enters neither side. Mostly it changes the level shown to the driver.
-- No boundary: the shark can be driven anywhere; no driver messages; no exit point.
-- Sourced: The Hammer's own scaling row (same bracket); broadcast_text 38282 ("Return to the Dire Strait or the Mechashark
-- X-Steam will mysteriously fall apart.", 71749 Leaving Dire Strait Warning) and 40146 ("Use the Mechashark's REPAIR!",
-- 74899); the jump point = the middle Mechashark X-Steam Controller (Legion gameobject spawn of 202108 at the TDB spot).
-- Ours (as MoP 2026_12_12_90 / 2026_12_13_62): the chat type (boss whisper 42), 71685's point.
-- The texts and the point are used by the C++ npc_li_mechashark (lost_isles.cpp), which this file names on the template.
DELETE FROM `creature_template_scaling` WHERE `Entry` = 38318;
INSERT INTO `creature_template_scaling` (`Entry`,`LevelScalingMin`,`LevelScalingMax`,`LevelScalingDeltaMin`,`LevelScalingDeltaMax`,`LevelScalingDuration`,`VerifiedBuild`) VALUES
(38318, 5, 20, 0, 0, 0, 0);
DELETE FROM `creature_text` WHERE `CreatureID` = 38318 AND `GroupID` IN (0, 1);
INSERT INTO `creature_text` (`CreatureID`,`GroupID`,`ID`,`Text`,`Type`,`Language`,`Probability`,`Emote`,`Duration`,`Sound`,`BroadcastTextID`,`MinTimer`,`MaxTimer`,`SpellID`,`comment`) VALUES
(38318, 0, 0, 'Return to the Dire Strait or the Mechashark X-Steam will mysteriously fall apart.', 42, 0, 100, 0, 0, 0, 38282, 0, 0, 0, 'Mechashark X-Steam - leaving the Dire Strait (71749)'),
(38318, 1, 0, 'Use the Mechashark''s REPAIR!', 42, 0, 100, 0, 0, 0, 40146, 0, 0, 0, 'Mechashark X-Steam - below 50 % health (74899)');
DELETE FROM `spell_target_position` WHERE `id` = 71685;
INSERT INTO `spell_target_position` (`id`,`target_map`,`target_position_x`,`target_position_y`,`target_position_z`,`target_orientation`) VALUES
(71685, 648, 915.634, 2414.59, 0.12, 4.7);
UPDATE `creature_template` SET `ScriptName` = 'npc_li_mechashark' WHERE `entry` = 38318;
