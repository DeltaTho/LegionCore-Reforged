-- Badlands, The Day that Deathwing Came (27713 / 27714 / 27715): the frame of the three stories told at the campfire in the
-- Scar of the Worldbreaker. Accepting a story from its teller, or "Tell me that story again, <name>." while it is in progress,
-- starts it (zone_badlands_stories.cpp, npc_badlands_storyteller); at each turn-in the next teller speaks up.
--
-- Sourced: the retell texts (BroadcastText 46593 / 47169 / 47242, menus 12131 / 12202 / 12209: both TDBs have the menus, MoP the
--   options), the turn-in lines and who says them (BroadcastText 47178 / 47255, the wiki). Legion's sniffed creature_text stays as
--   it is and is used: 2920 group 3 (46594, Lucien at 27713's turn-in); 2785 group 3 holds both of Theldurin's lines (one at
--   random), so each gets its own group here for the right turn-in.
-- Ours (MoP's, user-tested there): the gossip options and their condition (CONDITION_QUESTTAKEN 9, incomplete only = MoP's
--   QUESTSTATE 47 with state mask 8, which in Legion would be TERRAIN_SWAP), the ScriptName, the text types.
-- Replaces Legion's empty AIName / ScriptName of 2785, 2920, 4618 (no AI, so nothing happened on accept); no Legion row is deleted.

UPDATE `creature_template` SET `AIName` = '', `ScriptName` = 'npc_badlands_storyteller' WHERE `entry` IN (2785, 2920, 4618);

DELETE FROM `gossip_menu_option` WHERE (`MenuID`, `OptionID`) IN ((12131, 0), (12202, 0), (12209, 0));
INSERT INTO `gossip_menu_option` (`MenuID`, `OptionID`, `OptionNpc`, `OptionText`, `OptionBroadcastTextID`, `ActionMenuID`, `ActionPoiID`,
  `BoxCoded`, `BoxMoney`, `BoxText`, `BoxBroadcastTextID`, `VerifiedBuild`) VALUES
(12131, 0, 0, 'Tell me that story again, Theldurin.', 46593, 0, 0, 0, 0, '', 0, 0),
(12202, 0, 0, 'Tell me that story again, Lucien.', 47169, 0, 0, 0, 0, '', 0, 0),
(12209, 0, 0, 'Tell me that story again, Martek.', 47242, 0, 0, 0, 0, '', 0, 0);

DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId` = 15 AND `SourceGroup` IN (12131, 12202, 12209) AND `SourceEntry` = 0;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`, `SourceGroup`, `SourceEntry`, `SourceId`, `ElseGroup`, `ConditionTypeOrReference`,
  `ConditionTarget`, `ConditionValue1`, `ConditionValue2`, `ConditionValue3`, `NegativeCondition`, `ErrorTextId`, `ScriptName`, `Comment`) VALUES
(15, 12131, 0, 0, 0, 9, 0, 27713, 0, 0, 0, 0, '', 'Theldurin: retell his story while The Day that Deathwing Came is in progress'),
(15, 12202, 0, 0, 0, 9, 0, 27714, 0, 0, 0, 0, '', 'Lucien: retell his story while The Real Story is in progress'),
(15, 12209, 0, 0, 0, 9, 0, 27715, 0, 0, 0, 0, '', 'Martek: retell his story while What Really Happened is in progress');

DELETE FROM `creature_text` WHERE `CreatureID` = 2785 AND `GroupID` IN (0, 1);
INSERT INTO `creature_text` (`CreatureID`, `GroupID`, `ID`, `Text`, `Type`, `Language`, `Probability`, `Emote`, `Duration`, `Sound`,
  `BroadcastTextID`, `MinTimer`, `MaxTimer`, `SpellID`, `comment`) VALUES
(2785, 0, 0, 'Wow, Lucien.  You need to stop drinking RIGHT NOW.', 12, 0, 100, 0, 0, 0, 47178, 0, 0, 0, 'Theldurin the Lost - 27714 rewarded'),
(2785, 1, 0, 'Sorry about the interruption, Martek.  You''ve gotta admit though... I made your story about fifty times better.  Next drink''s on me.', 12, 0, 100, 0, 0, 0, 47255, 0, 0, 0, 'Theldurin the Lost - 27715 rewarded');
