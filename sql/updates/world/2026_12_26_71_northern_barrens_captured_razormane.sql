-- Northern Barrens, By Hook Or By Crook (13963): the Captured Razormane answers each of Togrik's five interrogation options
-- as players reported it (Wowhead 13963 comment 2010-07-31 [+92] and its replies): "Who sent you!?" gets only "I say
-- nothing!"; punching or kicking him gets a taunt or, at random, "You waste your strength! ..." followed by "Oh - I've said
-- too much!" and the credit; offered food he "warily takes the offered food", talks and gives the credit; tickled he laughs
-- and gives it. Punching or kicking leaves Nasty on the player and hides the food and tickle options; food or tickling leaves
-- Saintly and hides all five. Togrik's "Togrik, can you wake up the prisoner again?" (BT 34709; quest log: "If he's not there
-- or unconscious, Togrik can revive him") gives the prisoner his gossip back if a sequence was cut off.
--
-- Replaces Legion's smart_scripts 34523 ids 0-23 (25 rows, two of them with id 4: the LINK "Saintly buff" of option 0's chain
-- and option 1's GOSSIP_SELECT, so a link to id 4 reached one of them at random, L21/34523): every option ran a 25 % chance
-- of credit on its own, "Who sent you!?" included, and Saintly / Nasty came only with that credit. Their texts stay:
-- Legion's groups 1 (taunts), 2 (tickle), 4 (I say nothing), 6 (the meat), 7 (said too much) are what the new rows talk.
-- Moves Legion's creature_text 34523 group 1 id 3 (BT 34736 "You waste your strength! ...") to group 8, so the taunts of
-- group 1 never give away the credit line; adds group 9 (BT 34726, the food emote, missing in Legion).
-- Ours: the 3 s / 2 s / 5 s pauses (MoP's), the 50 % for punch and kick (MoP's two random scripts).

-- Texts
DELETE FROM `creature_text` WHERE `CreatureID` = 34523 AND `GroupID` = 1 AND `ID` = 3 AND `BroadcastTextID` = 34736;
DELETE FROM `creature_text` WHERE `CreatureID` = 34523 AND `GroupID` IN (8, 9);
INSERT INTO `creature_text` (`CreatureID`, `GroupID`, `ID`, `Text`, `Type`, `Language`, `Probability`, `Emote`, `Duration`, `Sound`, `BroadcastTextID`, `MinTimer`, `MaxTimer`, `SpellID`, `comment`) VALUES
(34523, 8, 0, 'You waste your strength! Tortusk train us warriors never to talk.', 12, 0, 100, 0, 0, 0, 34736, 0, 0, 0, 'Captured Razormane - punched into talking'),
(34523, 9, 0, 'The %s warily takes the offered food.', 16, 0, 100, 0, 0, 0, 34726, 0, 0, 0, 'Captured Razormane - offered food');

-- The prisoner's options
UPDATE `creature_template` SET `AIName` = 'SmartAI' WHERE `entry` = 34523 AND `ScriptName` = '';
DELETE FROM `smart_scripts` WHERE `entryorguid` = 34523 AND `source_type` = 0 AND `id` BETWEEN 0 AND 23;
DELETE FROM `smart_scripts` WHERE `entryorguid` IN (3452301, 3452302, 3452303, 3452304) AND `source_type` = 9;
INSERT INTO `smart_scripts` (`entryorguid`, `source_type`, `id`, `link`, `Difficulties`, `event_type`, `event_phase_mask`, `event_chance`, `event_flags`, `event_param1`, `event_param2`, `event_param3`, `event_param4`, `event_param5`, `action_type`, `action_param1`, `action_param2`, `action_param3`, `action_param4`, `action_param5`, `action_param6`, `target_type`, `target_param1`, `target_param2`, `target_param3`, `target_param4`, `target_x`, `target_y`, `target_z`, `target_o`, `comment`) VALUES
(34523, 0, 0, 1, '', 62, 0, 100, 0, 10521, 0, 0, 0, 0, 1, 4, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 'Captured Razormane - On Gossip Option 0 (Who sent you) - Say Line 4'),
(34523, 0, 1, 0, '', 61, 0, 100, 0, 0, 0, 0, 0, 0, 72, 0, 0, 0, 0, 0, 0, 7, 0, 0, 0, 0, 0, 0, 0, 0, 'Captured Razormane - Linked - Close Gossip'),
(34523, 0, 2, 3, '', 62, 0, 100, 0, 10521, 1, 0, 0, 0, 64, 1, 0, 0, 0, 0, 0, 7, 0, 0, 0, 0, 0, 0, 0, 0, 'Captured Razormane - On Gossip Option 1 (Punch) - Store Invoker'),
(34523, 0, 3, 4, '', 61, 0, 100, 0, 0, 0, 0, 0, 0, 72, 0, 0, 0, 0, 0, 0, 7, 0, 0, 0, 0, 0, 0, 0, 0, 'Captured Razormane - Linked - Close Gossip'),
(34523, 0, 4, 5, '', 61, 0, 100, 0, 0, 0, 0, 0, 0, 11, 65629, 2, 0, 0, 0, 0, 7, 0, 0, 0, 0, 0, 0, 0, 0, 'Captured Razormane - Linked - Cast Nasty on Invoker'),
(34523, 0, 5, 0, '', 61, 0, 100, 0, 0, 0, 0, 0, 0, 87, 3452301, 3452302, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 'Captured Razormane - Linked - Taunt or Talk (random)'),
(34523, 0, 6, 7, '', 62, 0, 100, 0, 10521, 2, 0, 0, 0, 64, 1, 0, 0, 0, 0, 0, 7, 0, 0, 0, 0, 0, 0, 0, 0, 'Captured Razormane - On Gossip Option 2 (Kick) - Store Invoker'),
(34523, 0, 7, 8, '', 61, 0, 100, 0, 0, 0, 0, 0, 0, 72, 0, 0, 0, 0, 0, 0, 7, 0, 0, 0, 0, 0, 0, 0, 0, 'Captured Razormane - Linked - Close Gossip'),
(34523, 0, 8, 9, '', 61, 0, 100, 0, 0, 0, 0, 0, 0, 11, 65629, 2, 0, 0, 0, 0, 7, 0, 0, 0, 0, 0, 0, 0, 0, 'Captured Razormane - Linked - Cast Nasty on Invoker'),
(34523, 0, 9, 0, '', 61, 0, 100, 0, 0, 0, 0, 0, 0, 87, 3452301, 3452302, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 'Captured Razormane - Linked - Taunt or Talk (random)'),
(34523, 0, 10, 11, '', 62, 0, 100, 0, 10521, 3, 0, 0, 0, 64, 1, 0, 0, 0, 0, 0, 7, 0, 0, 0, 0, 0, 0, 0, 0, 'Captured Razormane - On Gossip Option 3 (Food) - Store Invoker'),
(34523, 0, 11, 12, '', 61, 0, 100, 0, 0, 0, 0, 0, 0, 72, 0, 0, 0, 0, 0, 0, 7, 0, 0, 0, 0, 0, 0, 0, 0, 'Captured Razormane - Linked - Close Gossip'),
(34523, 0, 12, 13, '', 61, 0, 100, 0, 0, 0, 0, 0, 0, 11, 65628, 2, 0, 0, 0, 0, 7, 0, 0, 0, 0, 0, 0, 0, 0, 'Captured Razormane - Linked - Cast Saintly on Invoker'),
(34523, 0, 13, 14, '', 61, 0, 100, 0, 0, 0, 0, 0, 0, 1, 9, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 'Captured Razormane - Linked - Emote Line 9 (takes the food)'),
(34523, 0, 14, 0, '', 61, 0, 100, 0, 0, 0, 0, 0, 0, 80, 3452303, 2, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 'Captured Razormane - Linked - Run Food Script'),
(34523, 0, 15, 16, '', 62, 0, 100, 0, 10521, 4, 0, 0, 0, 64, 1, 0, 0, 0, 0, 0, 7, 0, 0, 0, 0, 0, 0, 0, 0, 'Captured Razormane - On Gossip Option 4 (Tickle) - Store Invoker'),
(34523, 0, 16, 17, '', 61, 0, 100, 0, 0, 0, 0, 0, 0, 72, 0, 0, 0, 0, 0, 0, 7, 0, 0, 0, 0, 0, 0, 0, 0, 'Captured Razormane - Linked - Close Gossip'),
(34523, 0, 17, 18, '', 61, 0, 100, 0, 0, 0, 0, 0, 0, 11, 65628, 2, 0, 0, 0, 0, 7, 0, 0, 0, 0, 0, 0, 0, 0, 'Captured Razormane - Linked - Cast Saintly on Invoker'),
(34523, 0, 18, 0, '', 61, 0, 100, 0, 0, 0, 0, 0, 0, 80, 3452304, 2, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 'Captured Razormane - Linked - Run Tickle Script'),
(34523, 0, 19, 0, '', 38, 0, 100, 0, 0, 2, 0, 0, 0, 82, 1, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 'Captured Razormane - On Data 0 2 (Togrik wakes him) - Add Npc Flag Gossip'),
(3452301, 9, 0, 0, '', 0, 0, 100, 0, 0, 0, 0, 0, 0, 1, 1, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 'Captured Razormane - Script - Say Line 1 (taunt)'),
(3452302, 9, 0, 0, '', 0, 0, 100, 0, 0, 0, 0, 0, 0, 83, 1, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 'Captured Razormane - Script - Remove Npc Flag Gossip'),
(3452302, 9, 1, 0, '', 0, 0, 100, 0, 3000, 3000, 0, 0, 0, 1, 8, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 'Captured Razormane - Script - Say Line 8 (waste your strength)'),
(3452302, 9, 2, 0, '', 0, 0, 100, 0, 2000, 2000, 0, 0, 0, 33, 34529, 0, 0, 0, 0, 0, 12, 1, 0, 0, 0, 0, 0, 0, 0, 'Captured Razormane - Script - Quest Credit to Stored Player'),
(3452302, 9, 3, 0, '', 0, 0, 100, 0, 0, 0, 0, 0, 0, 1, 7, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 'Captured Razormane - Script - Say Line 7 (said too much)'),
(3452302, 9, 4, 0, '', 0, 0, 100, 0, 0, 0, 0, 0, 0, 82, 1, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 'Captured Razormane - Script - Add Npc Flag Gossip'),
(3452303, 9, 0, 0, '', 0, 0, 100, 0, 0, 0, 0, 0, 0, 83, 1, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 'Captured Razormane - Script - Remove Npc Flag Gossip'),
(3452303, 9, 1, 0, '', 0, 0, 100, 0, 3000, 3000, 0, 0, 0, 1, 6, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 'Captured Razormane - Script - Say Line 6 (the meat)'),
(3452303, 9, 2, 0, '', 0, 0, 100, 0, 2000, 2000, 0, 0, 0, 33, 34529, 0, 0, 0, 0, 0, 12, 1, 0, 0, 0, 0, 0, 0, 0, 'Captured Razormane - Script - Quest Credit to Stored Player'),
(3452303, 9, 3, 0, '', 0, 0, 100, 0, 0, 0, 0, 0, 0, 1, 7, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 'Captured Razormane - Script - Say Line 7 (said too much)'),
(3452303, 9, 4, 0, '', 0, 0, 100, 0, 0, 0, 0, 0, 0, 82, 1, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 'Captured Razormane - Script - Add Npc Flag Gossip'),
(3452304, 9, 0, 0, '', 0, 0, 100, 0, 0, 0, 0, 0, 0, 83, 1, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 'Captured Razormane - Script - Remove Npc Flag Gossip'),
(3452304, 9, 1, 0, '', 0, 0, 100, 0, 0, 0, 0, 0, 0, 1, 2, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 'Captured Razormane - Script - Say Line 2 (laughs)'),
(3452304, 9, 2, 0, '', 0, 0, 100, 0, 5000, 5000, 0, 0, 0, 33, 34529, 0, 0, 0, 0, 0, 12, 1, 0, 0, 0, 0, 0, 0, 0, 'Captured Razormane - Script - Quest Credit to Stored Player'),
(3452304, 9, 3, 0, '', 0, 0, 100, 0, 0, 0, 0, 0, 0, 1, 7, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 'Captured Razormane - Script - Say Line 7 (said too much)'),
(3452304, 9, 4, 0, '', 0, 0, 100, 0, 0, 0, 0, 0, 0, 82, 1, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 'Captured Razormane - Script - Add Npc Flag Gossip');

-- Saintly hides all five options, Nasty hides food and tickle (Legion keeps its "13963 in progress" row on each)
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId` = 15 AND `SourceGroup` = 10521 AND `ConditionTypeOrReference` = 1 AND `ConditionValue1` IN (65628, 65629);
INSERT INTO `conditions` (`SourceTypeOrReferenceId`, `SourceGroup`, `SourceEntry`, `SourceId`, `ElseGroup`, `ConditionTypeOrReference`, `ConditionTarget`, `ConditionValue1`, `ConditionValue2`, `ConditionValue3`, `NegativeCondition`, `ErrorTextId`, `ScriptName`, `Comment`) VALUES
(15, 10521, 0, 0, 0, 1, 0, 65628, 0, 0, 1, 0, '', 'Captured Razormane - hide option while the player has Saintly'),
(15, 10521, 1, 0, 0, 1, 0, 65628, 0, 0, 1, 0, '', 'Captured Razormane - hide option while the player has Saintly'),
(15, 10521, 2, 0, 0, 1, 0, 65628, 0, 0, 1, 0, '', 'Captured Razormane - hide option while the player has Saintly'),
(15, 10521, 3, 0, 0, 1, 0, 65628, 0, 0, 1, 0, '', 'Captured Razormane - hide option while the player has Saintly'),
(15, 10521, 4, 0, 0, 1, 0, 65628, 0, 0, 1, 0, '', 'Captured Razormane - hide option while the player has Saintly'),
(15, 10521, 3, 0, 0, 1, 0, 65629, 0, 0, 1, 0, '', 'Captured Razormane - hide option while the player has Nasty'),
(15, 10521, 4, 0, 0, 1, 0, 65629, 0, 0, 1, 0, '', 'Captured Razormane - hide option while the player has Nasty');

-- Togrik's "wake up the prisoner" option (menu 10520 had only its greeting 14554)
DELETE FROM `gossip_menu_option` WHERE `MenuID` = 10520 AND `OptionID` = 0;
INSERT INTO `gossip_menu_option` (`MenuID`, `OptionID`, `OptionNpc`, `OptionText`, `OptionBroadcastTextID`, `ActionMenuID`, `ActionPoiID`, `BoxCoded`, `BoxMoney`, `BoxText`, `BoxBroadcastTextID`, `VerifiedBuild`) VALUES
(10520, 0, 0, 'Togrik, can you wake up the prisoner again?', 34709, 0, 0, 0, 0, '', 0, 0);
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId` = 15 AND `SourceGroup` = 10520 AND `SourceEntry` = 0;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`, `SourceGroup`, `SourceEntry`, `SourceId`, `ElseGroup`, `ConditionTypeOrReference`, `ConditionTarget`, `ConditionValue1`, `ConditionValue2`, `ConditionValue3`, `NegativeCondition`, `ErrorTextId`, `ScriptName`, `Comment`) VALUES
(15, 10520, 0, 0, 0, 9, 0, 13963, 0, 0, 0, 0, '', 'Togrik - wake up the prisoner only while By Hook Or By Crook is in progress');
DELETE FROM `smart_scripts` WHERE `entryorguid` = 34513 AND `source_type` = 0 AND `id` IN (1, 2);
INSERT INTO `smart_scripts` (`entryorguid`, `source_type`, `id`, `link`, `Difficulties`, `event_type`, `event_phase_mask`, `event_chance`, `event_flags`, `event_param1`, `event_param2`, `event_param3`, `event_param4`, `event_param5`, `action_type`, `action_param1`, `action_param2`, `action_param3`, `action_param4`, `action_param5`, `action_param6`, `target_type`, `target_param1`, `target_param2`, `target_param3`, `target_param4`, `target_x`, `target_y`, `target_z`, `target_o`, `comment`) VALUES
(34513, 0, 1, 2, '', 62, 0, 100, 0, 10520, 0, 0, 0, 0, 72, 0, 0, 0, 0, 0, 0, 7, 0, 0, 0, 0, 0, 0, 0, 0, 'Togrik - On Gossip Option 0 (wake the prisoner) - Close Gossip'),
(34513, 0, 2, 0, '', 61, 0, 100, 0, 0, 0, 0, 0, 0, 45, 0, 2, 0, 0, 0, 0, 19, 34523, 30, 0, 0, 0, 0, 0, 0, 'Togrik - Linked - Set Data 0 2 on the Captured Razormane');
