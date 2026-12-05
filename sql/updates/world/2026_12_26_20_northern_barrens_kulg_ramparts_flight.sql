-- Northern Barrens / Azshara border: Kulg Gorespatter flies a player who holds To The Ramparts! (13866) to the Mor'shan Ramparts.
-- Legion before: Kulg 34195 starts 13866 ("I'll send you there") but had no menu (gossip_menu_id 0), no option and no script:
-- the player had to walk across Ashenvale. 13866 has no objectives and no SpecialFlags 2, so it is complete the moment it is
-- taken: the option is shown while it is in the log, taken or complete.
-- Sourced: the option text BroadcastText 34373 "Send me to the Mor'shan Ramparts, Kulg."; spell 64789 "Azshara Entrance to
--   Mor'Shan Ramparts Taxi Spell" (7.3.5 DB2: SEND_TAXI path 1201, taxi node 346 "Azshara to Mor'shan Ramparts" at Kulg's
--   spot (2873.5, -3740.5) -> node 347 "Mor'shan Landing" (1225.8, -2250.9), 37 path nodes, cost 0). Legion's EffectSendTaxi
--   flies spell taxis free of charge. Menu id 10439 is MoP's (LoA's) id for Kulg; it is free in Legion.
-- Ours (as MoP 24456960 / 292f3aa6): Kulg's greeting npc_text 14475 = BroadcastText 34372 "Tread lightly through these woods,
--   $c. It is as though the trees themselves have eyes and whisper to our foes." (no TDB has npc_text 14475; 34372 sits
--   beside his option text 34373). Without a text row the menu would open on the default greeting.
-- Overwrites creature_template 34195 gossip_menu_id 0 -> 10439 and AIName '' -> SmartAI (it had no smart_scripts rows).
UPDATE `creature_template` SET `gossip_menu_id`=10439, `AIName`='SmartAI' WHERE `entry`=34195;

DELETE FROM `npc_text` WHERE `ID`=14475;
INSERT INTO `npc_text` (`ID`,`Probability0`,`Probability1`,`Probability2`,`Probability3`,`Probability4`,`Probability5`,`Probability6`,`Probability7`,`BroadcastTextID0`,`BroadcastTextID1`,`BroadcastTextID2`,`BroadcastTextID3`,`BroadcastTextID4`,`BroadcastTextID5`,`BroadcastTextID6`,`BroadcastTextID7`,`VerifiedBuild`) VALUES
(14475,1,0,0,0,0,0,0,0,34372,0,0,0,0,0,0,0,0);

DELETE FROM `gossip_menu` WHERE `MenuID`=10439 AND `TextID`=14475;
INSERT INTO `gossip_menu` (`MenuID`,`TextID`) VALUES
(10439,14475);

DELETE FROM `gossip_menu_option` WHERE `MenuID`=10439 AND `OptionID`=0;
INSERT INTO `gossip_menu_option` (`MenuID`,`OptionID`,`OptionNpc`,`OptionText`,`OptionBroadcastTextID`,`ActionMenuID`,`ActionPoiID`,`BoxCoded`,`BoxMoney`,`BoxText`,`BoxBroadcastTextID`,`VerifiedBuild`) VALUES
(10439,0,0,'Send me to the Mor''shan Ramparts, Kulg.',34373,0,0,0,0,'',0,0);

-- Shown while 13866 is taken (QUESTTAKEN 9 = incomplete) or complete (QUEST_COMPLETE 28): it completes on accept
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=15 AND `SourceGroup`=10439 AND `SourceEntry`=0;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`,`SourceGroup`,`SourceEntry`,`SourceId`,`ElseGroup`,`ConditionTypeOrReference`,`ConditionTarget`,`ConditionValue1`,`ConditionValue2`,`ConditionValue3`,`NegativeCondition`,`ErrorTextId`,`ScriptName`,`Comment`) VALUES
(15,10439,0,0,0,9,0,13866,0,0,0,0,'','Kulg - flight option while To The Ramparts! is taken'),
(15,10439,0,0,1,28,0,13866,0,0,0,0,'','Kulg - flight option while To The Ramparts! is complete');

-- GOSSIP_SELECT 62 (menu 10439, option 0) -> CLOSE_GOSSIP 72; LINK 61 -> INVOKER_CAST 85 64789 with SMARTCAST_TRIGGERED 2 on
-- the invoker (target 7): the player casts the taxi spell on himself. sGossipSelect runs before the menu check, so the
-- second row repeats the quest conditions (source 22).
DELETE FROM `smart_scripts` WHERE `entryorguid`=34195 AND `source_type`=0 AND `id` IN (0,1);
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`Difficulties`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_param4`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(34195,0,0,1,'',62,0,100,0,10439,0,0,0,0,72,0,0,0,0,0,0,7,0,0,0,0,0,0,0,0,'Kulg Gorespatter - On Gossip Select - Close Gossip'),
(34195,0,1,0,'',61,0,100,0,0,0,0,0,0,85,64789,2,0,0,0,0,7,0,0,0,0,0,0,0,0,'Kulg Gorespatter - Linked - Invoker Casts Azshara Entrance to Mor''Shan Ramparts Taxi Spell');

DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=22 AND `SourceGroup`=2 AND `SourceEntry`=34195;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`,`SourceGroup`,`SourceEntry`,`SourceId`,`ElseGroup`,`ConditionTypeOrReference`,`ConditionTarget`,`ConditionValue1`,`ConditionValue2`,`ConditionValue3`,`NegativeCondition`,`ErrorTextId`,`ScriptName`,`Comment`) VALUES
(22,2,34195,0,0,9,0,13866,0,0,0,0,'','Kulg - flight only with To The Ramparts! taken'),
(22,2,34195,0,1,28,0,13866,0,0,0,0,'','Kulg - flight only with To The Ramparts! complete');
