-- Kezan, Waltz Right In (14123): Trade Prince Gallywix stands in his villa, yells at his mooks, and takes a player wearing
-- Hobart's cap for one of them.
--
-- Legion: Gallywix (35222) has two spawns, the KTC headquarters balcony (189842, mask 12) and the yacht dock (189977, mask 8);
-- the villa spawn of the retail chapter (TDB 253263, phase 383) is missing, 35222 has no AIName and no creature_text, and his
-- menu 11346 shows 15807 ("YOU! You think you can just waltz in here...") to everyone.
-- Sourced: TDB 4.4.2 / 12.1.0 creature 253263 (-7965.83, 1903.35, 52.6267, static); wiki Waltz Right In (six villa yells,
-- "at random"; the mook greeting while disguised); BroadcastText 35914-35919 (yells) and 49047 (greeting).
-- Ours (as MoP): the timing (first yell 10-20 s after the villa's cell wakes, then every 30-60 s, out of combat),
-- the yells on the villa spawn only (guid script; 35222's other two spawns run SmartAI with no rows: no change for them),
-- npc_text 14699260 for the greeting, shown while the player has the cap (67435 is cast only in the villa area 4768).
-- New guid 146992618, phase mask 16 (KP bit 16 = retail 383, where TDB has him; KP 2026_12_22_50/51).

DELETE FROM `creature` WHERE `guid` = 146992618;
INSERT INTO `creature` (`guid`, `id`, `map`, `zoneId`, `areaId`, `spawnMask`, `phaseMask`, `PhaseId`, `modelid`, `equipment_id`, `position_x`, `position_y`, `position_z`, `orientation`, `spawntimesecs`, `spawndist`, `MovementType`) VALUES
(146992618, 35222, 648, 4737, 4768, 1, 16, '', 0, 0, -7965.83, 1903.35, 52.6267, 0, 300, 0, 0); -- TDB 253263

UPDATE `creature_template` SET `AIName` = 'SmartAI' WHERE `entry` = 35222 AND `ScriptName` = '';
DELETE FROM `smart_scripts` WHERE `entryorguid` = -146992618 AND `source_type` = 0;
INSERT INTO `smart_scripts` (`entryorguid`, `source_type`, `id`, `link`, `Difficulties`, `event_type`, `event_phase_mask`, `event_chance`, `event_flags`, `event_param1`, `event_param2`, `event_param3`, `event_param4`, `event_param5`, `action_type`, `action_param1`, `action_param2`, `action_param3`, `action_param4`, `action_param5`, `action_param6`, `target_type`, `target_param1`, `target_param2`, `target_param3`, `target_param4`, `target_x`, `target_y`, `target_z`, `target_o`, `comment`) VALUES
(-146992618, 0, 0, 0, '', 1, 0, 100, 0, 10000, 20000, 30000, 60000, 0, 1, 1, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 'Trade Prince Gallywix (villa) - Out of Combat - Yell Line 1');

DELETE FROM `creature_text` WHERE `CreatureID` = 35222 AND `GroupID` = 1;
INSERT INTO `creature_text` (`CreatureID`, `GroupID`, `ID`, `Text`, `Type`, `Language`, `Probability`, `Emote`, `Duration`, `Sound`, `BroadcastTextID`, `MinTimer`, `MaxTimer`, `SpellID`, `comment`) VALUES
(35222, 1, 0, 'You mooks be on the lookout for any looters. Treat them with extreme prejudice!', 14, 0, 100, 0, 0, 0, 35914, 0, 0, 0, 'Trade Prince Gallywix - villa, 14123'),
(35222, 1, 1, 'I see great profit possibility on the horizon. All of Bilgewater Port''s assets are about to flow to me.', 14, 0, 100, 0, 0, 0, 35915, 0, 0, 0, 'Trade Prince Gallywix - villa, 14123'),
(35222, 1, 2, 'It doesn''t matter that Mount Kajaro has blown. All that matters is that I stay on top!', 14, 0, 100, 0, 0, 0, 35916, 0, 0, 0, 'Trade Prince Gallywix - villa, 14123'),
(35222, 1, 3, 'You brutes make sure that my number one executive doesn''t get anywhere near the villa.', 14, 0, 100, 0, 0, 0, 35917, 0, 0, 0, 'Trade Prince Gallywix - villa, 14123'),
(35222, 1, 4, 'Ready my yacht! We ride with the tide and only the most wealthy and fit will be welcome to come with us!', 14, 0, 100, 0, 0, 0, 35918, 0, 0, 0, 'Trade Prince Gallywix - villa, 14123'),
(35222, 1, 5, 'We shall sail for distant Azshara. There, I will forge a new trade empire. One that will crush the Steamwheedle Cartel! And I shall carve my likeness upon that distant land''s mountains. All will pay tribute to me!', 14, 0, 100, 0, 0, 0, 35919, 0, 0, 0, 'Trade Prince Gallywix - villa, 14123');

-- the mook greeting
DELETE FROM `npc_text` WHERE `ID` = 14699260;
INSERT INTO `npc_text` (`ID`, `Probability0`, `BroadcastTextID0`) VALUES (14699260, 1, 49047);
DELETE FROM `gossip_menu` WHERE `MenuID` = 11346 AND `TextID` = 14699260;
INSERT INTO `gossip_menu` (`MenuID`, `TextID`) VALUES (11346, 14699260);
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId` = 14 AND `SourceGroup` = 11346 AND `SourceEntry` IN (15807, 14699260);
INSERT INTO `conditions` (`SourceTypeOrReferenceId`, `SourceGroup`, `SourceEntry`, `SourceId`, `ElseGroup`, `ConditionTypeOrReference`, `ConditionTarget`, `ConditionValue1`, `ConditionValue2`, `ConditionValue3`, `NegativeCondition`, `ErrorTextId`, `ScriptName`, `Comment`) VALUES
(14, 11346, 15807, 0, 0, 1, 0, 67435, 0, 0, 1, 0, '', 'Trade Prince Gallywix: his own text unless the player wears Hobart''s cap'),
(14, 11346, 14699260, 0, 0, 1, 0, 67435, 0, 0, 0, 0, '', 'Trade Prince Gallywix: takes a player in Hobart''s cap for a mook (wiki Waltz Right In)');
