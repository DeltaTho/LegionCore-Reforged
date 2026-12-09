-- Azshara B6 draft 90 (Legion): Gormungan 36297 talks - Befriending Giants (14377), Azsharite Experiment Number One (14385), greetings.
-- Legion keeps its own design: credit 36333 on the LAST question (10786/0). Added: the farewell page 10788, the laxative
-- page 10796, the meat is eaten on the first click, greeting texts by state, Greely's text by state, typos.
UPDATE `gossip_menu_option` SET `OptionText` = 'I brought you something to eat.', `OptionBroadcastTextID` = 36351 WHERE `MenuID` = 10780 AND `OptionID` = 0;
UPDATE `gossip_menu_option` SET `ActionMenuID` = 10788 WHERE `MenuID` = 10786 AND `OptionID` = 0;
UPDATE `gossip_menu_option` SET `ActionMenuID` = 10796 WHERE `MenuID` = 10780 AND `OptionID` = 1;
-- ids 0-3 replaced (the two CLOSE_GOSSIP rows go: Player::OnGossipSelect opens ActionMenuID after the script); ids 4-11 untouched here.
DELETE FROM `smart_scripts` WHERE `entryorguid` = 36297 AND `source_type` = 0 AND `id` IN (0, 1, 2, 3);
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`Difficulties`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_param4`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(36297,0,0,0,'',62,0,100,0,10786,0,0,0,0,33,36333,0,0,0,0,0,7,0,0,0,0,0,0,0,0,'Gormungan - On Gossip Select 10786/0 - Quest Credit Secret of Azsharite (farewell 10788 opens by ActionMenuID)'),
(36297,0,1,0,'',62,0,100,0,10780,0,0,0,0,57,49211,1,0,0,0,0,7,0,0,0,0,0,0,0,0,'Gormungan - On Gossip Select 10780/0 - Remove Item Mound o'' Meat'),
(36297,0,2,0,'',62,0,100,0,10780,1,0,0,0,33,36420,0,0,0,0,0,7,0,0,0,0,0,0,0,0,'Gormungan - On Gossip Select 10780/1 - Quest Credit Laxative (page 10796 opens by ActionMenuID)');
-- Greeting of menu 10780: the last passing row wins (Player::GetGossipTextId), rows load in key order.
DELETE FROM `npc_text` WHERE `ID` = 14972;
INSERT INTO `npc_text` (`ID`,`Probability0`,`BroadcastTextID0`,`VerifiedBuild`) VALUES (14972, 1, 36411, 0);
DELETE FROM `gossip_menu` WHERE `MenuID` = 10780 AND `TextID` IN (14964, 14972);
INSERT INTO `gossip_menu` (`MenuID`,`TextID`) VALUES (10780, 14964), (10780, 14972);
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId` = 14 AND `SourceGroup` = 10780 AND `SourceEntry` IN (14964, 14971, 14972);
INSERT INTO `conditions` (`SourceTypeOrReferenceId`,`SourceGroup`,`SourceEntry`,`SourceId`,`ElseGroup`,`ConditionTypeOrReference`,`ConditionTarget`,`ConditionValue1`,`ConditionValue2`,`ConditionValue3`,`NegativeCondition`,`ErrorTextId`,`ScriptName`,`Comment`) VALUES
(14,10780,14964,0,0,9,0,14385,0,0,0,0,'','Gormungan text 14964 (Hallo again) - Azsharite Experiment Number One in progress'),
(14,10780,14964,0,0,2,0,49230,1,0,0,0,'','Gormungan text 14964 (Hallo again) - carries the Giant-Sized Laxative'),
(14,10780,14971,0,0,1,0,68726,1,0,0,0,'','Gormungan text 14971 (Hum - Wha?) - riding a Rocketway Rat (needs draft 91: spellclick 68726)'),
(14,10780,14972,0,0,1,0,68710,0,0,0,0,'','Gormungan text 14972 (did you change your hair?) - Shrunkified'),
(14,10780,14972,0,0,1,0,68726,1,0,1,0,'','Gormungan text 14972 (did you change your hair?) - not riding a Rocketway Rat');
-- Greely, menu 10797: 14970 and the shrink option while 14388 is in the log, complete or not (Legion 9 = incomplete only).
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId` = 14 AND `SourceGroup` = 10797 AND `SourceEntry` = 14970;
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId` = 15 AND `SourceGroup` = 10797 AND `SourceEntry` = 0 AND `ElseGroup` = 1;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`,`SourceGroup`,`SourceEntry`,`SourceId`,`ElseGroup`,`ConditionTypeOrReference`,`ConditionTarget`,`ConditionValue1`,`ConditionValue2`,`ConditionValue3`,`NegativeCondition`,`ErrorTextId`,`ScriptName`,`Comment`) VALUES
(14,10797,14970,0,0,9,0,14388,0,0,0,0,'','Greely text 14970 (ready to be shrunkified?) - Experiment Number Two in progress'),
(14,10797,14970,0,1,28,0,14388,0,0,0,0,'','Greely text 14970 (ready to be shrunkified?) - Experiment Number Two complete'),
(15,10797,0,0,1,28,0,14388,0,0,0,0,'','Greely option Shrink me! - Experiment Number Two complete (may shrink again before handing in)');
UPDATE `gossip_menu_option` SET `OptionText` = 'I''m ready. Shrink me!', `OptionBroadcastTextID` = 36406 WHERE `MenuID` = 10797 AND `OptionID` = 0;
UPDATE `creature_text` SET `Text` = 'Move fast, $n! You''ll revert to regular-size in just a couple of minutes.', `BroadcastTextID` = 36407 WHERE `CreatureID` = 36077 AND `GroupID` = 0 AND `ID` = 0;
