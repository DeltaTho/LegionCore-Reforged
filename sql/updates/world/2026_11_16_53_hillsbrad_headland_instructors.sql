-- Hillsbrad Foothills: in the SI:7 disguise, Instructor Rufus and Drill Sergeant Magnus can be talked to and insulted into a fight
-- for Infiltration, and Captain Crudbeard stays hostile.
-- Legion before this file: Rufus, Magnus and Crudbeard had faction 1534 (Stormpike Guard 730), no gossip and the questgiver flag
-- without quests. Under Lilith's disguise (which forces Stormpike Guard friendly) all three would have been friendly with nothing to
-- say: Infiltration's three kills could not be made in the disguise.
-- Kept from Legion: the instructors' ability spells (now cast by the SmartAI rows below), their template auras.
--
-- Sourced: menus 12472/12473 -> npc_text -> broadcast 49158/49162, options 49159/49163, replies 49160/49161/49164 (TDB 4.4.2), npcflag 1
-- (both TDBs); comment on 28603 ("walk up to them to talk you'll insult them ... they will attack you ... Even as a SI 7").
-- Captain Crudbeard 48924 gets faction 2261 (faction 469, hostile to the Horde) back from Legion's 1534 (Stormpike Guard 730, which the
-- disguise forces friendly: he could then never be fought): both TDBs and TCPP have 2261, and comments on 28603/28556 have him attack
-- on sight in the disguise ("remains aggressive", "he attacks you in disguise"). He gets only his menu, no insult (as MoP 25146db7).
-- Ours: the option -> reply pairing, the in-progress gate, faction 14 for the fight (hostile to players only, FactionTemplate 14:
-- it does not set the Stormpike around them on them) and back when they leave the fight. Legion's SmartAI does not reset on evade
-- (SmartAI::Reset runs only on respawn), so the faction comes back on SMART_EVENT_EVADE (MoP used the reset event); a respawn restores
-- it as well (SmartAI::JustRespawned).
-- The SmartAI rows replace these two creatures' generic AI, so their abilities move into rows 0-5: the TDB 4.4.2 / 12.1.0 SmartAI of
-- 48922 and 48923 (same spells as Legion's creature_template_spell; Magnus' Hammer of Wrath on a casting victim every 5-8 s and the
-- cast flags as the TDB, where MoP's ability wave had 20-30 s).
UPDATE `creature_template` SET `npcflag`=1,`gossip_menu_id`=12472,`AIName`='SmartAI' WHERE `entry`=48922;
UPDATE `creature_template` SET `npcflag`=1,`gossip_menu_id`=12473,`AIName`='SmartAI' WHERE `entry`=48923;
UPDATE `creature_template` SET `npcflag`=1,`gossip_menu_id`=12474,`faction`=2261 WHERE `entry`=48924;

DELETE FROM `npc_text` WHERE `ID` IN (17546,17547,17548);
INSERT INTO `npc_text` (`ID`,`Probability0`,`BroadcastTextID0`,`VerifiedBuild`) VALUES (17546,1,49158,0),(17547,1,49162,0),(17548,1,49166,0);
DELETE FROM `gossip_menu` WHERE `MenuID` IN (12472,12473,12474);
INSERT INTO `gossip_menu` (`MenuID`,`TextID`) VALUES (12472,17546),(12473,17547),(12474,17548);
DELETE FROM `gossip_menu_option` WHERE `MenuID` IN (12472,12473);
INSERT INTO `gossip_menu_option` (`MenuID`,`OptionID`,`OptionNpc`,`OptionText`,`OptionBroadcastTextID`,`ActionMenuID`,`ActionPoiID`,`BoxCoded`,`BoxMoney`,`BoxText`,`BoxBroadcastTextID`,`VerifiedBuild`) VALUES
(12472,0,0,'Dirty, stinkin'' Wildhammer. You know these dwarves only consider you as half a dwarf, right? What does that make you? A gnome?',49159,0,0,0,0,'',0,0),
(12473,0,0,'I guess it''s true then. I didn''t want to believe that you were a yellow-bellied snow licker, but there''s no doubt about it now.',49163,0,0,0,0,'',0,0);
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=15 AND `SourceGroup` IN (12472,12473);
INSERT INTO `conditions` (`SourceTypeOrReferenceId`,`SourceGroup`,`SourceEntry`,`SourceId`,`ElseGroup`,`ConditionTypeOrReference`,`ConditionTarget`,`ConditionValue1`,`ConditionValue2`,`ConditionValue3`,`NegativeCondition`,`ErrorTextId`,`ScriptName`,`Comment`) VALUES
(15,12472,0,0,0,9,0,28603,0,0,0,0,'','Instructor Rufus insult - Infiltration in progress'),
(15,12473,0,0,0,9,0,28603,0,0,0,0,'','Drill Sergeant Magnus insult - Infiltration in progress');

DELETE FROM `creature_text` WHERE `CreatureID` IN (48922,48923);
INSERT INTO `creature_text` (`CreatureID`,`GroupID`,`ID`,`Text`,`Type`,`Language`,`Probability`,`Emote`,`Duration`,`Sound`,`BroadcastTextID`,`MinTimer`,`MaxTimer`,`SpellID`,`comment`) VALUES
(48922,0,0,'What did ye say, Sally?! The only one of us who resembles a gnome is you - after I''m done cuttin'' you into wee pieces!',12,0,100,25,0,0,49160,0,0,0,'Instructor Rufus - insulted'),
(48922,1,0,'Come on then, Nancy! Let''s go!',12,0,100,5,0,0,49161,0,0,0,'Instructor Rufus - insulted'),
(48923,0,0,'What did ye call me? I''ll show ye what a "snow licker" can do!',12,0,100,0,0,0,49164,0,0,0,'Drill Sergeant Magnus - insulted');

DELETE FROM `smart_scripts` WHERE `entryorguid` IN (48922,48923) AND `source_type`=0;
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`Difficulties`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_param4`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(48922,0,0,0,'',0,0,100,0,0,0,3400,4700,0,11,79884,64,0,0,0,0,2,0,0,0,0,0,0,0,0,'Instructor Rufus - In Combat - Lightning Bolt'),
(48922,0,1,0,'',0,0,100,0,5000,7000,12000,14000,0,11,79890,0,0,0,0,0,2,0,0,0,0,0,0,0,0,'Instructor Rufus - In Combat - Flame Shock'),
(48922,0,2,0,'',0,0,100,0,10000,11000,22000,24000,0,11,79886,0,0,0,0,0,2,0,0,0,0,0,0,0,0,'Instructor Rufus - In Combat - Lava Burst'),
(48922,0,3,0,'',1,0,100,0,500,1000,600000,600000,0,11,79892,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Instructor Rufus - OOC - Water Shield'),
(48922,0,4,0,'',16,0,100,0,79892,1,15000,30000,0,11,79892,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Instructor Rufus - Missing Buff - Water Shield'),
(48922,0,5,0,'',0,0,100,0,5000,8000,25000,37000,0,11,39591,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Instructor Rufus - In Combat - Searing Totem'),
(48922,0,10,11,'',62,0,100,0,12472,0,0,0,0,72,0,0,0,0,0,0,7,0,0,0,0,0,0,0,0,'Instructor Rufus - On Gossip Select - Close Gossip'),
(48922,0,11,12,'',61,0,100,0,0,0,0,0,0,1,0,4000,0,0,0,0,7,0,0,0,0,0,0,0,0,'Instructor Rufus - Linked - Say Line 0'),
(48922,0,12,13,'',61,0,100,0,0,0,0,0,0,2,14,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Instructor Rufus - Linked - Set Faction 14'),
(48922,0,13,0,'',61,0,100,0,0,0,0,0,0,49,0,0,0,0,0,0,7,0,0,0,0,0,0,0,0,'Instructor Rufus - Linked - Attack'),
(48922,0,14,0,'',52,0,100,0,0,48922,0,0,0,1,1,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Instructor Rufus - On Text Over Line 0 - Say Line 1'),
(48922,0,15,0,'',7,0,100,0,0,0,0,0,0,2,0,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Instructor Rufus - On Evade - Default Faction'),
(48923,0,0,0,'',0,0,100,0,8000,8000,15000,15000,0,11,79970,0,0,0,0,0,2,0,0,0,0,0,0,0,0,'Drill Sergeant Magnus - In Combat - Divine Storm'),
(48923,0,1,0,'',4,0,100,0,0,0,0,0,0,11,79977,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Drill Sergeant Magnus - On Aggro - Blessing of Might'),
(48923,0,2,0,'',11,0,100,0,0,0,0,0,0,11,79976,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Drill Sergeant Magnus - On Respawn - Retribution Aura'),
(48923,0,3,0,'',13,0,100,0,5000,8000,0,0,0,11,79971,0,0,0,0,0,2,0,0,0,0,0,0,0,0,'Drill Sergeant Magnus - On Victim Casting - Hammer of Wrath'),
(48923,0,4,0,'',2,0,100,1,0,40,0,0,0,11,79972,2,0,0,0,0,1,0,0,0,0,0,0,0,0,'Drill Sergeant Magnus - At 40% HP - Seal of Truth'),
(48923,0,10,11,'',62,0,100,0,12473,0,0,0,0,72,0,0,0,0,0,0,7,0,0,0,0,0,0,0,0,'Drill Sergeant Magnus - On Gossip Select - Close Gossip'),
(48923,0,11,12,'',61,0,100,0,0,0,0,0,0,1,0,0,0,0,0,0,7,0,0,0,0,0,0,0,0,'Drill Sergeant Magnus - Linked - Say Line 0'),
(48923,0,12,13,'',61,0,100,0,0,0,0,0,0,2,14,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Drill Sergeant Magnus - Linked - Set Faction 14'),
(48923,0,13,0,'',61,0,100,0,0,0,0,0,0,49,0,0,0,0,0,0,7,0,0,0,0,0,0,0,0,'Drill Sergeant Magnus - Linked - Attack'),
(48923,0,15,0,'',7,0,100,0,0,0,0,0,0,2,0,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Drill Sergeant Magnus - On Evade - Default Faction');
