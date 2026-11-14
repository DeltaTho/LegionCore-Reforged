-- Silverpine Forest, Nowhere to Run (27195): Master Forteski leads his Veteran Forsaken Troopers into the Deep Elem Mine, where
-- Packleader Ivar Bloodfang springs the trap; Forteski's last words give the quest event before the bomb kills him and his
-- troopers, who return shortly (npc_silverpine_master_forteski, zone_silverpine_sepulcher.cpp). Legion had no troopers (45225) and nothing for
-- the quest, which has no objective, so it was complete on accept. Ported from MoP (b179e298 986_17 + 986_66, the user's
-- 75291625). Texts follow their broadcast texts. The troopers carry Apply Quest Invis Zone 6 (as MoP's template)
-- and are seen with Detect: Quest Invis Zone 6 in the Deep Elem Mine from Cornered and Crushed! taken until Nowhere to Run is
-- turned in (bounds ours). Their spots are MoP's (LoA's spawns, 3-12 yards from Legion's own Forteski); neither TDB has
-- Forteski or the troopers. MoP's delete of the sniffed Bloodfang and bomb spawns is not needed: Legion has none.
SET @CGUID := 146941000;
UPDATE `creature_template` SET `AIName` = '', `ScriptName` = 'npc_silverpine_master_forteski' WHERE `entry` = 45228;
UPDATE `quest_template_addon` SET `SpecialFlags` = 2 WHERE `ID` = 27195;

DELETE FROM `creature_text` WHERE (`CreatureID` = 45228 AND `GroupID` BETWEEN 0 AND 4) OR (`CreatureID` = 45236 AND `GroupID` = 0);
INSERT INTO `creature_text` (`CreatureID`, `GroupID`, `ID`, `Text`, `Type`, `Language`, `Probability`, `Emote`, `Duration`, `Sound`, `BroadcastTextID`, `comment`) VALUES
(45228, 0, 0, 'Ready then? Let''s get a move on! Try and keep up, $n.', 12, 0, 100, 0, 0, 0, 45386, 'Master Forteski - Nowhere to Run'),
(45228, 1, 0, 'Onward, brothers and sisters!', 12, 0, 100, 0, 0, 0, 45387, 'Master Forteski - Nowhere to Run'),
(45228, 2, 0, 'What''s this then?', 12, 0, 100, 0, 0, 0, 45388, 'Master Forteski - Nowhere to Run'),
(45228, 3, 0, 'BOMB! IT''S A TRAP! RUN!', 14, 0, 100, 0, 0, 0, 45391, 'Master Forteski - Nowhere to Run'),
(45228, 4, 0, 'Remember this day as the day that Forteski saved your hide. Now run! Get back to Sylvanas!', 12, 0, 100, 0, 0, 0, 45394, 'Master Forteski - Nowhere to Run'),
(45236, 0, 0, 'Your doom!', 12, 0, 100, 0, 0, 0, 45389, 'Packleader Ivar Bloodfang - Nowhere to Run');

-- Explosion throws only Forteski, his troopers and players, and sets off only the bomb wagons
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId` = 13 AND `SourceEntry` = 84474;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`, `SourceGroup`, `SourceEntry`, `SourceId`, `ElseGroup`, `ConditionTypeOrReference`, `ConditionTarget`, `ConditionValue1`, `ConditionValue2`, `ConditionValue3`, `NegativeCondition`, `ErrorTextId`, `ScriptName`, `Comment`) VALUES
(13, 1, 84474, 0, 0, 31, 0, 3, 45228, 0, 0, 0, '', 'Explosion - Target Master Forteski'),
(13, 1, 84474, 0, 1, 31, 0, 3, 45225, 0, 0, 0, '', 'Explosion - Target Veteran Forsaken Trooper'),
(13, 1, 84474, 0, 2, 31, 0, 4, 0, 0, 0, 0, '', 'Explosion - Target Player'),
(13, 2, 84474, 0, 0, 31, 0, 5, 205271, 0, 0, 0, '', 'Explosion - Target Bomb Wagon');

-- The troopers
DELETE FROM `creature_template_addon` WHERE `entry` = 45225;
INSERT INTO `creature_template_addon` (`entry`, `path_id`, `mount`, `bytes1`, `bytes2`, `emote`, `auras`) VALUES
(45225, 0, 0, 65536, 1, 0, '84449'); -- Apply Quest Invis Zone 6; VisFlags 1 and sheathed weapons as MoP's and TDB's template
DELETE FROM `creature` WHERE `guid` BETWEEN @CGUID+0 AND @CGUID+6;
INSERT INTO `creature` (`guid`, `id`, `map`, `zoneId`, `areaId`, `spawnMask`, `phaseMask`, `PhaseId`, `position_x`, `position_y`, `position_z`, `orientation`, `spawntimesecs`, `spawndist`, `MovementType`) VALUES
(@CGUID+0, 45225, 0, 130, 213, 1, 1, '', 364.993, 1093.53, 106.178, 5.323, 300, 0, 0),
(@CGUID+1, 45225, 0, 130, 213, 1, 1, '', 373.549, 1098.99, 106.346, 4.974, 300, 0, 0),
(@CGUID+2, 45225, 0, 130, 213, 1, 1, '', 369.517, 1098.67, 106.282, 5.079, 300, 0, 0),
(@CGUID+3, 45225, 0, 130, 213, 1, 1, '', 365.075, 1097.21, 106.212, 5.271, 300, 0, 0),
(@CGUID+4, 45225, 0, 130, 213, 1, 1, '', 368.543, 1095.05, 106.191, 4.974, 300, 0, 0),
(@CGUID+5, 45225, 0, 130, 213, 1, 1, '', 376.009, 1096.43, 106.276, 5.009, 300, 0, 0),
(@CGUID+6, 45225, 0, 130, 213, 1, 1, '', 372.582, 1096.04, 106.233, 4.974, 300, 0, 0);

DELETE FROM `spell_area` WHERE `spell` = 84450 AND `area` = 213;
INSERT INTO `spell_area` (`spell`, `area`, `quest_start`, `quest_end`, `aura_spell`, `racemask`, `classmask`, `active_event`, `gender`, `autocast`, `quest_start_status`, `quest_end_status`) VALUES
(84450, 213, 27194, 27195, 0, 0, 0, 0, 2, 1, 74, 43);
