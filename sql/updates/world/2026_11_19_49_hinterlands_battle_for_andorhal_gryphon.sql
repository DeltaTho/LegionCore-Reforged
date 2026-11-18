-- The Hinterlands, Aerie Peak, The Battle for Andorhal (28505): Guthrum Thunderfist's option "I need a gryphon, Guthrum. I'm headed to
-- Western Plaguelands. My king needs me!" puts the player on a gryphon that flies the Aerie Peak - Andorhal route, as the quest says
-- ("Speak with Guthrum Thunderfist outside. He'll put you on the first gryphon out to Andorhal"; log: "Speak with Guthrum Thunderfist
-- to fly to Andorhal in Western Plaguelands").
-- Legion before (UWOW's own): the option teleported the player straight into Andorhal (smart_scripts 8018 id 4, action 62 TELEPORT to
-- 1350, -1326, 51), with no flight; the selection row had no quest gate of its own (only the menu option, source 15 QUEST_COMPLETE 28505).
-- Sourced: the quest text and log text; TaxiPath 2459 (7.3.5 DB2: node 43 Aerie Peak -> 650 Andorhal, Western Plaguelands, 58 copper).
-- No 7.3.5 spell sends this path (no SEND_TAXI effect with misc 2459) and no TDB has the option. Ours: the flight through SmartAI
-- ACTIVATE_TAXI and its gate.
-- Legion numbers (SmartScript.cpp): event 62 GOSSIP_SELECT (menu 8018, option 2), 61 LINK; action 72 CLOSE_GOSSIP, 52 ACTIVATE_TAXI
-- (param1 = TaxiPath id: Player::ActivateTaxiPathTo(path) -> nodes 43 -> 650, mount from node 43 for the player's team); target 7
-- ACTION_INVOKER; condition source 22 (SourceGroup = row id + 1 = 5) type 28 QUEST_COMPLETE 28505 (no objectives: complete on accept),
-- because the AI hears a selection before Player::OnGossipSelect checks the option was on the menu.
-- Replaces smart_scripts 8018 id 4 (teleport) with CLOSE_GOSSIP linked to the new id 6; inserts id 6 and the source-22 condition. The
-- option row 8018/2 (broadcast 48878, frFR in hotfixes_legion) and its source-15 condition stay as Legion has them.
DELETE FROM `smart_scripts` WHERE `entryorguid` = 8018 AND `source_type` = 0 AND `id` IN (4,6);
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`Difficulties`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_param4`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(8018,0,4,6,'',62,0,100,0,8018,2,0,0,0,72,0,0,0,0,0,0,7,0,0,0,0,0,0,0,0,'Guthrum Thunderfist - On Gossip Option 2 Selected - Close Gossip'),
(8018,0,6,0,'',61,0,100,0,0,0,0,0,0,52,2459,0,0,0,0,0,7,0,0,0,0,0,0,0,0,'Guthrum Thunderfist - Linked - Activate Taxi Path 2459 (Aerie Peak - Andorhal)');
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId` = 22 AND `SourceGroup` = 5 AND `SourceEntry` = 8018 AND `SourceId` = 0;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`,`SourceGroup`,`SourceEntry`,`SourceId`,`ElseGroup`,`ConditionTypeOrReference`,`ConditionTarget`,`ConditionValue1`,`ConditionValue2`,`ConditionValue3`,`NegativeCondition`,`ErrorTextId`,`ScriptName`,`Comment`) VALUES
(22,5,8018,0,0,28,0,28505,0,0,0,0,'','Guthrum Thunderfist - Andorhal flight only with The Battle for Andorhal complete');
