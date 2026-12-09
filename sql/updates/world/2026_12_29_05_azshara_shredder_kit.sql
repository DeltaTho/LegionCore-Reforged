-- Azshara: 14129 Runaway Shredder! seats the player in his own Reprogrammed Shredder (also used by 14134, 14135, 14146, 14155).
-- MoP: (2026_12_14_23) and (spell script), rebuilt as C++ in zone_azshara.cpp (S-A1e block).
--
-- Legion before this file (verified 2026-12-09 on world_legion): the Runaway Shredder 35111 turned friendly at 10 % and gave
-- the kill credit to whoever hit it last, without any boarding; its gear showed from the start (spellclick row with
-- add_npc_flag); Reprogramming 66778's dummy hit every unit within 10 yd; any player could click into any Reprogrammed
-- Shredder 35129 (spellclick 46598), and every one despawned 45 s after it appeared, rider or not (SmartAI id 1).
--
-- What the player sees now: a Runaway Shredder fights until its last point of health, then gives up ("Syntax Error ...
-- Entering passive mode. *Click!*"), turns friendly and shows the gear. A click (only with one of the five quests in the log)
-- is a 2 s Reprogramming; a Reprogrammed Shredder appears in front of him, the runaway vanishes, he is seated at once and
-- "Runaway Shredder Captured" is credited on boarding. Leaving the seat (Leave, death, logout) removes the shredder a second
-- later; a lost one is replaced by beating another runaway, or by a Backup Shredder at the gate (2026_12_29_03).
-- Sourced: quest text of 14129, Wowhead 2011-04-02 [+4]; DB2 66778 / 66787; both TDBs for 35129 (faction 35, npcflag 0, no
-- spellclick row, no spawn) and 35111 (npcflag 0). Ours: the surrender at 1 health, the 0.2 / 5 / 1 s timers, the click
-- conditions.

-- 35111 Runaway Shredder: script npc_azshara_runaway_shredder (derived from SmartAI: row 0, Saw Blade on aggro, stays).
-- Legion rows removed: smart_scripts 35111 ids 1-7 (friendly at 10 %, say, despawn 30 s, spellclick cast + despawn 1 s,
-- invincibility 1 % on spawn, kill credit to the invoker): the script replaces them.
UPDATE `creature_template` SET `npcflag` = 0, `ScriptName` = 'npc_azshara_runaway_shredder' WHERE `entry` = 35111;
DELETE FROM `smart_scripts` WHERE `entryorguid` = 35111 AND `source_type` = 0 AND `id` BETWEEN 1 AND 7;
-- the gear is the script's to show (only on a beaten runaway); Legion's row added it to the template at load
UPDATE `npc_spellclick_spells` SET `add_npc_flag` = 0 WHERE `npc_entry` = 35111 AND `spell_id` = 66778;

-- 35129 Reprogrammed Shredder: script npc_azshara_reprogrammed_shredder (a VehicleAI). Faction and npcflag as both TDBs
-- (Legion 1801 / 16777216; the summon takes its pilot's faction anyway).
-- Legion rows removed: smart_scripts 35129 ids 0 (despawn every 5 s while in Orgrimmar; its condition never passes, an
-- update event has no invoker) and 1 (despawn 45 s after it appears), condition (22, 1, 35129), and the spellclick row
-- 35129 / 46598 that let anyone ride another player's shredder.
UPDATE `creature_template` SET `faction` = 35, `npcflag` = 0, `AIName` = '', `ScriptName` = 'npc_azshara_reprogrammed_shredder' WHERE `entry` = 35129;
DELETE FROM `smart_scripts` WHERE `entryorguid` = 35129 AND `source_type` = 0 AND `id` IN (0, 1);
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId` = 22 AND `SourceGroup` = 1 AND `SourceEntry` = 35129 AND `SourceId` = 0;
DELETE FROM `npc_spellclick_spells` WHERE `npc_entry` = 35129 AND `spell_id` = 46598;

-- 66778 Reprogramming: one shredder per cast, the clicked one.
DELETE FROM `spell_script_names` WHERE `spell_id` = 66778 AND `ScriptName` = 'spell_azshara_reprogramming';
INSERT INTO `spell_script_names` (`spell_id`, `ScriptName`) VALUES (66778, 'spell_azshara_reprogramming');

-- The click works for a player with one of the quests in the log ("in the log" = QUESTTAKEN 9, incomplete, or
-- QUEST_COMPLETE 28): the runaways for 14129-14155, the Backup Shredders for 14134-14155 (they stand at the gate).
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId` = 18 AND `SourceGroup` IN (35111, 35196) AND `SourceEntry` = 66778;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`, `SourceGroup`, `SourceEntry`, `SourceId`, `ElseGroup`, `ConditionTypeOrReference`,
    `ConditionTarget`, `ConditionValue1`, `ConditionValue2`, `ConditionValue3`, `NegativeCondition`, `ErrorTextId`, `ScriptName`, `Comment`) VALUES
(18, 35111, 66778, 0, 0, 9, 0, 14129, 0, 0, 0, 0, '', 'Runaway Shredder - Reprogramming with Runaway Shredder! in progress'),
(18, 35111, 66778, 0, 1, 28, 0, 14129, 0, 0, 0, 0, '', 'Runaway Shredder - Reprogramming with Runaway Shredder! complete'),
(18, 35111, 66778, 0, 2, 9, 0, 14134, 0, 0, 0, 0, '', 'Runaway Shredder - Reprogramming with The Captain''s Logs in progress'),
(18, 35111, 66778, 0, 3, 28, 0, 14134, 0, 0, 0, 0, '', 'Runaway Shredder - Reprogramming with The Captain''s Logs complete'),
(18, 35111, 66778, 0, 4, 9, 0, 14135, 0, 0, 0, 0, '', 'Runaway Shredder - Reprogramming with Up a Tree in progress'),
(18, 35111, 66778, 0, 5, 28, 0, 14135, 0, 0, 0, 0, '', 'Runaway Shredder - Reprogramming with Up a Tree complete'),
(18, 35111, 66778, 0, 6, 9, 0, 14146, 0, 0, 0, 0, '', 'Runaway Shredder - Reprogramming with Defend the Gates! in progress'),
(18, 35111, 66778, 0, 7, 28, 0, 14146, 0, 0, 0, 0, '', 'Runaway Shredder - Reprogramming with Defend the Gates! complete'),
(18, 35111, 66778, 0, 8, 9, 0, 14155, 0, 0, 0, 0, '', 'Runaway Shredder - Reprogramming with Arborcide in progress'),
(18, 35111, 66778, 0, 9, 28, 0, 14155, 0, 0, 0, 0, '', 'Runaway Shredder - Reprogramming with Arborcide complete'),
(18, 35196, 66778, 0, 0, 9, 0, 14134, 0, 0, 0, 0, '', 'Backup Shredder - Reprogramming with The Captain''s Logs in progress'),
(18, 35196, 66778, 0, 1, 28, 0, 14134, 0, 0, 0, 0, '', 'Backup Shredder - Reprogramming with The Captain''s Logs complete'),
(18, 35196, 66778, 0, 2, 9, 0, 14135, 0, 0, 0, 0, '', 'Backup Shredder - Reprogramming with Up a Tree in progress'),
(18, 35196, 66778, 0, 3, 28, 0, 14135, 0, 0, 0, 0, '', 'Backup Shredder - Reprogramming with Up a Tree complete'),
(18, 35196, 66778, 0, 4, 9, 0, 14146, 0, 0, 0, 0, '', 'Backup Shredder - Reprogramming with Defend the Gates! in progress'),
(18, 35196, 66778, 0, 5, 28, 0, 14146, 0, 0, 0, 0, '', 'Backup Shredder - Reprogramming with Defend the Gates! complete'),
(18, 35196, 66778, 0, 6, 9, 0, 14155, 0, 0, 0, 0, '', 'Backup Shredder - Reprogramming with Arborcide in progress'),
(18, 35196, 66778, 0, 7, 28, 0, 14155, 0, 0, 0, 0, '', 'Backup Shredder - Reprogramming with Arborcide complete');
