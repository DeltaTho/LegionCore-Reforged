-- The Hinterlands, Steelwing camp and Quel'Danil Lodge: Fraggar Thundermantle, Doran Steelwing and Anchorite Traska greet the player
-- with their own words ("The spirits o' this land won't tolerate this dark magic...", "Sharpbeak's the finest gryphon in Aerie Peak...",
-- "Ah... I do not have many visitors here...") instead of an empty gossip window, and Doran's window carries his option to ride
-- Sharpbeak to the top of Jintha'Alor (the ride itself: 2026_11_19_44 and the npc_sharpbeak script).
-- Legion before: gossip_menu_id 0 on all three (UWOW left it 0 on many quest givers whose menus exist). Menus 11715 (npc_text 16394)
-- and 12127 (17033) exist; menu 11716 has its option row (broadcast 44810, frFR in hotfixes) but no gossip_menu rows and no npc_text
-- 16396 / 16660.
-- Sourced: TDB 4.4.2 and 12.1 creature_template gossip 11715 / 11716 / 12127, gossip_menu 11716 -> 16396 and 16660, npc_text 16396 =
-- broadcast 43287, 16660 = broadcast 44808 (both in hotfixes_legion with frFR). With two texts and no conditions Legion shows the
-- last one loaded (16660, the Sharpbeak line), as the TDBs list them.
-- Overwrites gossip_menu_id 0 on 43156, 43157, 46475; inserts gossip_menu 11716 rows and npc_text 16396, 16660 (none existed).
DELETE FROM `npc_text` WHERE `ID` IN (16396,16660);
INSERT INTO `npc_text` (`ID`,`Probability0`,`Probability1`,`Probability2`,`Probability3`,`Probability4`,`Probability5`,`Probability6`,`Probability7`,`BroadcastTextID0`,`BroadcastTextID1`,`BroadcastTextID2`,`BroadcastTextID3`,`BroadcastTextID4`,`BroadcastTextID5`,`BroadcastTextID6`,`BroadcastTextID7`,`VerifiedBuild`) VALUES
(16396,1,0,0,0,0,0,0,0,43287,0,0,0,0,0,0,0,0),
(16660,1,0,0,0,0,0,0,0,44808,0,0,0,0,0,0,0,0);
DELETE FROM `gossip_menu` WHERE `MenuID` = 11716 AND `TextID` IN (16396,16660);
INSERT INTO `gossip_menu` (`MenuID`,`TextID`) VALUES
(11716,16396),
(11716,16660);
UPDATE `creature_template` SET `gossip_menu_id` = 11715 WHERE `entry` = 43156;
UPDATE `creature_template` SET `gossip_menu_id` = 11716 WHERE `entry` = 43157;
UPDATE `creature_template` SET `gossip_menu_id` = 12127 WHERE `entry` = 46475;
