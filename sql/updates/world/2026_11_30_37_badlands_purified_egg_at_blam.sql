-- Badlands, Agmond's End: the Purified Black Dragon Egg still sits at Dr. Blam's camp after Return to Blam, for good.
--
-- Legion before: no spawn of 46843 (the scene's summoned egg is the only one, and the scene did not exist).
-- Sourced: comment on The Egg Lives On (2012-07-14): "at 46.96, 56.97 ... you still see the Purified Black Dragon Egg from when
--   you turned in the Eye of the Watchers"; Wowhead pins 46.8,56.4 / 47.0,56.6; the spot is the scene's DEST_DB point of 87218.
-- Ours (MoP 587b4c3a): one static spawn there, facing Blam's way, hidden per spawn (not on the template: the scene summons the
--   same entry) by Generic Quest Invisibility 11 83305 (invisibility type 19, amount 100), and shown in Agmond's End 345 once
--   Return to Blam is rewarded, except while the scene's marker 87186 is on the player (the scene shows its own egg then):
--   Generic Quest Invisibility Detection 11 105362 (type 19, 1000) for the Alliance's 27794, Detect Quest Invis 11 102369 (type 19,
--   1200) for the Horde's 27888. Two spells, because when 87186 lands or goes Aura::HandleAuraSpecificMods walks every row that
--   depends on it and removes the row's spell when that row does not fit: one shared spell would be removed by the other
--   faction's row (same code in Legion, SpellAuras.cpp ~1926-1942). All three spells are unchanged in 7.3.5 and have no area
--   group; no other Legion spell_area row, creature_addon or template uses 105362 / 102369 (checked 2026-11-22).
-- The guid creature_addon replaces the template addon (46843: bytes2 1, no auras): bytes2 1 is kept.
-- Legion rows overwritten: none (new guid 146972600; no spell_area rows for these spells).

DELETE FROM `creature` WHERE `guid` = 146972600;
INSERT INTO `creature` (`guid`, `id`, `map`, `zoneId`, `areaId`, `spawnMask`, `phaseMask`, `PhaseId`, `modelid`, `equipment_id`, `position_x`, `position_y`, `position_z`, `orientation`, `spawntimesecs`, `spawndist`, `currentwaypoint`, `curhealth`, `curmana`, `MovementType`, `npcflag`, `npcflag2`, `unit_flags`, `dynamicflags`) VALUES
(146972600, 46843, 0, 3, 345, 1, 1, '', 0, 0, -7009.21, -3344.54, 241.687, 3.29, 120, 0, 0, 0, 0, 0, 0, 0, 0, 0);

DELETE FROM `creature_addon` WHERE `guid` = 146972600;
INSERT INTO `creature_addon` (`guid`, `path_id`, `mount`, `bytes1`, `bytes2`, `emote`, `auras`) VALUES
(146972600, 0, 0, 0, 1, 0, '83305');

DELETE FROM `spell_area` WHERE `spell` IN (105362, 102369) AND `area` = 345;
INSERT INTO `spell_area` (`spell`, `area`, `quest_start`, `quest_end`, `aura_spell`, `racemask`, `classmask`, `active_event`, `gender`, `autocast`, `quest_start_status`, `quest_end_status`) VALUES
(105362, 345, 27794, 0, -87186, 0, 0, 0, 2, 1, 64, 0),
(102369, 345, 27888, 0, -87186, 0, 0, 0, 2, 1, 64, 0);
