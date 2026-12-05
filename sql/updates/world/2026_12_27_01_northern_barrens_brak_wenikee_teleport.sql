-- Northern Barrens: Brak Blusterpipe ports players on Wenikee Boltbucket (29026) to Wenikee, and Wenikee ports players on
-- Return to Samophlanger (14004) back to Nozzlepot's Outpost; 29026 is offered after Samophlange Repair (14003).
-- Legion: Brak's menu 10548 and Wenikee's menu 12743 have no options and neither NPC has an AI, so the quest text's "Talk to
-- Brak to teleport directly to her" leads nowhere and 29026 / 14004 are long walks; 29026 had no prerequisite.
-- Sourced: the option texts (BroadcastText 34938 "I'm ready to teleport. I think.", 50935 "Send me back to Nozzlepot's
-- Outpost."), Brak's line 34940, Wenikee's yell 34942 (Wowhead 2010-11-26, 2013-08-27 "It's raining blood elf!"), the spell
-- 66002 People-Ported (7.3.5 DB2: 10 s Safe Fall + teleport), 29026 after 14003 (Wowhead 2011-08-11 [+9] "Unlocks 29026"),
-- Brak and Wenikee as the two ends (TDB 4.4.2 / 12.1 queststarter 34674/29026, questender 9316/29026).
-- Ours (as MoP 5.4.8 94039024): the options shown only with the quest in the log, the yell's trigger (a player
-- under People-Ported within 40 yd of Wenikee and more than 10 yd from her), Brak's Shoot Gun as he sends you, the landing
-- spots 70 yd above the other end (spell_nb_people_ported, zone_northern_barrens_s11.cpp).
-- Both NPCs keep their quests and gossip text while the device is used; nothing removes their npcflags.
-- frFR: every text and option carries its BroadcastTextID, whose frFR text the core sends.

-- 29026 after Samophlange Repair (Brak hands 14003 in, then offers 29026).
UPDATE `quest_template_addon` SET `PrevQuestID` = 14003 WHERE `ID` = 29026;

-- The People-Ported teleport (effect 1 has no spell_target_position; the script picks the landing by caster).
DELETE FROM `spell_script_names` WHERE `spell_id` = 66002 AND `ScriptName` = 'spell_nb_people_ported';
INSERT INTO `spell_script_names` (`spell_id`, `ScriptName`) VALUES (66002, 'spell_nb_people_ported');

-- Texts.
DELETE FROM `creature_text` WHERE (`CreatureID` = 34674 AND `GroupID` = 0) OR (`CreatureID` = 9316 AND `GroupID` = 2);
INSERT INTO `creature_text` (`CreatureID`, `GroupID`, `ID`, `Text`, `Type`, `Language`, `Probability`, `Emote`, `Duration`, `Sound`, `BroadcastTextID`, `MinTimer`, `MaxTimer`, `SpellID`, `comment`) VALUES
(34674, 0, 0, 'Stand still, $n! And hold your breath in case you end up over the ocean...', 12, 0, 100, 0, 0, 0, 34940, 0, 0, 0, 'Brak Blusterpipe - teleports a player to Wenikee'),
(9316, 2, 0, 'Waaaahhh! It''s raining $r!!', 14, 0, 100, 0, 0, 0, 34942, 0, 0, 0, 'Wenikee Boltbucket - a ported player falls');

-- Gossip options, each shown only while its quest is in the log (both quests complete on accept: their item is provided).
DELETE FROM `gossip_menu_option` WHERE (`MenuID` = 10548 AND `OptionID` = 0) OR (`MenuID` = 12743 AND `OptionID` = 0);
INSERT INTO `gossip_menu_option` (`MenuID`, `OptionID`, `OptionNpc`, `OptionText`, `OptionBroadcastTextID`, `ActionMenuID`, `ActionPoiID`, `BoxCoded`, `BoxMoney`, `BoxText`, `BoxBroadcastTextID`, `VerifiedBuild`) VALUES
(10548, 0, 0, 'I''m ready to teleport. I think.', 34938, 0, 0, 0, 0, '', 0, 0),
(12743, 0, 0, 'Send me back to Nozzlepot''s Outpost.', 50935, 0, 0, 0, 0, '', 0, 0);

DELETE FROM `conditions` WHERE (`SourceTypeOrReferenceId` = 15 AND `SourceGroup` IN (10548, 12743) AND `SourceEntry` = 0)
  OR (`SourceTypeOrReferenceId` = 22 AND `SourceEntry` = 34674 AND `SourceGroup` = 1)
  OR (`SourceTypeOrReferenceId` = 22 AND `SourceEntry` = 9316 AND `SourceGroup` IN (2, 3));
INSERT INTO `conditions` (`SourceTypeOrReferenceId`, `SourceGroup`, `SourceEntry`, `SourceId`, `ElseGroup`, `ConditionTypeOrReference`, `ConditionTarget`, `ConditionValue1`, `ConditionValue2`, `ConditionValue3`, `NegativeCondition`, `ErrorTextId`, `ScriptName`, `Comment`) VALUES
(15, 10548, 0, 0, 0, 9, 0, 29026, 0, 0, 0, 0, '', 'Brak Blusterpipe - teleport option while Wenikee Boltbucket is taken'),
(15, 10548, 0, 0, 1, 28, 0, 29026, 0, 0, 0, 0, '', '... or complete'),
(15, 12743, 0, 0, 0, 9, 0, 14004, 0, 0, 0, 0, '', 'Wenikee Boltbucket - port back option while Return to Samophlanger is taken'),
(15, 12743, 0, 0, 1, 28, 0, 14004, 0, 0, 0, 0, '', '... or complete'),
-- the same gates on the SmartAI rows (sGossipSelect runs before the menu is checked)
(22, 1, 34674, 0, 0, 9, 0, 29026, 0, 0, 0, 0, '', 'Brak Blusterpipe - teleport only with Wenikee Boltbucket taken'),
(22, 1, 34674, 0, 1, 28, 0, 29026, 0, 0, 0, 0, '', '... or complete'),
(22, 3, 9316, 0, 0, 9, 0, 14004, 0, 0, 0, 0, '', 'Wenikee Boltbucket - port back only with Return to Samophlanger taken'),
(22, 3, 9316, 0, 1, 28, 0, 14004, 0, 0, 0, 0, '', '... or complete'),
-- the yell: a player under People-Ported, more than 10 yd from her (not the player she is sending away herself)
(22, 2, 9316, 0, 0, 1, 0, 66002, 0, 0, 0, 0, '', 'Wenikee Boltbucket - yells only at a player under People-Ported'),
(22, 2, 9316, 0, 0, 35, 0, 1, 10, 1, 0, 0, '', '... more than 10 yd from her');

UPDATE `creature_template` SET `AIName` = 'SmartAI' WHERE `entry` IN (34674, 9316) AND `ScriptName` = '';
DELETE FROM `smart_scripts` WHERE `source_type` = 0 AND ((`entryorguid` = 34674 AND `id` IN (0, 1, 2, 3)) OR (`entryorguid` = 9316 AND `id` IN (1, 2, 3)));
INSERT INTO `smart_scripts` (`entryorguid`, `source_type`, `id`, `link`, `Difficulties`, `event_type`, `event_phase_mask`, `event_chance`, `event_flags`, `event_param1`, `event_param2`, `event_param3`, `event_param4`, `event_param5`, `action_type`, `action_param1`, `action_param2`, `action_param3`, `action_param4`, `action_param5`, `action_param6`, `target_type`, `target_param1`, `target_param2`, `target_param3`, `target_param4`, `target_x`, `target_y`, `target_z`, `target_o`, `comment`) VALUES
(34674, 0, 0, 1, '', 62, 0, 100, 0, 10548, 0, 0, 0, 0, 72, 0, 0, 0, 0, 0, 0, 7, 0, 0, 0, 0, 0, 0, 0, 0, 'Brak Blusterpipe - On Gossip Option 0 Selected - Close Gossip'),
(34674, 0, 1, 2, '', 61, 0, 100, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 'Brak Blusterpipe - Linked - Say Line 0'),
(34674, 0, 2, 3, '', 61, 0, 100, 0, 0, 0, 0, 0, 0, 11, 45761, 2, 0, 0, 0, 0, 7, 0, 0, 0, 0, 0, 0, 0, 0, 'Brak Blusterpipe - Linked - Cast Shoot Gun (triggered)'),
(34674, 0, 3, 0, '', 61, 0, 100, 0, 0, 0, 0, 0, 0, 11, 66002, 2, 0, 0, 0, 0, 7, 0, 0, 0, 0, 0, 0, 0, 0, 'Brak Blusterpipe - Linked - Cast People-Ported (to Wenikee)'),
(9316, 0, 1, 0, '', 10, 0, 100, 0, 1, 40, 10000, 10000, 0, 1, 2, 0, 0, 0, 0, 0, 7, 0, 0, 0, 0, 0, 0, 0, 0, 'Wenikee Boltbucket - OOC LOS ported player - Yell Line 2'),
(9316, 0, 2, 3, '', 62, 0, 100, 0, 12743, 0, 0, 0, 0, 72, 0, 0, 0, 0, 0, 0, 7, 0, 0, 0, 0, 0, 0, 0, 0, 'Wenikee Boltbucket - On Gossip Option 0 Selected - Close Gossip'),
(9316, 0, 3, 0, '', 61, 0, 100, 0, 0, 0, 0, 0, 0, 11, 66002, 2, 0, 0, 0, 0, 7, 0, 0, 0, 0, 0, 0, 0, 0, 'Wenikee Boltbucket - Linked - Cast People-Ported (to Nozzlepot''s Outpost)');
