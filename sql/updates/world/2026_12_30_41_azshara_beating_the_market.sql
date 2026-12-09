-- Azshara, Beating the Market (26337): a threatened Bilgewater Foreman 42777 fights the player alone and gives in
-- (data half of npc_azshara_bilgewater_foreman, zone_azshara.cpp).
-- world_legion: UWOW's menu 42777 (no gossip_menu text row: the default greeting) with a copy of option 11659/0, and
-- 16 SmartAI rows: the option set faction 14 (hostile to every player around), excuses by health, credit to the last
-- invoker at 10 %, despawn for the respawn time. Replaced by the sniffed menu 11659 (rows already in world_legion) and
-- the script.

UPDATE `creature_template` SET `gossip_menu_id` = 11659, `AIName` = '', `ScriptName` = 'npc_azshara_bilgewater_foreman' WHERE `entry` = 42777;
DELETE FROM `smart_scripts` WHERE `entryorguid` = 42777 AND `source_type` = 0 AND `id` BETWEEN 0 AND 15;
DELETE FROM `gossip_menu_option` WHERE `MenuID` = 42777 AND `OptionID` = 0;
DELETE FROM `gossip_menu_option_locale` WHERE `MenuID` = 42777 AND `OptionID` = 0;

-- The threat only with the quest in the log (UWOW's condition, moved to the sniffed option); which menu text shows
-- when (ours: neither TDB has conditions on menu 11659; 16297 "Got any leads on some lucrative contracts?" is the
-- greeting, 16298 "Word on the docks is that you've been poking around my construction sites..." the one for a player
-- on the quest). Player::GetGossipTextId keeps the last row whose conditions pass; these two exclude each other.
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId` = 15 AND `SourceGroup` IN (42777, 11659) AND `SourceEntry` = 0;
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId` = 14 AND `SourceGroup` = 11659 AND `SourceEntry` IN (16297, 16298);
INSERT INTO `conditions` (`SourceTypeOrReferenceId`,`SourceGroup`,`SourceEntry`,`SourceId`,`ElseGroup`,`ConditionTypeOrReference`,
  `ConditionTarget`,`ConditionValue1`,`ConditionValue2`,`ConditionValue3`,`NegativeCondition`,`ErrorTextId`,`ScriptName`,`Comment`) VALUES
(15,11659,0,0,0,9,0,26337,0,0,0,0,'','Bilgewater Foreman: the threat only with Beating the Market in the log'),
(14,11659,16297,0,0,9,0,26337,0,0,1,0,'','Bilgewater Foreman: greeting unless Beating the Market is in the log'),
(14,11659,16298,0,0,9,0,26337,0,0,0,0,'','Bilgewater Foreman: construction-site text while Beating the Market is in the log');

-- He is fought by a level 84-90 character (QuestMaxScalingLevel 90): the Twilight Highlands range of the quest line
-- (ours: no sniff of this entry).
DELETE FROM `creature_template_scaling` WHERE `Entry` = 42777;
INSERT INTO `creature_template_scaling` (`Entry`,`LevelScalingMin`,`LevelScalingMax`,`LevelScalingDeltaMin`,`LevelScalingDeltaMax`,`LevelScalingDuration`,`VerifiedBuild`) VALUES
(42777,84,90,0,0,0,0);

-- Texts 0-6 as the broadcast texts 42724, 42738-42743 (both TDBs). UWOW's rows had no broadcast id on 3, 5 and 6 and
-- other wording on them ("Less rivets means", "Okay okay, stop! You make", "these ships"). Emotes are MoP's.
-- creature_text_locale frFR rows 3, 5, 6 stay (same keys); the broadcast text's locale is used first.
DELETE FROM `creature_text` WHERE `CreatureID` = 42777;
INSERT INTO `creature_text` (`CreatureID`,`GroupID`,`ID`,`Text`,`Type`,`Language`,`Probability`,`Emote`,`Duration`,`Sound`,`BroadcastTextID`,`MinTimer`,`MaxTimer`,`SpellID`,`comment`) VALUES
(42777,0,0,'Nobody tells me how to run my business here.',12,0,100,25,0,0,42724,0,0,0,'Bilgewater Foreman to Player - refuses'),
(42777,1,0,'It was just a couple of rivets. That ship had plenty!',12,0,100,5,0,0,42738,0,0,0,'Bilgewater Foreman - excuse 1'),
(42777,2,0,'I''m sure it would''ve been seaworthy in calm waters.',12,0,100,15,0,0,42739,0,0,0,'Bilgewater Foreman - excuse 2'),
(42777,3,0,'Less rivets mean a cleaner environment!',12,0,100,25,0,0,42740,0,0,0,'Bilgewater Foreman - excuse 3'),
(42777,4,0,'...can we settle this with cash?',12,0,100,0,0,0,42741,0,0,0,'Bilgewater Foreman - excuse 4'),
(42777,5,0,'Okay okay, stop! Stop! You make a compelling argument.',12,0,100,5,0,0,42742,0,0,0,'Bilgewater Foreman - gives in'),
(42777,6,0,'I''ll double the worker shifts and put in my own money to get those ships seaworthy and back on schedule. Count on it!',12,0,100,1,0,0,42743,0,0,0,'Bilgewater Foreman - promise');
