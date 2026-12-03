-- The Lost Isles (lumber yard and Slave Pits): Candy's heart and the shark parts drop as TDB, Candy and Chip talk when
-- attacked, and Sassy, Ace and Izzy speak when they give the Chip and Candy quests.

-- 1. Drops (port of MoP; memory rule: Legion quest drops follow MoP where MoP is higher). Legion: Candy Cane's Fickle
--    Heart 52559 47.688 %, Steamwheedle Shark's Spare Shredder Parts 52530 30.665 %. TDB 4.4.2 + 12.1: 100 % and 75 %.
--    Chip's Still-Beating Heart 52531 is already 100 % in Legion (not touched).
UPDATE `creature_loot_template` SET `Chance` = 100 WHERE `Entry` = 39426 AND `Item` = 52559 AND `QuestRequired` = 1;
UPDATE `creature_loot_template` SET `Chance` = 75 WHERE `Entry` = 39354 AND `Item` = 52530 AND `QuestRequired` = 1;

-- 2. Candy Cane 39426 (port of MoP): "But, sweetie...?" on aggro, "I've met cabin boys..." at 10 %. Legion has no
--    creature_text for her and only the Heartbreaker row (id 0, kept). Sourced: wiki 25243 notes; BroadcastText 39465 / 40623
--    (7.3.5 DB2; female-only texts, the core falls back for male players); TDB 12.1 has group 0 (39465), MoP both.
DELETE FROM `creature_text` WHERE `CreatureID` = 39426 AND `GroupID` IN (0, 1);
INSERT INTO `creature_text` (`CreatureID`,`GroupID`,`ID`,`Text`,`Type`,`Language`,`Probability`,`Emote`,`Duration`,`Sound`,`BroadcastTextID`,`MinTimer`,`MaxTimer`,`SpellID`,`comment`) VALUES
(39426,0,0,'But, sweetie...?',12,0,100,0,0,0,39465,0,0,0,'Candy Cane - on aggro'),
(39426,1,0,'I''ve met cabin boys who were manlier than you. To think I ever wasted my time...',14,0,100,0,0,0,40623,0,0,0,'Candy Cane - at 10 % health');
DELETE FROM `smart_scripts` WHERE `entryorguid` = 39426 AND `source_type` = 0 AND `id` IN (1, 2);
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`Difficulties`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_param4`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(39426,0,1,0,'',4,0,100,0,0,0,0,0,0,1,0,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Candy Cane - On Aggro - Say Line 0'),
(39426,0,2,0,'',2,0,100,1,0,10,0,0,0,1,1,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Candy Cane - Between 0-10% Health - Yell Line 1 (No Repeat)');

-- 3. Chip Endale 39363 (Legion-only: MoP's row predates the ledger): "I can't believe you'd do this to me!" on aggro.
--    Sourced: wiki 25203; comment 2011-07-25 [+15]; BroadcastText 39390. Legion has no text and only the two cast rows (0, 1).
DELETE FROM `creature_text` WHERE `CreatureID` = 39363 AND `GroupID` = 0;
INSERT INTO `creature_text` (`CreatureID`,`GroupID`,`ID`,`Text`,`Type`,`Language`,`Probability`,`Emote`,`Duration`,`Sound`,`BroadcastTextID`,`MinTimer`,`MaxTimer`,`SpellID`,`comment`) VALUES
(39363,0,0,'I can''t believe you''d do this to me!',12,0,100,0,0,0,39390,0,0,0,'Chip Endale - on aggro');
DELETE FROM `smart_scripts` WHERE `entryorguid` = 39363 AND `source_type` = 0 AND `id` = 2;
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`Difficulties`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_param4`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(39363,0,2,0,'',4,0,100,0,0,0,0,0,0,1,0,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Chip Endale - On Aggro - Say Line 0');

-- 4. Accept lines. Sassy 38387 on 25243 (male): "First she left you for Chip, and now the Trade Prince! ..." (port of MoP
--    id 255; BroadcastText 50114; wiki 25243 "On accept"). Legion already says 50115 "She stole your man, girlfriend!"
--    on 25244 (her id 7, group 6, kept); 50114 goes into a new group 8 (SAI id 12: L6b draft 61 takes ids 10 and 11). Ace 38441 on 25203: "I never liked that guy. He stole
--    your girlfriend..." (BroadcastText 50108; MoP SAI 38441 id 202; wiki 25203): new group 8, since Legion's Ace rows 0-10 use
--    groups 0-7 for another scene. Izzy 38647 on 25202: Legion's own text group 4 (BroadcastText 50107 "...Go get his heart,
--    girl!") was never said. Event 47 = SMART_EVENT_QUEST_ACCEPTED (SmartAI::OnStartQuest, Player.cpp ~19442), as the
--    existing accept rows of these NPCs.
DELETE FROM `creature_text` WHERE `CreatureID` IN (38387, 38441) AND `GroupID` = 8;
INSERT INTO `creature_text` (`CreatureID`,`GroupID`,`ID`,`Text`,`Type`,`Language`,`Probability`,`Emote`,`Duration`,`Sound`,`BroadcastTextID`,`MinTimer`,`MaxTimer`,`SpellID`,`comment`) VALUES
(38387,8,0,'First she left you for Chip, and now the Trade Prince! She was never good enough for you, $n.',12,0,100,274,0,0,50114,0,0,0,'Sassy Hardwrench - on 25243 accept'),
(38441,8,0,'I never liked that guy. He stole your girlfriend. I say, good riddance!',12,0,100,273,0,0,50108,0,0,0,'Ace - on 25203 accept');
DELETE FROM `smart_scripts` WHERE `source_type` = 0 AND ((`entryorguid` = 38387 AND `id` = 12) OR (`entryorguid` = 38441 AND `id` = 11) OR (`entryorguid` = 38647 AND `id` = 2));
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`Difficulties`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_param4`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(38387,0,12,0,'',47,0,100,0,25243,0,0,0,0,1,8,0,0,0,0,0,7,0,0,0,0,0,0,0,0,'Sassy Hardwrench - On Quest 25243 Accepted - Say Line 8'),
(38441,0,11,0,'',47,0,100,0,25203,0,0,0,0,1,8,0,0,0,0,0,7,0,0,0,0,0,0,0,0,'Ace - On Quest 25203 Accepted - Say Line 8'),
(38647,0,2,0,'',47,0,100,0,25202,0,0,0,0,1,4,0,0,0,0,0,7,0,0,0,0,0,0,0,0,'Izzy - On Quest 25202 Accepted - Say Line 4');
