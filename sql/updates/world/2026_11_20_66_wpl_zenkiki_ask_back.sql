-- Western Plaguelands, Zen'Kiki, the Druid (26953), A Different Approach (26954), Zen'Kiki and the Cultists (26955): Zen'Kiki can be
-- asked back from Adrine Towhide 44456 or from Zen'Kiki 44863 in the Menders' Stead, and the camp Zen'Kiki can be seen there.
--  * Sourced: both TDBs: Adrine's menu 12722 option 0 (BroadcastText 50822 "Is Zen'Kiki available for some more combat practice?";
--    Legion had the row with another text and nothing behind it), camp Zen'Kiki 44863's menu 11899 (texts 16694 and 16711, option 0
--    BroadcastText 44983); the quest log of 26953 ("Return to the Menders' Stead if you become separated from Zen'Kiki"); Wowhead
--    comments ("talk to him in the camp, and he will start following you again", "go back to TOWHEAD and ask if Zen Kiki is
--    available", "Zen'Kiki will be walking around near the questgiver"). DB2: Escorting Zen'Kiki 83456 / 83819 effect 1 removes See
--    Quest Invis 1 83723 (required area 5367, the Menders' Stead), which sees the camp Zen'Kiki's Generic Quest Invisibility 1 49414.
--  * Legion before: 44863 had 49414 and nothing gave 83723, so no player ever saw him; gossip_menu_id 0; 11899 had no option.
--  * Ours: 83723 by spell_area in the Menders' Stead (the escort's own effect hides the camp copy while Zen'Kiki follows, until the
--    next area change); the options' action (dismiss the old Zen'Kiki, cast the quest's escort again) and when they show (one of the
--    three quests in progress); 16711 once 26955 is handed in. Separate event-62 rows, each with its own conditions (sGossipSelect
--    runs before the menu check), not a link chain. OptionNpc 0 is Legion's plain option (MoP's OptionType 1 is Legion's Vendor).
-- Ported-From: MoP 5.4.8 e4646886 (Scripts/WesternPlaguelands: Dismiss Zen'Kiki with his escort aura and let players ask him back)
UPDATE `gossip_menu_option` SET `OptionText` = 'Is Zen''Kiki available for some more combat practice?', `OptionBroadcastTextID` = 50822, `OptionNpc` = 0 WHERE `MenuID` = 12722 AND `OptionID` = 0;
DELETE FROM `gossip_menu_option` WHERE `MenuID` = 11899 AND `OptionID` = 0;
INSERT INTO `gossip_menu_option` (`MenuID`,`OptionID`,`OptionNpc`,`OptionText`,`OptionBroadcastTextID`,`ActionMenuID`,`ActionPoiID`,`BoxCoded`,`BoxMoney`,`BoxText`,`BoxBroadcastTextID`,`VerifiedBuild`) VALUES
(11899,0,0,'Yes, Zen''Kiki.  Let''s go run some combat practice.',44983,0,0,0,0,'',0,0);
DELETE FROM `gossip_menu_option_locale` WHERE `MenuID` = 11899 AND `OptionID` = 0 AND `Locale` = 'frFR';
INSERT INTO `gossip_menu_option_locale` (`MenuID`,`OptionID`,`Locale`,`OptionText`,`BoxText`) VALUES
(11899,0,'frFR','Oui, Zen’Kiki. Allons nous entraîner.','');
DELETE FROM `gossip_menu` WHERE `MenuID` = 11899 AND `TextID` = 16711;
INSERT INTO `gossip_menu` (`MenuID`,`TextID`) VALUES (11899,16711);

UPDATE `creature_template` SET `gossip_menu_id` = 11899, `AIName` = 'SmartAI', `ScriptName` = '' WHERE `entry` = 44863;

DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId` = 15 AND `SourceGroup` IN (12722, 11899) AND `SourceEntry` = 0;
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId` = 14 AND `SourceGroup` = 11899 AND `SourceEntry` IN (16694, 16711);
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId` = 22 AND `SourceEntry` = 44456 AND `SourceGroup` IN (8, 9) AND `SourceId` = 0;
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId` = 22 AND `SourceEntry` = 44863 AND `SourceGroup` IN (3, 4) AND `SourceId` = 0;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`,`SourceGroup`,`SourceEntry`,`SourceId`,`ElseGroup`,`ConditionTypeOrReference`,`ConditionTarget`,`ConditionValue1`,`ConditionValue2`,`ConditionValue3`,`NegativeCondition`,`ErrorTextId`,`ScriptName`,`Comment`) VALUES
(15,12722,0,0,0,9,0,26953,0,0,0,0,'','Adrine Towhide - Zen''Kiki option while Zen''Kiki, the Druid is in progress'),
(15,12722,0,0,1,9,0,26954,0,0,0,0,'','Adrine Towhide - Zen''Kiki option while A Different Approach is in progress'),
(15,12722,0,0,2,9,0,26955,0,0,0,0,'','Adrine Towhide - Zen''Kiki option while Zen''Kiki and the Cultists is in progress'),
(15,11899,0,0,0,9,0,26953,0,0,0,0,'','Zen''Kiki - practice option while Zen''Kiki, the Druid is in progress'),
(15,11899,0,0,1,9,0,26954,0,0,0,0,'','Zen''Kiki - practice option while A Different Approach is in progress'),
(15,11899,0,0,2,9,0,26955,0,0,0,0,'','Zen''Kiki - practice option while Zen''Kiki and the Cultists is in progress'),
(14,11899,16694,0,0,8,0,26955,0,0,1,0,'','Zen''Kiki - greeting until Zen''Kiki and the Cultists is handed in'),
(14,11899,16711,0,0,8,0,26955,0,0,0,0,'','Zen''Kiki - healer text once Zen''Kiki and the Cultists is handed in'),
(22,8,44456,0,0,9,0,26953,0,0,0,0,'','Adrine Towhide - recast Escorting Zen''Kiki 83456 for Zen''Kiki, the Druid'),
(22,8,44456,0,1,9,0,26954,0,0,0,0,'','Adrine Towhide - recast Escorting Zen''Kiki 83456 for A Different Approach'),
(22,9,44456,0,0,9,0,26955,0,0,0,0,'','Adrine Towhide - recast Escorting Zen''Kiki 83819 for Zen''Kiki and the Cultists'),
(22,3,44863,0,0,9,0,26953,0,0,0,0,'','Zen''Kiki - recast Escorting Zen''Kiki 83456 for Zen''Kiki, the Druid'),
(22,3,44863,0,1,9,0,26954,0,0,0,0,'','Zen''Kiki - recast Escorting Zen''Kiki 83456 for A Different Approach'),
(22,4,44863,0,0,9,0,26955,0,0,0,0,'','Zen''Kiki - recast Escorting Zen''Kiki 83819 for Zen''Kiki and the Cultists');

-- Adrine keeps her rows 0-4 (accept casts, Zen'Kiki Guardian Aura); 5-9 are new
DELETE FROM `smart_scripts` WHERE `entryorguid` = 44456 AND `source_type` = 0 AND `id` BETWEEN 5 AND 9;
DELETE FROM `smart_scripts` WHERE `entryorguid` = 44863 AND `source_type` = 0 AND `id` BETWEEN 0 AND 4;
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`Difficulties`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_param4`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(44456,0,5,0,'',62,0,100,0,12722,0,0,0,0,28,83456,0,0,0,0,0,7,0,0,0,0,0,0,0,0,'Adrine Towhide - On Gossip Option 0 Selected - Remove Escorting Zen''Kiki 83456 (dismisses Zen''Kiki 44269)'),
(44456,0,6,0,'',62,0,100,0,12722,0,0,0,0,28,83819,0,0,0,0,0,7,0,0,0,0,0,0,0,0,'Adrine Towhide - On Gossip Option 0 Selected - Remove Escorting Zen''Kiki 83819 (dismisses Zen''Kiki 44904)'),
(44456,0,7,0,'',62,0,100,0,12722,0,0,0,0,85,83456,2,0,0,0,0,7,0,0,0,0,0,0,0,0,'Adrine Towhide - On Gossip Option 0 Selected - Invoker Cast Escorting Zen''Kiki 83456 (26953 or 26954 in progress)'),
(44456,0,8,0,'',62,0,100,0,12722,0,0,0,0,85,83819,2,0,0,0,0,7,0,0,0,0,0,0,0,0,'Adrine Towhide - On Gossip Option 0 Selected - Invoker Cast Escorting Zen''Kiki 83819 (26955 in progress)'),
(44456,0,9,0,'',62,0,100,0,12722,0,0,0,0,72,0,0,0,0,0,0,7,0,0,0,0,0,0,0,0,'Adrine Towhide - On Gossip Option 0 Selected - Close Gossip'),
(44863,0,0,0,'',62,0,100,0,11899,0,0,0,0,28,83456,0,0,0,0,0,7,0,0,0,0,0,0,0,0,'Zen''Kiki - On Gossip Option 0 Selected - Remove Escorting Zen''Kiki 83456 (dismisses Zen''Kiki 44269)'),
(44863,0,1,0,'',62,0,100,0,11899,0,0,0,0,28,83819,0,0,0,0,0,7,0,0,0,0,0,0,0,0,'Zen''Kiki - On Gossip Option 0 Selected - Remove Escorting Zen''Kiki 83819 (dismisses Zen''Kiki 44904)'),
(44863,0,2,0,'',62,0,100,0,11899,0,0,0,0,85,83456,2,0,0,0,0,7,0,0,0,0,0,0,0,0,'Zen''Kiki - On Gossip Option 0 Selected - Invoker Cast Escorting Zen''Kiki 83456 (26953 or 26954 in progress)'),
(44863,0,3,0,'',62,0,100,0,11899,0,0,0,0,85,83819,2,0,0,0,0,7,0,0,0,0,0,0,0,0,'Zen''Kiki - On Gossip Option 0 Selected - Invoker Cast Escorting Zen''Kiki 83819 (26955 in progress)'),
(44863,0,4,0,'',62,0,100,0,11899,0,0,0,0,72,0,0,0,0,0,0,7,0,0,0,0,0,0,0,0,'Zen''Kiki - On Gossip Option 0 Selected - Close Gossip');

-- The camp Zen'Kiki is seen in the Menders' Stead
DELETE FROM `spell_area` WHERE `spell` = 83723 AND `area` = 5367;
INSERT INTO `spell_area` (`spell`, `area`, `quest_start`, `quest_end`, `aura_spell`, `racemask`, `classmask`, `active_event`, `gender`, `autocast`, `quest_start_status`, `quest_end_status`) VALUES
(83723, 5367, 0, 0, 0, 0, 0, 0, 2, 1, 0, 0);
