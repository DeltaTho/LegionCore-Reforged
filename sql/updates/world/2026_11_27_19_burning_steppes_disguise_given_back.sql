-- Burning Steppes: the Blackrock Disguise (item 63357) stays with the player from Into the Black Tooth Hovel to Enough Damage For One
-- Day (MoP S2 D14: "the item stays until Enough Damage For One Day"; only a lost one is remade).
-- Legion destroys a quest's StartItem when the quest is handed in (Player::RewardQuest -> TakeQuestSourceItem, Player.cpp:19481;
-- 63357 is the StartItem of 28239 / 28432 and 28245 / 28433), so the disguise vanished at Kaoshin's hand-ins and a player who took
-- it off (unmask, right-click, Strategic Cuts by force) could not put it back on during Strategic Cuts, the Kodocaller's Horn and
-- Taking the Horn, until Legion's own give on accepting General Thorg'izog. Quartermaster Kaoshin 48085 hands it back after each
-- of those hand-ins (rather than SpecialFlags 0x10 NOT_REMOVE_SOURCE on the four quests: the give-back also covers a player who
-- took the disguise off and lost the item some other way, and leaves the quests' data as sniffed) (event 20 REWARD_QUEST runs
-- after RewardQuest, QuestHandler.cpp:479-510), only to a player without one in bags or bank and not after Locked and Loaded.
-- Legion's own give on accepting General Thorg'izog (Keeshan 48109 / Eitrigg 48568 smart_scripts id 0, kept) now only for a player
-- without one: ADD_ITEM at max count shows "You can't carry any more of those items" (Player::AddItem -> SendEquipError).
-- Legion-only (Burning Steppes port, scope B).
UPDATE `creature_template` SET `AIName`='SmartAI' WHERE `entry`=48085 AND `ScriptName`='';
DELETE FROM `smart_scripts` WHERE `entryorguid`=48085 AND `source_type`=0 AND `id` BETWEEN 2 AND 5;
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`Difficulties`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_param4`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(48085,0,2,0,'',20,0,100,0,28239,0,0,0,0,56,63357,1,0,0,0,0,7,0,0,0,0,0,0,0,0,'Quartermaster Kaoshin - On Quest Into the Black Tooth Hovel Rewarded - Give Back Blackrock Disguise'),
(48085,0,3,0,'',20,0,100,0,28432,0,0,0,0,56,63357,1,0,0,0,0,7,0,0,0,0,0,0,0,0,'Quartermaster Kaoshin - On Quest Into the Black Tooth Hovel Rewarded - Give Back Blackrock Disguise'),
(48085,0,4,0,'',20,0,100,0,28245,0,0,0,0,56,63357,1,0,0,0,0,7,0,0,0,0,0,0,0,0,'Quartermaster Kaoshin - On Quest Grunt Work Rewarded - Give Back Blackrock Disguise'),
(48085,0,5,0,'',20,0,100,0,28433,0,0,0,0,56,63357,1,0,0,0,0,7,0,0,0,0,0,0,0,0,'Quartermaster Kaoshin - On Quest Grunt Work Rewarded - Give Back Blackrock Disguise');
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=22 AND `SourceEntry`=48085 AND `SourceId`=0 AND `SourceGroup` BETWEEN 3 AND 6;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`,`SourceGroup`,`SourceEntry`,`SourceId`,`ElseGroup`,`ConditionTypeOrReference`,`ConditionTarget`,`ConditionValue1`,`ConditionValue2`,`ConditionValue3`,`NegativeCondition`,`ErrorTextId`,`ScriptName`,`Comment`) VALUES
(22,3,48085,0,0,2,0,63357,1,1,1,0,'','Kaoshin - give the disguise back only to a player without one (bags or bank)'),
(22,4,48085,0,0,2,0,63357,1,1,1,0,'','Kaoshin - give the disguise back only to a player without one (bags or bank)'),
(22,5,48085,0,0,2,0,63357,1,1,1,0,'','Kaoshin - give the disguise back only to a player without one (bags or bank)'),
(22,6,48085,0,0,2,0,63357,1,1,1,0,'','Kaoshin - give the disguise back only to a player without one (bags or bank)'),
(22,3,48085,0,0,8,0,28327,0,0,1,0,'','Kaoshin - not after Locked and Loaded'),
(22,4,48085,0,0,8,0,28453,0,0,1,0,'','Kaoshin - not after Locked and Loaded'),
(22,5,48085,0,0,8,0,28327,0,0,1,0,'','Kaoshin - not after Locked and Loaded'),
(22,6,48085,0,0,8,0,28453,0,0,1,0,'','Kaoshin - not after Locked and Loaded');
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=22 AND `SourceGroup`=1 AND `SourceEntry` IN (48109,48568) AND `SourceId`=0;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`,`SourceGroup`,`SourceEntry`,`SourceId`,`ElseGroup`,`ConditionTypeOrReference`,`ConditionTarget`,`ConditionValue1`,`ConditionValue2`,`ConditionValue3`,`NegativeCondition`,`ErrorTextId`,`ScriptName`,`Comment`) VALUES
(22,1,48109,0,0,2,0,63357,1,1,1,0,'','John J. Keeshan - give the disguise on accepting General Thorg''izog only to a player without one'),
(22,1,48568,0,0,2,0,63357,1,1,1,0,'','Eitrigg - give the disguise on accepting General Thorg''izog only to a player without one');
