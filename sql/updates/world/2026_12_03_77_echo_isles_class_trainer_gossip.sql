-- Echo Isles: the class trainers greet with their own gossip text: their class gets a class line, the others "We can't help ya
-- 'ere, mon."; Zabrax (monk) "How may I help you?". Before, eight of the nine had gossip_menu_id 0 (the core's default text)
-- and Legati's menu 14185 showed "We can't help ya 'ere" to rogues too.
-- Sourced: TDB 4.4.2 / 12.1.0 creature_template_gossip (38037 14182, 38242 14183, 38243 14184, 38244 14185, 38245 14186,
-- 38246 14187, 38247 14188, 42618 14196, 63310 13865), their gossip_menu rows and class conditions (source 14, CONDITION_CLASS
-- 15 = class mask, read in Legion's ConditionMgr). 7.x use: Legion's npc_text 15265 carries VerifiedBuild 22594 (7.0.3) and
-- Legion already gives Legati 14185. npc_text 530002 / 530003 / 530004 are the TDB's own ids for the sniffed broadcast texts
-- 42493 / 37957 / 37932 (warlock / rogue / shaman lines); 20034 is the sniffed id of 61839. Not taken: TDB's 14187 option 9
-- (Arcane Momentum, a later expansion). The menus have no options, so the core shows the default options of menu 0 ("Train
-- me." for an NPC with the trainer flag, Player::PrepareGossipMenu): the trainer window opens as before.
-- Not used: Legion's 14248 (text 19888 "I have nothing to teach you, $c.", a MoP import attached to nobody).
DELETE FROM `npc_text` WHERE `ID` IN (20034, 530002, 530003, 530004);
INSERT INTO `npc_text` (`ID`, `Probability0`, `Probability1`, `Probability2`, `Probability3`, `Probability4`, `Probability5`, `Probability6`, `Probability7`, `BroadcastTextID0`, `BroadcastTextID1`, `BroadcastTextID2`, `BroadcastTextID3`, `BroadcastTextID4`, `BroadcastTextID5`, `BroadcastTextID6`, `BroadcastTextID7`, `VerifiedBuild`) VALUES
(20034, 1, 0, 0, 0, 0, 0, 0, 0, 61839, 0, 0, 0, 0, 0, 0, 0, 0),
(530002, 1, 0, 0, 0, 0, 0, 0, 0, 42493, 0, 0, 0, 0, 0, 0, 0, 0),
(530003, 1, 0, 0, 0, 0, 0, 0, 0, 37957, 0, 0, 0, 0, 0, 0, 0, 0),
(530004, 1, 0, 0, 0, 0, 0, 0, 0, 37932, 0, 0, 0, 0, 0, 0, 0, 0);
DELETE FROM `gossip_menu` WHERE `MenuID` IN (13865, 14182, 14183, 14184, 14186, 14187, 14188, 14196);
DELETE FROM `gossip_menu` WHERE `MenuID` = 14185 AND `TextID` = 530003;
INSERT INTO `gossip_menu` (`MenuID`, `TextID`) VALUES
(13865, 20034),
(14182, 15257), (14182, 15265),
(14183, 15265), (14183, 530004),
(14184, 15265), (14184, 15272),
(14185, 530003),
(14186, 15265), (14186, 15274),
(14187, 15265), (14187, 15275),
(14188, 15265), (14188, 15276),
(14196, 15265), (14196, 530002);
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId` = 14 AND `SourceGroup` IN (14182, 14183, 14184, 14185, 14186, 14187, 14188, 14196);
INSERT INTO `conditions` (`SourceTypeOrReferenceId`, `SourceGroup`, `SourceEntry`, `SourceId`, `ElseGroup`, `ConditionTypeOrReference`, `ConditionTarget`, `ConditionValue1`, `ConditionValue2`, `ConditionValue3`, `NegativeCondition`, `ErrorTextId`, `ScriptName`, `Comment`) VALUES
(14, 14182, 15257, 0, 0, 15, 0, 1, 0, 0, 0, 0, '', 'Nortet - class text for warriors'),
(14, 14182, 15265, 0, 0, 15, 0, 1, 0, 0, 1, 0, '', 'Nortet - "We can''t help ya" for non-warriors'),
(14, 14183, 530004, 0, 0, 15, 0, 64, 0, 0, 0, 0, '', 'Nekali - class text for shamans'),
(14, 14183, 15265, 0, 0, 15, 0, 64, 0, 0, 1, 0, '', 'Nekali - "We can''t help ya" for non-shamans'),
(14, 14184, 15272, 0, 0, 15, 0, 1024, 0, 0, 0, 0, '', 'Zen''tabra - class text for druids'),
(14, 14184, 15265, 0, 0, 15, 0, 1024, 0, 0, 1, 0, '', 'Zen''tabra - "We can''t help ya" for non-druids'),
(14, 14185, 530003, 0, 0, 15, 0, 8, 0, 0, 0, 0, '', 'Legati - class text for rogues'),
(14, 14185, 15265, 0, 0, 15, 0, 8, 0, 0, 1, 0, '', 'Legati - "We can''t help ya" for non-rogues'),
(14, 14186, 15274, 0, 0, 15, 0, 16, 0, 0, 0, 0, '', 'Tunari - class text for priests'),
(14, 14186, 15265, 0, 0, 15, 0, 16, 0, 0, 1, 0, '', 'Tunari - "We can''t help ya" for non-priests'),
(14, 14187, 15275, 0, 0, 15, 0, 128, 0, 0, 0, 0, '', 'Soratha - class text for mages'),
(14, 14187, 15265, 0, 0, 15, 0, 128, 0, 0, 1, 0, '', 'Soratha - "We can''t help ya" for non-mages'),
(14, 14188, 15276, 0, 0, 15, 0, 4, 0, 0, 0, 0, '', 'Ortezza - class text for hunters'),
(14, 14188, 15265, 0, 0, 15, 0, 4, 0, 0, 1, 0, '', 'Ortezza - "We can''t help ya" for non-hunters'),
(14, 14196, 530002, 0, 0, 15, 0, 256, 0, 0, 0, 0, '', 'Voldreka - class text for warlocks'),
(14, 14196, 15265, 0, 0, 15, 0, 256, 0, 0, 1, 0, '', 'Voldreka - "We can''t help ya" for non-warlocks');
UPDATE `creature_template` SET `gossip_menu_id` = 14182 WHERE `entry` = 38037;
UPDATE `creature_template` SET `gossip_menu_id` = 14183 WHERE `entry` = 38242;
UPDATE `creature_template` SET `gossip_menu_id` = 14184 WHERE `entry` = 38243;
UPDATE `creature_template` SET `gossip_menu_id` = 14186 WHERE `entry` = 38245;
UPDATE `creature_template` SET `gossip_menu_id` = 14187 WHERE `entry` = 38246;
UPDATE `creature_template` SET `gossip_menu_id` = 14188 WHERE `entry` = 38247;
UPDATE `creature_template` SET `gossip_menu_id` = 14196 WHERE `entry` = 42618;
UPDATE `creature_template` SET `gossip_menu_id` = 13865 WHERE `entry` = 63310;
