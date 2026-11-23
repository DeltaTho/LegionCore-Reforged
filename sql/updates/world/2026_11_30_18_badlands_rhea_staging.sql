-- Badlands: Rhea is seen only where her quests send you. At her camp in Lethlor Ravine from A Strange Request until she
-- reveals herself (Rhea Revealed credited); at Dragon's Mouth (Alliance) / New Kargath (Horde) from the egg delivery until you
-- take The Hidden Clutch; on the Hidden Clutch hill from then until you take Rheastrasza's Gift (again after an abandoned Gift).
--
-- Before this: the camp Rhea 123181 and the Dragon's Mouth Rhea 260259 stood there for everyone from the first visit; there was
-- no Rhea at New Kargath, so a Horde player handed New Kargath 27889 and The Hidden Clutch 27897 in at the camp or at Dragon's
-- Mouth, 300-1,300 yd from where the texts send them, and no Rhea on the Hidden Clutch hill, where the Gift is staged.
--
-- Sourced: Generic Quest Invisibility 10 (80852, type 18, amount 100) as Rhea's template aura in both TDBs; the per-area
--   detections are the client's own "See Quest Invis 10" spells (7.3.5 = 5.4.8: aura 19 type 18 amount 1000), castable only in
--   their AreaGroup: 87006 {339 Lethlor Ravine, 5519 Rhea's Camp}, 87468 {5564 Dragon's Mouth}, 87690 {5565 New Kargath}, 87424
--   {5592 The Hidden Clutch}. Places: Wowhead pins of 46654, quest POIs of 27826 / 27889 / 27832 / 27897.
-- Kept from Legion: both its spawns, the Dragon's Mouth one included (260259, 4 yd from the Wowhead pin, at sniff precision;
--   MoP placed its own copy by hand 3 yd away).
-- Ours (as MoP a80b948c): the quest bounds; the New Kargath and Clutch spots (near the pins, z from the server maps, facing ours:
--   .gps to check); showing the Clutch copy again after an abandoned Gift; the 339 row.
-- Second Sample 27766: Legion's Player::SetQuestUpdate checks only the rows keyed on the quest that changed and removes the aura
--   when none of them fits (Player.cpp:35961-36020). The main row is keyed on 27764 / 27769, so taking, finishing or handing in
--   27766 inside the window would hide Rhea: one more row per area, keyed on 27766 (quest_end) with 27769 none/incomplete and
--   27766 complete/incomplete/rewarded (2|8|64 = 74), fits in each of those. Not 75 (with none): that would also fit a player who
--   never took A Strange Request (27769 and 27766 both none) on entering the area. Abandoning 27766 inside the window fits no
--   27766 row; npc_badlands_rhea gives the aura back within 2 s (RestoreCampSight: the area's 87006 rows decide).
--   A sample still held at the reveal is handed in at the Dragon's Mouth / New Kargath copy, as on MoP (whose phase showed only
--   Rheastrasza): no row keeps Rhea beside Rheastrasza.
-- Not ported: MoP's "sample still in the log" rows (87006 keyed on 27765 / 27766 until 27826 / 27889 is taken). In Legion
--   Player::SetQuestUpdate re-checks only the rows keyed on the quest that changed and removes the aura when none of those fits
--   (Player.cpp:35961-36020): handing in a sample would hide Rhea in front of the player. Every Rhea copy carries the entry's
--   quest rows, so a sample still held after Rhea Revealed is handed in at the Dragon's Mouth / New Kargath copy instead.
-- The rows are keyed so that each window ends on a keyed quest (27769, 27832, 27897, 27858, 27898) and no keyed quest changes
-- status inside a window without a fitting row. Status bits: 1 none, 2 complete, 8 incomplete, 64 rewarded.
-- Ported-From: MoP 5.4.8 a80b948c "DB/Creature: Show Rhea only where her quests send you in the Badlands"

UPDATE `creature_template_addon` SET `auras` = '80852' WHERE `entry` = 46654;

DELETE FROM `creature` WHERE `guid` IN (146972300, 146972301);
INSERT INTO `creature` (`guid`, `id`, `map`, `zoneId`, `areaId`, `spawnMask`, `phaseMask`, `PhaseId`, `modelid`, `equipment_id`, `position_x`, `position_y`, `position_z`, `orientation`, `spawntimesecs`, `spawndist`, `currentwaypoint`, `curhealth`, `curmana`, `MovementType`, `npcflag`, `npcflag2`, `unit_flags`, `dynamicflags`, `AiID`, `MovementID`, `MeleeID`, `isActive`, `skipClone`, `personal_size`, `isTeemingSpawn`, `unit_flags3`)
SELECT 146972300, `id`, `map`, 3, 5565, `spawnMask`, `phaseMask`, `PhaseId`, `modelid`, `equipment_id`, -6719.0, -2452.5, 272.86, 0.0, `spawntimesecs`, 0, 0, `curhealth`, `curmana`, 0, `npcflag`, `npcflag2`, `unit_flags`, `dynamicflags`, 0, 0, 0, 0, 0, 0, 0, `unit_flags3` FROM `creature` WHERE `guid` = 123181
UNION ALL
SELECT 146972301, `id`, `map`, 3, 5592, `spawnMask`, `phaseMask`, `PhaseId`, `modelid`, `equipment_id`, -6540.0, -2393.4, 291.81, 5.36, `spawntimesecs`, 0, 0, `curhealth`, `curmana`, 0, `npcflag`, `npcflag2`, `unit_flags`, `dynamicflags`, 0, 0, 0, 0, 0, 0, 0, `unit_flags3` FROM `creature` WHERE `guid` = 123181;

DELETE FROM `spell_area` WHERE `spell` IN (87006, 87468, 87690, 87424);
INSERT INTO `spell_area` (`spell`, `area`, `quest_start`, `quest_end`, `aura_spell`, `racemask`, `classmask`, `active_event`, `gender`, `autocast`, `quest_start_status`, `quest_end_status`) VALUES
(87006, 5519, 27764, 27769, 0, 0, 0, 0, 2, 1, 74, 9),  -- camp: A Strange Request taken .. Rhea Revealed credited
(87006,  339, 27764, 27769, 0, 0, 0, 0, 2, 1, 74, 9),  -- the same, seen from Lethlor Ravine around the camp
(87006, 5519, 27769, 27766, 0, 0, 0, 0, 2, 1, 9, 74),  -- Second Sample taken / done / handed in inside the window: Rhea stays
(87006,  339, 27769, 27766, 0, 0, 0, 0, 2, 1, 9, 74),
(87468, 5564, 27826, 27832, 0, 0, 0, 0, 2, 1, 74, 1),  -- Dragon's Mouth: Into the Dragon's Mouth taken .. The Hidden Clutch taken
(87690, 5565, 27889, 27897, 0, 0, 0, 0, 2, 1, 74, 1),  -- New Kargath: New Kargath taken .. The Hidden Clutch taken
(87424, 5592, 27832, 27858, 0, 0, 0, 0, 2, 1, 66, 1),  -- Hidden Clutch (Alliance): The Hidden Clutch held .. the Gift taken
(87424, 5592, 27897, 27898, 0, 0, 0, 0, 2, 1, 66, 1);  -- Hidden Clutch (Horde)
