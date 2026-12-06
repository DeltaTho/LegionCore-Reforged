-- Durotar, Thunder Ridge lake: Thunder Down Under (25236). A tethered Drowned Thunder Lizard is hauled out of the water.
-- spell_durotar_attach_tether (zone_durotar_events.cpp) replaces Attach Tether's summon: a Hulking Orcish Laborer appears on the
-- nearest shore, throws his rope (73951) at the lizard, and the carcass floats up out of the lake towards him and is gone 7 s
-- later. Before, the laborer appeared inside the carcass on the lake floor and the lizard simply vanished 5 s after the click.
-- Sourced: npc 39465 [+11] (the laborer hauls it out), 2011-11-30 ("tether them up to surface"), DB2 73951 (70 yd, 25 s channel).
-- Ours (as MoP 5.4.8 6e442691): the shore points, the haul line and the timings (in the script).
-- Replaces: smart_scripts 39464 id 1 (UWOW: on spellclick despawn after 5 s; it fired at the click, before the 1 s cast, even when
-- the cast was broken, and cut the haul short: the script despawns it now), 39464 id 4 (2026_12_03_50: phase 2 on spellclick; now on
-- the script's data 1 = 1, so a broken cast leaves the lizard discharging and clickable), 39465 ids 0-2 (2026_12_03_50: the laborer's
-- rope on the nearest lizard within 10 yd, which a laborer on the shore never finds; the script casts it on the clicked lizard and
-- gives him his 9 s), and the comment of conditions 13/1/73945 (the summon's target is still the lizard; the script moves him).

UPDATE `creature_template` SET `AIName` = 'SmartAI' WHERE `entry` = 39464;
UPDATE `creature_template` SET `AIName` = '' WHERE `entry` = 39465;

DELETE FROM `spell_script_names` WHERE `spell_id` = 73945 AND `ScriptName` = 'spell_durotar_attach_tether';
INSERT INTO `spell_script_names` (`spell_id`, `ScriptName`) VALUES
(73945, 'spell_durotar_attach_tether');

DELETE FROM `smart_scripts` WHERE `source_type` = 0 AND `entryorguid` = 39465 AND `id` BETWEEN 0 AND 2;
DELETE FROM `smart_scripts` WHERE `source_type` = 0 AND `entryorguid` = 39464 AND `id` IN (1, 4);
INSERT INTO `smart_scripts` (`entryorguid`, `source_type`, `id`, `link`, `Difficulties`, `event_type`, `event_phase_mask`, `event_chance`, `event_flags`,
 `event_param1`, `event_param2`, `event_param3`, `event_param4`, `event_param5`,
 `action_type`, `action_param1`, `action_param2`, `action_param3`, `action_param4`, `action_param5`, `action_param6`,
 `target_type`, `target_param1`, `target_param2`, `target_param3`, `target_param4`, `target_x`, `target_y`, `target_z`, `target_o`, `comment`) VALUES
(39464, 0, 4, 5, '', 38, 0, 100, 0, 1, 1, 0, 0, 0, 22, 2, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 'Drowned Thunder Lizard - On Data 1 = 1 (hauled out by spell_durotar_attach_tether) - Phase 2 (no more discharges)');

DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId` = 13 AND `SourceGroup` = 1 AND `SourceEntry` = 73945 AND `SourceId` = 0;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`, `SourceGroup`, `SourceEntry`, `SourceId`, `ElseGroup`, `ConditionTypeOrReference`,
 `ConditionTarget`, `ConditionValue1`, `ConditionValue2`, `ConditionValue3`, `NegativeCondition`, `ErrorTextId`, `ScriptName`, `Comment`) VALUES
(13, 1, 73945, 0, 0, 31, 0, 3, 39464, 0, 0, 0, '', 'Attach Tether - the summon''s target is the Drowned Thunder Lizard (spell_durotar_attach_tether puts the laborer on the shore)');
