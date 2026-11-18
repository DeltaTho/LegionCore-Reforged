-- Arathi Highlands, Hammerfall: Urda 2851 shows "Take me to Revantusk Village." to a player who holds Revantusk Village (26430)
-- ("Speak with Urda if you wish to fly to Revantusk") and flies that player to Revantusk for the path's normal fare, even one who has
-- never been there. She also summons one Enraged Wyvern when attacked, not two.
-- Legion before: no such option, so a player who had never been to Revantusk walked; her aggro rows 0 -> 1 -> 2 summoned 9297 twice.
-- Sourced: the option text (broadcast 43044, frFR in hotfixes_legion; TDB 4.4.2/12.1 and TCPP have it as menu 11684 option 1 with
-- a quest condition); the 7.3.5 spell 80568 "Taxi - Hammerfall to Revantusk" (SEND_TAXI, path 484, node 17 -> 76, unchanged); the
-- quest log line and a Wowhead comment ("the quest enables the flight master to take you there"); one summon on aggro (TDB 4.4.2/12.1:
-- a single cast of 14307 on aggro, plus the yell; 14307 is in neither 5.4.8 nor 7.3.5, so Legion's SUMMON_CREATURE 9297 stays, once).
-- Ours: the option sits on Urda's Legion menu 6944 (shared by 79 flight masters) as option 3, shown only at Urda (OBJECT_ENTRY on the
-- NPC, as Legion's own Thysta option 2 on the same menu) and only while 26430 is incomplete (QUESTTAKEN) or complete (QUEST_COMPLETE):
-- Legion has no QUESTSTATE condition. The gossip-select row carries the same quest gate (source 22), because the AI hears a selection
-- before Player::OnGossipSelect checks the menu. Legion's ActivateTaxiPathTo needs neither the node known nor the player at the node;
-- it charges the path cost.
-- Legion numbers: event 62 GOSSIP_SELECT (menu, OptionID), 61 LINK; action 72 CLOSE_GOSSIP, 85 INVOKER_CAST (spell, cast flags 2
-- TRIGGERED); target 7 ACTION_INVOKER. Conditions 31 OBJECT_ENTRY (TypeID 3 UNIT, entry) on target 1, 9 QUESTTAKEN, 28 QUEST_COMPLETE.
-- Removes Legion's smart_scripts 2851 id 0 link 1 -> 2 and id 1 (the second, identical summon of 9297).
DELETE FROM `gossip_menu_option` WHERE `MenuID` = 6944 AND `OptionID` = 3;
INSERT INTO `gossip_menu_option` (`MenuID`,`OptionID`,`OptionNpc`,`OptionText`,`OptionBroadcastTextID`,`ActionMenuID`,`ActionPoiID`,`BoxCoded`,`BoxMoney`,`BoxText`,`BoxBroadcastTextID`,`VerifiedBuild`) VALUES
(6944,3,0,'Take me to Revantusk Village.',43044,0,0,0,0,'',0,0);
DELETE FROM `gossip_menu_option_locale` WHERE `MenuID` = 6944 AND `OptionID` = 3 AND `Locale` = 'frFR';
INSERT INTO `gossip_menu_option_locale` (`MenuID`,`OptionID`,`Locale`,`OptionText`,`BoxText`) VALUES
(6944,3,'frFR','Je veux me rendre au village des Vengebroches.','');
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId` = 15 AND `SourceGroup` = 6944 AND `SourceEntry` = 3;
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId` = 22 AND `SourceGroup` = 11 AND `SourceEntry` = 2851 AND `SourceId` = 0;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`,`SourceGroup`,`SourceEntry`,`SourceId`,`ElseGroup`,`ConditionTypeOrReference`,`ConditionTarget`,`ConditionValue1`,`ConditionValue2`,`ConditionValue3`,`NegativeCondition`,`ErrorTextId`,`ScriptName`,`Comment`) VALUES
(15,6944,3,0,0,31,1,3,2851,0,0,0,'','Urda - Revantusk option only at Urda'),
(15,6944,3,0,0,9,0,26430,0,0,0,0,'','Urda - Revantusk option while Revantusk Village is incomplete'),
(15,6944,3,0,1,31,1,3,2851,0,0,0,'','Urda - Revantusk option only at Urda'),
(15,6944,3,0,1,28,0,26430,0,0,0,0,'','Urda - Revantusk option while Revantusk Village is complete'),
(22,11,2851,0,0,9,0,26430,0,0,0,0,'','Urda - Revantusk flight while Revantusk Village is incomplete'),
(22,11,2851,0,1,28,0,26430,0,0,0,0,'','Urda - Revantusk flight while Revantusk Village is complete');
UPDATE `creature_template` SET `AIName` = 'SmartAI' WHERE `entry` = 2851;
DELETE FROM `smart_scripts` WHERE `entryorguid` = 2851 AND `source_type` = 0 AND `id` IN (1,10,11);
UPDATE `smart_scripts` SET `link` = 2 WHERE `entryorguid` = 2851 AND `source_type` = 0 AND `id` = 0;
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`Difficulties`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_param4`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(2851,0,10,11,'',62,0,100,0,6944,3,0,0,0,72,0,0,0,0,0,0,7,0,0,0,0,0,0,0,0,'Urda - On Gossip Option 3 Selected - Close Gossip'),
(2851,0,11,0,'',61,0,100,0,0,0,0,0,0,85,80568,2,0,0,0,0,7,0,0,0,0,0,0,0,0,'Urda - Linked - Invoker Cast ''Taxi - Hammerfall to Revantusk''');
