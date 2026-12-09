-- Azshara B6 draft 94 (Legion): The Blackmaw Doublecross (14435) - prerequisites, Andorel's pages and teleport, the disguise remarks.
UPDATE `quest_template_addon` SET `PrevQuestID` = 14433 WHERE `ID` = 14435;
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId` = 19 AND `SourceGroup` = 0 AND `SourceEntry` = 14435;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`,`SourceGroup`,`SourceEntry`,`SourceId`,`ElseGroup`,`ConditionTypeOrReference`,`ConditionTarget`,`ConditionValue1`,`ConditionValue2`,`ConditionValue3`,`NegativeCondition`,`ErrorTextId`,`ScriptName`,`Comment`) VALUES
(19,0,14435,0,0,8,0,14431,0,0,0,0,'','The Blackmaw Doublecross - after The Blackmaw Scar'),
(19,0,14435,0,0,8,0,14432,0,0,0,0,'','The Blackmaw Doublecross - after A Pale Brew');
-- Andorel keeps Legion's menu 36596 (its option has a frFR row); the menu had no text row at all.
DELETE FROM `npc_text` WHERE `ID` IN (15009, 15014);
INSERT INTO `npc_text` (`ID`,`Probability0`,`BroadcastTextID0`,`VerifiedBuild`) VALUES (15009, 1, 36566, 0), (15014, 1, 36567, 0);
DELETE FROM `gossip_menu` WHERE `MenuID` = 36596;
INSERT INTO `gossip_menu` (`MenuID`,`TextID`) VALUES (36596, 15008), (36596, 15009), (36596, 15014);
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId` = 14 AND `SourceGroup` = 36596;
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId` = 15 AND `SourceGroup` = 36596 AND `SourceEntry` = 0 AND `ConditionTypeOrReference` = 1;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`,`SourceGroup`,`SourceEntry`,`SourceId`,`ElseGroup`,`ConditionTypeOrReference`,`ConditionTarget`,`ConditionValue1`,`ConditionValue2`,`ConditionValue3`,`NegativeCondition`,`ErrorTextId`,`ScriptName`,`Comment`) VALUES
(14,36596,15009,0,0,9,0,14435,0,0,0,0,'','Andorel text 15009 (put on the disguise) - The Blackmaw Doublecross in progress'),
(14,36596,15014,0,0,1,0,69059,0,0,0,0,'','Andorel text 15014 (it holds only a few minutes) - Friend of the Blackmaw'),
(15,36596,0,0,0,1,0,69059,0,0,0,0,'','Andorel teleport option - only while disguised (Friend of the Blackmaw)');
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId` = 13 AND `SourceEntry` = 69054;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`,`SourceGroup`,`SourceEntry`,`SourceId`,`ElseGroup`,`ConditionTypeOrReference`,`ConditionTarget`,`ConditionValue1`,`ConditionValue2`,`ConditionValue3`,`NegativeCondition`,`ErrorTextId`,`ScriptName`,`Comment`) VALUES
(13,2,69054,0,0,31,0,3,8586,0,0,0,'','Ambassador Disguise effect 1 - Haggrum Bloodfist'),
(13,2,69054,0,1,31,0,3,36596,0,0,0,'','Ambassador Disguise effect 1 - Andorel Sunsworn');
DELETE FROM `creature_text` WHERE (`CreatureID` = 8586 AND `GroupID` = 0) OR (`CreatureID` = 36596 AND `GroupID` IN (0, 1));
INSERT INTO `creature_text` (`CreatureID`,`GroupID`,`ID`,`Text`,`Type`,`Language`,`Probability`,`Emote`,`Duration`,`Sound`,`BroadcastTextID`,`MinTimer`,`MaxTimer`,`SpellID`,`comment`) VALUES
(8586,0,0,'Har! You look uglier than usual, $n!',12,0,100,0,0,0,36552,0,0,0,'Haggrum Bloodfist - the disguise goes on'),
(36596,0,0,'That''s a primitive disguise spell, $r, but it should suffice.',12,0,100,0,0,0,36555,0,0,0,'Andorel Sunsworn - the disguise goes on'),
(36596,1,0,'Poor $n. You''ve sent $ghim:her; on a suicide mission, Haggrum.',12,0,100,0,0,0,36569,0,0,0,'Andorel Sunsworn - as he teleports the player to Blackmaw Hold');
UPDATE `creature_template` SET `AIName` = 'SmartAI' WHERE `entry` = 8586 AND `AIName` = '' AND `ScriptName` = '';
DELETE FROM `smart_scripts` WHERE `entryorguid` = 8586 AND `source_type` = 0 AND `id` BETWEEN 0 AND 4;
DELETE FROM `smart_scripts` WHERE `entryorguid` = 36596 AND `source_type` = 0 AND `id` BETWEEN 0 AND 7;
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`Difficulties`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_param4`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(8586,0,0,1,'',8,0,100,0,69054,0,0,0,0,64,1,0,0,0,0,0,7,0,0,0,0,0,0,0,0,'Haggrum Bloodfist - On Spellhit Ambassador Disguise - Store the player (list 1)'),
(8586,0,1,2,'',61,0,100,0,0,0,0,0,0,100,1,0,0,0,0,0,19,36596,30,0,0,0,0,0,0,'Haggrum Bloodfist - Linked - Send list 1 to Andorel'),
(8586,0,2,3,'',61,0,100,0,0,0,0,0,0,45,1,1,0,0,0,0,1,0,0,0,0,0,0,0,0,'Haggrum Bloodfist - Linked - Set Data 1 1 on self'),
(8586,0,3,0,'',61,0,100,0,0,0,0,0,0,45,1,1,0,0,0,0,19,36596,30,0,0,0,0,0,0,'Haggrum Bloodfist - Linked - Set Data 1 1 on Andorel'),
(8586,0,4,0,'',38,0,100,0,1,1,3000,3000,0,1,0,0,0,0,0,0,12,1,0,0,0,0,0,0,0,'Haggrum Bloodfist - On Data Set 1 1 - Say Line 0 to the disguised player'),
(36596,0,0,1,'',62,0,100,0,36596,0,0,0,0,1,1,0,0,0,0,0,7,0,0,0,0,0,0,0,0,'Andorel Sunsworn - On Gossip Select 36596/0 - Say Line 1 (Poor $n)'),
(36596,0,1,3,'',61,0,100,0,0,0,0,0,0,72,0,0,0,0,0,0,7,0,0,0,0,0,0,0,0,'Andorel Sunsworn - Linked - Close Gossip'),
(36596,0,3,0,'',61,0,100,0,0,0,0,0,0,62,1,0,0,0,0,0,7,0,0,0,0,4279.23,-5084.49,132.28,2.2,'Andorel Sunsworn - Linked - Teleport the player into Blackmaw Hold (point of the event_scripts 24885 row, what 69074 sends; was: the player cast 69074 on Andorel)'),
(36596,0,2,4,'',8,0,100,0,69054,0,0,0,0,64,1,0,0,0,0,0,7,0,0,0,0,0,0,0,0,'Andorel Sunsworn - On Spellhit Ambassador Disguise - Store the player (list 1)'),
(36596,0,4,5,'',61,0,100,0,0,0,0,0,0,100,1,0,0,0,0,0,19,8586,30,0,0,0,0,0,0,'Andorel Sunsworn - Linked - Send list 1 to Haggrum'),
(36596,0,5,6,'',61,0,100,0,0,0,0,0,0,45,1,1,0,0,0,0,1,0,0,0,0,0,0,0,0,'Andorel Sunsworn - Linked - Set Data 1 1 on self'),
(36596,0,6,0,'',61,0,100,0,0,0,0,0,0,45,1,1,0,0,0,0,19,8586,30,0,0,0,0,0,0,'Andorel Sunsworn - Linked - Set Data 1 1 on Haggrum'),
(36596,0,7,0,'',38,0,100,0,1,1,3000,3000,0,1,0,0,0,0,0,0,12,1,0,0,0,0,0,0,0,'Andorel Sunsworn - On Data Set 1 1 - Say Line 0 to the disguised player');
