-- Kezan, The Great Bank Heist chapter: Vinny Slapchop stands outside the bank selling his volcano rocks.
--
-- Legion: Vinny (37500) has his template (gossip + vendor), four vendor items, his gossip option ("Vinny, I just gotta get
-- me a genuine Cataclysm souvenir!", BroadcastText 37107), seven sales yells and a SmartAI row to say them, but no spawn;
-- his menu 10903 also has no text row (npc_text 15148 exists, BroadcastText 37098).
-- Sourced: TDB 4.4.2 / 12.1.0 creature 253127 (phase 383, -8311.11, 1733.42, 51.5418, facing 5.60251, static); menu text:
-- mop_world gossip_menu 10903 -> 15148 (VerifiedBuild 15595); neither TDB has a 10903 row, but npc_text 15148 is Vinny's
-- (its eight broadcast texts are 37098 and his yells 37099-37106); Wowhead 14122 2012-01-01 [+6] ("buy your souvenir rocks from Vinny Slapchop").
-- New guid 146992619, phase mask 16 (KP bit 16 = retail 383; KP 2026_12_22_50/51).
DELETE FROM `creature` WHERE `guid` = 146992619;
INSERT INTO `creature` (`guid`, `id`, `map`, `zoneId`, `areaId`, `spawnMask`, `phaseMask`, `PhaseId`, `modelid`, `equipment_id`, `position_x`, `position_y`, `position_z`, `orientation`, `spawntimesecs`, `spawndist`, `MovementType`) VALUES
(146992619, 37500, 648, 4737, 4767, 1, 16, '', 0, 0, -8311.11, 1733.42, 51.5418, 5.60251, 300, 0, 0); -- TDB 253127
DELETE FROM `gossip_menu` WHERE `MenuID` = 10903 AND `TextID` = 15148;
INSERT INTO `gossip_menu` (`MenuID`, `TextID`) VALUES (10903, 15148);
