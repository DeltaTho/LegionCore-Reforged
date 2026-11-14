-- Silverpine Forest: Forsaken High Command shows its arrival state until The Warchief Cometh is handed in, and its camp after; The
-- Warchief Cometh can be replayed by talking to Grand Executor Mortuus and no longer doubles when two players accept it together.
-- Sourced: both TDBs (4.4.2 and 12.1.0) spawn High Command in two layers, phase 264 ("Forsaken High Command Intro if 26965 IS NOT
-- rewarded", phase_area 5369) and the default phase 169 after it. In the intro, Sylvanas, Grand Executor Mortuus, Agatha, Daschla,
-- Arthura and Bat Handler Maggotbreath stand over the Fallen Humans with Dark Rangers on guard; after it, Cromush (left behind by
-- Garrosh), the apothecaries, Commander Belmont and his deathstalkers hold the camp and four corpses remain.
-- Legion had every state at once (phaseMask 1 / 65535): Witherbloom, Shana T'veen and Belmont offered their quests next to the
-- fallen humans before the Warchief came, and Cromush (hidden by Quest Invis Zone 3 until The Warchief Cometh was complete) stood
-- beside the Cromush the scene summons.
-- Legion's model (Maps/PhaseMgr.cpp:308-311, 384-385, 398-410): a zone-130 definition adds its phasemask to the player's, a player's
-- mask is only the active definitions' bits, so each definition carries bit 0x1; flags 16 as every Silverpine definition (sent to
-- the client as phase-shift flags). Bit 0x2 = intro, 0x4 = camp (scope A1's bits). Conditions source 23 / type 8 (QUESTREWARDED)
-- are accepted for definitions; a reward refreshes the phases 100 ms later (Player::RewardQuest), so the camp changes at the turn-in.
-- Sylvanas (443650) and Agatha (129505) are in 0x3: players see them by 0x1, and SmartAI target searches and spell area targets only
-- find creatures sharing a mask bit with the searcher (GridNotifiersImpl.h:304-311), so the scene drivers reach the intro's Fallen
-- Humans (0x2) but not the camp's Cromush and corpses (0x4), which lie within the scene's 15-30 yd search ranges and would
-- otherwise be made to talk, be raised and despawn by every replay. Their summons inherit 0x3 (Map::SummonCreature).
-- Mortuus and Legion's six Dark Rangers (129509/129510/129511/129513/129521/129575) stay in both states: both TDBs have a phase-0
-- copy (seen in either state) beside the phase-264 one at each of their spots. Agatha stays in both (her quest-invisibility is
-- file 2026_11_14_04).
-- Overwrites: phaseMask of Legion spawns 129576-129586 (Fallen Humans, 1 -> 2), 446400 (Cromush, 1 -> 4), 250312/369148/250313 (Witherbloom, Shana T'veen, Belmont, 65535 -> 4),
-- 443650 (Sylvanas) and 129505 (Agatha) 1 -> 3; creature_template_addon 44640 auras '83988' -> '' (the phase replaces Legion's
-- quest-invisibility on Cromush; Legion's spell_area 83989/5369 is the Sepulcher file's to replace).

DELETE FROM `phase_definitions` WHERE `zoneId` = 130 AND `entry` IN (10, 11);
INSERT INTO `phase_definitions` (`zoneId`, `entry`, `phasemask`, `phaseId`, `PreloadMapID`, `VisibleMapID`, `UiWorldMapAreaID`, `flags`, `comment`) VALUES
(130, 10, 0x3, '', 0, 0, 0, 16, 'Silverpine Forest - Forsaken High Command intro (The Warchief Cometh not rewarded)'),
(130, 11, 0x5, '', 0, 0, 0, 16, 'Silverpine Forest - Forsaken High Command camp (The Warchief Cometh rewarded)');

DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId` = 23 AND `SourceGroup` = 130 AND `SourceEntry` IN (10, 11);
INSERT INTO `conditions` (`SourceTypeOrReferenceId`, `SourceGroup`, `SourceEntry`, `SourceId`, `ElseGroup`, `ConditionTypeOrReference`, `ConditionTarget`, `ConditionValue1`, `ConditionValue2`, `ConditionValue3`, `NegativeCondition`, `ErrorTextId`, `ScriptName`, `Comment`) VALUES
(23, 130, 10, 0, 0, 8, 0, 26965, 0, 0, 1, 0, '', 'Forsaken High Command intro - The Warchief Cometh not rewarded'),
(23, 130, 11, 0, 0, 8, 0, 26965, 0, 0, 0, 0, '', 'Forsaken High Command camp - The Warchief Cometh rewarded');

-- Intro only
UPDATE `creature` SET `phaseMask` = 0x2 WHERE `guid` BETWEEN 129576 AND 129586 AND `id` IN (44592, 44593);
-- Camp only
UPDATE `creature` SET `phaseMask` = 0x4 WHERE (`guid` = 446400 AND `id` = 44640) OR (`guid` = 250312 AND `id` = 44778)
  OR (`guid` = 369148 AND `id` = 44784) OR (`guid` = 250313 AND `id` = 44789);
UPDATE `creature_template_addon` SET `auras` = '' WHERE `entry` = 44640 AND `auras` = '83988';
-- The scene's drivers: seen in both states, reaching the intro layer only
UPDATE `creature` SET `phaseMask` = 0x3 WHERE (`guid` = 443650 AND `id` = 44365) OR (`guid` = 129505 AND `id` = 44608);

-- Missing spawns, positions from TDB 4.4.2 (phase 264 + 169 = both states -> 0x1; 169 only -> 0x4)
DELETE FROM `creature` WHERE `guid` BETWEEN 146940000 AND 146940029;
INSERT INTO `creature` (`guid`, `id`, `map`, `zoneId`, `areaId`, `spawnMask`, `phaseMask`, `PhaseId`, `position_x`, `position_y`, `position_z`, `orientation`, `spawntimesecs`, `spawndist`, `MovementType`) VALUES
-- Dark Rangers on guard in both states (TDB 395610/395615/395627/395632; the last one's TDB patrol is not ported: it stands)
(146940000, 44632, 0, 130, 5369, 1, 0x1, '', 1400.93, 1003.38, 53.0367, 2.0944, 120, 0, 0),
(146940001, 44632, 0, 130, 5369, 1, 0x1, '', 1389.54, 1047.81, 53.0405, 3.57792, 120, 0, 0),
(146940002, 44632, 0, 130, 5369, 1, 0x1, '', 1430.03, 1022.59, 52.4911, 3.28122, 120, 0, 0),
(146940003, 44632, 0, 130, 5369, 1, 0x1, '', 1438.05, 1068.76, 60.7803, 5.55736, 120, 0, 0),
-- The four Fallen Humans left lying in the camp (TDB 395633/395635/395634/395636); Legion's SmartAI keeps them feigning death
(146940004, 44592, 0, 130, 5369, 1, 0x4, '', 1378.16, 1031.71, 51.3717, 0.767945, 120, 0, 0),
(146940005, 44592, 0, 130, 5369, 1, 0x4, '', 1377.30, 1035.93, 51.0961, 3.14159, 120, 0, 0),
(146940006, 44593, 0, 130, 5369, 1, 0x4, '', 1376.00, 1029.61, 50.9374, 0.890118, 120, 0, 0),
(146940007, 44593, 0, 130, 5369, 1, 0x4, '', 1375.42, 1033.81, 50.6522, 0.890118, 120, 0, 0),
-- Commander Belmont's deathstalkers (TDB 395647-395650)
(146940008, 44790, 0, 130, 5369, 1, 0x4, '', 1417.19, 1009.78, 52.7009, 2.26893, 120, 0, 0),
(146940009, 44790, 0, 130, 5369, 1, 0x4, '', 1412.63, 1011.40, 52.9539, 5.77704, 120, 0, 0),
(146940010, 44790, 0, 130, 5369, 1, 0x4, '', 1415.50, 1012.99, 52.8803, 4.46804, 120, 0, 0),
(146940011, 44790, 0, 130, 5369, 1, 0x4, '', 1415.05, 1008.17, 52.7525, 2.14675, 120, 0, 0),
-- Apothecary Initiates around High Apothecary Shana T'veen (TDB 395657-395669)
(146940012, 44786, 0, 130, 5369, 1, 0x4, '', 1425.08, 1083.23, 60.5617, 0.855211, 120, 0, 0),
(146940013, 44786, 0, 130, 5369, 1, 0x4, '', 1429.33, 1081.73, 60.5617, 0.855211, 120, 0, 0),
(146940014, 44786, 0, 130, 5369, 1, 0x4, '', 1423.34, 1085.75, 60.5617, 0.855211, 120, 0, 0),
(146940015, 44786, 0, 130, 5369, 1, 0x4, '', 1426.30, 1085.50, 60.5617, 0.855211, 120, 0, 0),
(146940016, 44786, 0, 130, 5369, 1, 0x4, '', 1420.84, 1066.17, 60.5617, 5.28835, 120, 0, 0),
(146940017, 44786, 0, 130, 5369, 1, 0x4, '', 1426.77, 1081.06, 60.5617, 0.855211, 120, 0, 0),
(146940018, 44786, 0, 130, 5369, 1, 0x4, '', 1424.34, 1080.86, 60.5617, 0.855211, 120, 0, 0),
(146940019, 44786, 0, 130, 5369, 1, 0x4, '', 1410.63, 1102.33, 60.5617, 1.50098, 120, 0, 0),
(146940020, 44786, 0, 130, 5369, 1, 0x4, '', 1426.20, 1078.54, 60.5617, 0.855211, 120, 0, 0),
(146940021, 44786, 0, 130, 5369, 1, 0x4, '', 1428.86, 1079.09, 60.5617, 0.855211, 120, 0, 0),
(146940022, 44786, 0, 130, 5369, 1, 0x4, '', 1443.92, 1079.12, 60.5613, 0.925025, 120, 0, 0),
(146940023, 44786, 0, 130, 5369, 1, 0x4, '', 1422.59, 1083.07, 60.5617, 0.855211, 120, 0, 0),
(146940024, 44786, 0, 130, 5369, 1, 0x4, '', 1427.63, 1083.51, 60.5617, 0.855211, 120, 0, 0),
-- The camp's vendors Apothecary Chase, Marry and Harrington (TDB 395652-395654)
(146940025, 45489, 0, 130, 5369, 1, 0x4, '', 1413.72, 1104.02, 60.5617, 2.75762, 120, 0, 0),
(146940026, 45490, 0, 130, 5369, 1, 0x4, '', 1422.57, 1097.31, 60.5617, 4.4855, 120, 0, 0),
(146940027, 45491, 0, 130, 5369, 1, 0x4, '', 1445.27, 1072.90, 60.5436, 1.20428, 120, 0, 0);

-- The Warchief Cometh: Legion's own scene (Mortuus -> Sylvanas data 1 -> action list 4436500) is kept.
-- Its Cromush becomes High Warlord Cromush 44640, as on retail (TDB 12.1.0 has his scene lines on 44640), instead of the scene-only
-- entry 45612, which the Forsaken Front's Rise, Godfrey summons (spell 85151) and drives from C++. Moved, not changed: Legion's three
-- 45612 SmartAI rows (on summon: teleport visual, walk path 45612 to the camp; data 4 4: despawn), its two lines (groups 0/1,
-- BroadcastText 44713/44738), the summon in Sylvanas' action list (id 22) and the lines and despawn sent to him (ids 34, 42, 44).
-- 44640's static camp spawn (446400) never runs these rows: it is never summoned and, in mask 0x4, out of Sylvanas' reach.
-- 45612's template is left as it is (no 45612 SmartAI row remains; Legion had no other 45612 texts).
-- The summoned copy drops its quest-giver and gossip flags (npcflag 3): 44640 starts Warchief's Command: Hillsbrad Foothills! (28089),
-- which belongs to the camp Cromush, not to the one standing in the scene for ~25 s. Ours; the camp spawn never runs the row.
DELETE FROM `smart_scripts` WHERE `entryorguid` = 45612 AND `source_type` = 0 AND `id` IN (0, 1, 2);
DELETE FROM `smart_scripts` WHERE `entryorguid` = 44640 AND `source_type` = 0 AND `id` IN (0, 1, 2, 3);
INSERT INTO `smart_scripts` (`entryorguid`, `source_type`, `id`, `link`, `Difficulties`, `event_type`, `event_phase_mask`, `event_chance`, `event_flags`, `event_param1`, `event_param2`, `event_param3`, `event_param4`, `event_param5`, `action_type`, `action_param1`, `action_param2`, `action_param3`, `action_param4`, `action_param5`, `action_param6`, `target_type`, `target_param1`, `target_param2`, `target_param3`, `target_param4`, `target_x`, `target_y`, `target_z`, `target_o`, `comment`) VALUES
(44640, 0, 0, 1, '', 54, 0, 100, 0, 0, 0, 0, 0, 0, 11, 83369, 6, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 'High Warlord Cromush - Just summoned (The Warchief Cometh) - Cast teleport visual'),
(44640, 0, 1, 3, '', 61, 0, 100, 0, 0, 0, 0, 0, 0, 53, 1, 45612, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 'High Warlord Cromush - Linked - Start waypoint path 45612 to the camp'),
(44640, 0, 2, 0, '', 38, 0, 100, 0, 4, 4, 0, 0, 0, 41, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 'High Warlord Cromush - On data set 4 4 (end of The Warchief Cometh) - Despawn'),
(44640, 0, 3, 0, '', 61, 0, 100, 0, 0, 0, 0, 0, 0, 83, 3, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 'High Warlord Cromush - Linked - Remove quest giver and gossip flags (the scene copy)');
UPDATE `creature_template` SET `AIName` = 'SmartAI' WHERE `entry` = 44640 AND `ScriptName` = '';
UPDATE `smart_scripts` SET `action_param1` = 44640 WHERE `entryorguid` = 4436500 AND `source_type` = 9 AND `id` = 22 AND `action_type` = 12 AND `action_param1` = 45612;
UPDATE `smart_scripts` SET `target_param1` = 44640 WHERE `entryorguid` = 4436500 AND `source_type` = 9 AND `id` IN (34, 42, 44) AND `target_type` = 11 AND `target_param1` = 45612;
DELETE FROM `creature_text` WHERE `CreatureID` = 45612 AND `GroupID` IN (0, 1);
DELETE FROM `creature_text` WHERE `CreatureID` = 44640 AND `GroupID` IN (0, 1);
INSERT INTO `creature_text` (`CreatureID`, `GroupID`, `ID`, `Text`, `Type`, `Language`, `Probability`, `Emote`, `Duration`, `Sound`, `BroadcastTextID`, `MinTimer`, `MaxTimer`, `SpellID`, `comment`) VALUES
(44640, 0, 0, 'ABBERATION!', 12, 0, 100, 5, 0, 0, 44713, 0, 0, 0, 'High Warlord Cromush - The Warchief Cometh'),
(44640, 1, 0, 'As you command, Warchief!', 12, 0, 100, 66, 0, 0, 44738, 0, 0, 0, 'High Warlord Cromush - The Warchief Cometh');

-- Two gaps of the scene closed:
-- 1. A second accept while the scene ran restarted Sylvanas' action list (SmartScript::SetScript9 always restarts), summoning a
--    second Garrosh, Cromush and sixteen guards. Sylvanas now ignores data 1 for 150 s (the list runs about 130 s).
--    Overwrites Legion's smart_scripts 44365/0/1 event_param3/4 (0/0 -> 150000).
UPDATE `smart_scripts` SET `event_param3` = 150000, `event_param4` = 150000 WHERE `entryorguid` = 44365 AND `source_type` = 0 AND `id` = 1 AND `event_type` = 38;
-- 2. A player who missed Garrosh's credit (out of range, relogged) could only abandon and retake the quest. Talking to Mortuus
--    while the quest is incomplete plays the scene again (as MoP's OnGossipHello). Ours.
DELETE FROM `smart_scripts` WHERE `entryorguid` = 44615 AND `source_type` = 0 AND `id` = 1;
INSERT INTO `smart_scripts` (`entryorguid`, `source_type`, `id`, `link`, `Difficulties`, `event_type`, `event_phase_mask`, `event_chance`, `event_flags`, `event_param1`, `event_param2`, `event_param3`, `event_param4`, `event_param5`, `action_type`, `action_param1`, `action_param2`, `action_param3`, `action_param4`, `action_param5`, `action_param6`, `target_type`, `target_param1`, `target_param2`, `target_param3`, `target_param4`, `target_x`, `target_y`, `target_z`, `target_o`, `comment`) VALUES
(44615, 0, 1, 0, '', 64, 0, 100, 0, 0, 0, 0, 0, 0, 45, 1, 1, 0, 0, 0, 0, 11, 44365, 12, 0, 0, 0, 0, 0, 0, 'Grand Executor Mortuus - On gossip hello (The Warchief Cometh incomplete) - Set data 1 1 on Sylvanas (replay the scene)');
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId` = 22 AND `SourceGroup` = 2 AND `SourceEntry` = 44615 AND `SourceId` = 0;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`, `SourceGroup`, `SourceEntry`, `SourceId`, `ElseGroup`, `ConditionTypeOrReference`, `ConditionTarget`, `ConditionValue1`, `ConditionValue2`, `ConditionValue3`, `NegativeCondition`, `ErrorTextId`, `ScriptName`, `Comment`) VALUES
(22, 2, 44615, 0, 0, 9, 0, 26965, 0, 0, 0, 0, '', 'Grand Executor Mortuus - replay The Warchief Cometh only while it is incomplete');
