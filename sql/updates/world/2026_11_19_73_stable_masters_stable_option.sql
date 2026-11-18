-- Stable masters: hunters can stable their pets again at the 72 stable masters (npcflag 0x400000) whose gossip menu had options
-- but no stable option ("I'd like to stable my pet here."), and Killium Bouldertoe (Aerie Peak) and Roslyn Paxton (Stormfeather
-- Outpost) greet with their own stable-master menu, with stable, goods and battle-pet healing.
-- How Legion shows it (Player::PrepareGossipMenu): a menu with option rows shows only those rows; menu 0's defaults (incl. 0/12
-- stable) are used only when the creature's own menu has no rows, so none of these menus ever got a stable option from menu 0
-- and the new rows duplicate nothing. An OptionNpc 12 (StableMaster) row needs npcflag 0x400000 on the creature and a hunter;
-- options are keyed by OptionID, so existing OptionIDs (and the SmartAI GOSSIP_SELECT rows on 9821 option 2) keep their meaning.
-- Text: BroadcastTextID 30181 "I'd like to stable my pet here." (hotfixes_legion broadcast_text, frFR in broadcast_text_locale:
-- an option's broadcast-text locale wins over gossip_menu_option_locale), as menu 0's own stable row.
-- Sourced (TDB 4.4.2 = 12.1.0 gossip_menu_option, OptionID 0, OptionNpc 12; TDB has BroadcastTextID 0 there): 9821 (66 stable
-- masters) and 12106 (Bezzil 45789); Killium Bouldertoe 10061 and Roslyn Paxton 43766 on 9821 (TDB creature_template_gossip).
-- Ours (no TDB stable row on these menus; free OptionIDs): 9212 Durkot Wolfbrother 26044 (option 1), 14991 Murog 47764 (option 3;
-- Audrey Burnhep 63596 / Varzok 63626 share the menu without the stable flag and see no change), 21580 Horsemen commander Jerec
-- 126160 (option 0), 100550 Morganus 10055 (option 2; UWOW's own menu id, TDB puts him on 9821). 9576 Soulok Stormfury 26944
-- already had "I'd like to use the stables." (TDB the same, OptionNpc 0, hunter-only condition) that did nothing when picked:
-- it becomes the stable option (OptionNpc 0 -> 12), text kept.
-- Killium and Roslyn: menu 9821's option 2 "heal and revive my battle pets" (10 silver) does nothing unless the creature has
-- Legion's GOSSIP_SELECT row (9981, 9987, 10063, 17666: invoker cast 133994): they get the same row, so the switch adds no paid
-- option that only takes the money (ours, Legion's pattern).
-- Overwrites Legion rows: gossip_menu_option (9576,0) OptionNpc 0 -> 12; creature_template gossip_menu_id 0 -> 9821 and AIName
-- '' -> SmartAI on 10061 and 43766 (neither had smart_scripts). Removes nothing.
DELETE FROM `gossip_menu_option` WHERE (`MenuID`,`OptionID`) IN ((9821,0),(12106,0),(9212,1),(14991,3),(21580,0),(100550,2));
INSERT INTO `gossip_menu_option` (`MenuID`,`OptionID`,`OptionNpc`,`OptionText`,`OptionBroadcastTextID`,`ActionMenuID`,`ActionPoiID`,`BoxCoded`,`BoxMoney`,`BoxText`,`BoxBroadcastTextID`,`VerifiedBuild`) VALUES
(9821,0,12,'I''d like to stable my pet here.',30181,0,0,0,0,NULL,0,0),
(12106,0,12,'I''d like to stable my pet here.',30181,0,0,0,0,NULL,0,0),
(9212,1,12,'I''d like to stable my pet here.',30181,0,0,0,0,NULL,0,0),
(14991,3,12,'I''d like to stable my pet here.',30181,0,0,0,0,NULL,0,0),
(21580,0,12,'I''d like to stable my pet here.',30181,0,0,0,0,NULL,0,0),
(100550,2,12,'I''d like to stable my pet here.',30181,0,0,0,0,NULL,0,0);
UPDATE `gossip_menu_option` SET `OptionNpc` = 12 WHERE `MenuID` = 9576 AND `OptionID` = 0;
UPDATE `creature_template` SET `gossip_menu_id` = 9821, `AIName` = 'SmartAI' WHERE `entry` IN (10061,43766);
DELETE FROM `smart_scripts` WHERE `entryorguid` IN (10061,43766) AND `source_type` = 0;
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`Difficulties`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_param4`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(10061,0,0,0,'',62,0,100,0,9821,2,0,0,0,85,133994,0,0,0,0,0,7,0,0,0,0,0,0,0,0,'Killium Bouldertoe - On gossip 9821 option 2 - Invoker cast Revive Battle Pets'),
(43766,0,0,0,'',62,0,100,0,9821,2,0,0,0,85,133994,0,0,0,0,0,7,0,0,0,0,0,0,0,0,'Roslyn Paxton - On gossip 9821 option 2 - Invoker cast Revive Battle Pets');
