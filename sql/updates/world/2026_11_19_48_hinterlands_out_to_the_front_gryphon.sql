-- The Hinterlands, Aerie Peak, Out to the Front (26548): Guthrum Thunderfist's option "Gryphon Master Talonaxe has ordered me sent to
-- Stormfeather Outpost!" puts the player on a gryphon that flies the Aerie Peak - Stormfeather Outpost route, as the quest text says
-- ("Talk to Guthrum Thunderfist just outside. He'll put you on a gryphon to Stormfeather Outpost").
-- Legion before (UWOW's own): the option read "Send me to Stormtusk Camp." (no broadcast text) and teleported the player straight to
-- Stormfeather Outpost (smart_scripts 8018 id 3, action 62 TELEPORT), with no flight; the selection row had no quest gate (only the
-- menu option, source 15 QUEST_COMPLETE 26548).
-- Sourced: spell 83496 "Taxi: Aerie Peak to Stormfeather Outpost" (7.3.5: SEND_TAXI, TaxiPath 2354, node 43 -> 618), broadcast 44822
-- (in hotfixes_legion with frFR; Legion shows the broadcast text before gossip_menu_option_locale, Player.cpp ~18259), the quest text,
-- and a Wowhead comment ("if u read the description it says u get a free gryphon ride there"). No TDB has this option (MoP's
-- alliance.md issue 10); ours: the option on Guthrum's menu, its gate, the cast.
-- Legion numbers: event 62 GOSSIP_SELECT (8018, option 1), 61 LINK; action 72 CLOSE_GOSSIP, 85 INVOKER_CAST (cast flag 2 TRIGGERED);
-- target 7 ACTION_INVOKER; condition source 22 (SourceGroup = row id + 1) type 28 QUEST_COMPLETE (26548 is a talk quest: complete
-- on accept, Player::AddQuestAndCheckCompletion). The source-22 gate is needed because the AI hears a selection before the menu check.
-- Overwrites gossip_menu_option 8018/1 (text, broadcast 0 -> 44822) and smart_scripts 8018 id 3 (teleport -> close gossip, link 5);
-- inserts smart_scripts 8018 id 5 and the source-22 condition. Removes Legion's frFR gossip_menu_option_locale row for 8018/1
-- ("Envoyez-moi au camp de Stormtusk.", the old option's wrong text): the broadcast's frFR is shown instead (Player::PrepareGossipMenu
-- reads the locale row only for an option without a broadcast), so the row was dead and would come back if the broadcast were removed.
UPDATE `gossip_menu_option` SET `OptionText` = 'Gryphon Master Talonaxe has ordered me sent to Stormfeather Outpost!', `OptionBroadcastTextID` = 44822 WHERE `MenuID` = 8018 AND `OptionID` = 1;
DELETE FROM `smart_scripts` WHERE `entryorguid` = 8018 AND `source_type` = 0 AND `id` IN (3,5);
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`Difficulties`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_param4`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(8018,0,3,5,'',62,0,100,0,8018,1,0,0,0,72,0,0,0,0,0,0,7,0,0,0,0,0,0,0,0,'Guthrum Thunderfist - On Gossip Option 1 Selected - Close Gossip'),
(8018,0,5,0,'',61,0,100,0,0,0,0,0,0,85,83496,2,0,0,0,0,7,0,0,0,0,0,0,0,0,'Guthrum Thunderfist - Linked - Invoker Cast ''Taxi: Aerie Peak to Stormfeather Outpost''');
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId` = 22 AND `SourceGroup` = 4 AND `SourceEntry` = 8018 AND `SourceId` = 0;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`,`SourceGroup`,`SourceEntry`,`SourceId`,`ElseGroup`,`ConditionTypeOrReference`,`ConditionTarget`,`ConditionValue1`,`ConditionValue2`,`ConditionValue3`,`NegativeCondition`,`ErrorTextId`,`ScriptName`,`Comment`) VALUES
(22,4,8018,0,0,28,0,26548,0,0,0,0,'','Guthrum Thunderfist - Stormfeather flight only with Out to the Front complete');
DELETE FROM `gossip_menu_option_locale` WHERE `MenuID` = 8018 AND `OptionID` = 1 AND `Locale` = 'frFR';
