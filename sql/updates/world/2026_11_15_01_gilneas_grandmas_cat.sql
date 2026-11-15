-- Gilneas: Grandma's Cat (14401) - picking up Chance brings Lucius the Cruel, who takes the cat; Grandma Wahl comes to fight
-- him; killing Lucius drops the cat. NEEDS the C++ of the same change (npc_chance_the_cat, npc_lucius_the_cruel,
-- npc_wahl_grandmas_cat in gilneas_duskhaven.cpp, ported from the MoP fork's #477).
-- Replaces Legion's two SmartAI rows: Chance 36459 id 0 (gossip hello -> summon Lucius; the click 68743 never reached it,
-- and every hello summoned another Lucius) and Lucius 36461 id 0 (reset -> attack the closest player).
UPDATE `creature_template` SET `AIName` = '', `ScriptName` = 'npc_chance_the_cat', `npcflag` = 16777216 WHERE `entry` = 36459;
UPDATE `creature_template` SET `AIName` = '', `ScriptName` = 'npc_lucius_the_cruel' WHERE `entry` = 36461;
UPDATE `creature_template` SET `ScriptName` = 'npc_wahl_grandmas_cat' WHERE `entry` = 36458;
DELETE FROM `smart_scripts` WHERE `entryorguid` = 36459 AND `source_type` = 0 AND `id` = 0;
DELETE FROM `smart_scripts` WHERE `entryorguid` = 36461 AND `source_type` = 0 AND `id` = 0;
-- The cat can be picked up only by a player on the quest (QUESTTAKEN = incomplete; condition target 0 = the clicker).
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId` = 18 AND `SourceGroup` = 36459 AND `SourceEntry` = 68743;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`, `SourceGroup`, `SourceEntry`, `SourceId`, `ElseGroup`, `ConditionTypeOrReference`, `ConditionTarget`, `ConditionValue1`, `ConditionValue2`, `ConditionValue3`, `NegativeCondition`, `ErrorTextId`, `ScriptName`, `Comment`) VALUES
(18, 36459, 68743, 0, 0, 9, 0, 14401, 0, 0, 0, 0, '', 'Catch Chance - clicker has Grandma''s Cat (14401) incomplete');
