-- Eastern Plaguelands, Augustus' Receipt Book (27534): Augustus the Touched trades once his receipt book is back, greets by
-- state and yells his prices now and then. npc_augustus_the_touched (zone_eastern_plaguelands.cpp:68-91) offered the trade
-- only for the classic quest 6164, which nothing starts in Legion (no creature_queststarter row), so he never traded.
-- Sourced: the "Yes, Augustus. I would like to do business." option appears with this quest (wiki Notes; comment 2013-08-28
--   [+8]); menu 4085, its option (OptionNpc 1 Vendor, broadcast 7623) and both texts are Legion's rows already; the yells,
--   their emote and timer (both TDBs: creature_text 12384 group 0, broadcast 7627-7629, SmartAI out of combat 1-15 s then
--   every 150-180 s; comments 2010-11-26 [+24], 2010-09-12, 2011-01-01). Ours: which greeting goes with which state, and
--   "Commerce! I crave it!" (broadcast 7622, Legion's one line) among the yells.
-- Runtime [V]: with no ScriptName, HandleGossipHelloOpcode builds menu 4085 itself (NPCHandler.cpp:326-329):
--   PrepareGossipMenu skips an option whose source-15 conditions fail and needs npcflag 0x80 for a Vendor option (12384 has
--   131), GetGossipTextId takes the last text whose source-14 conditions pass (Player.cpp:18533-18545), the option sends the
--   vendor list (18413). Vendor conditions are source 25 in Legion (MoP 23), grouped by vendor entry (ConditionMgr.cpp:1429).
-- Replaces: creature_template 12384 ScriptName npc_augustus_the_touched -> '' and AIName '' -> SmartAI; creature_text 12384
--   group 0 id 0 ("Commerce! Oh, how I yearn for her!", broadcast 7622, no emote: the client shows broadcast 7622 anyway),
--   which comes back as id 3 with its emote. The C++ class npc_augustus_the_touched is then unused (no other creature uses it);
--   the finale section removes it from zone_eastern_plaguelands.cpp.
UPDATE `creature_template` SET `ScriptName`='',`AIName`='SmartAI' WHERE `entry`=12384;
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId` IN (14,15) AND `SourceGroup`=4085;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`,`SourceGroup`,`SourceEntry`,`SourceId`,`ElseGroup`,`ConditionTypeOrReference`,`ConditionTarget`,`ConditionValue1`,`ConditionValue2`,`ConditionValue3`,`NegativeCondition`,`ErrorTextId`,`ScriptName`,`Comment`) VALUES
(15,4085,0,0,0,8,0,27534,0,0,0,0,'','Augustus the Touched: trade once Augustus'' Receipt Book is rewarded'),
(14,4085,4979,0,0,8,0,27534,0,0,1,0,'','Augustus the Touched: text before the receipt book'),
(14,4085,4980,0,0,8,0,27534,0,0,0,0,'','Augustus the Touched: text after the receipt book');
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=25 AND `SourceGroup`=12384;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`,`SourceGroup`,`SourceEntry`,`SourceId`,`ElseGroup`,`ConditionTypeOrReference`,`ConditionTarget`,`ConditionValue1`,`ConditionValue2`,`ConditionValue3`,`NegativeCondition`,`ErrorTextId`,`ScriptName`,`Comment`) VALUES
(25,12384,4604,0,0,8,0,27534,0,0,0,0,'','Augustus the Touched: sells only once Augustus'' Receipt Book is rewarded'),
(25,12384,4605,0,0,8,0,27534,0,0,0,0,'','Augustus the Touched: sells only once Augustus'' Receipt Book is rewarded'),
(25,12384,4606,0,0,8,0,27534,0,0,0,0,'','Augustus the Touched: sells only once Augustus'' Receipt Book is rewarded'),
(25,12384,4607,0,0,8,0,27534,0,0,0,0,'','Augustus the Touched: sells only once Augustus'' Receipt Book is rewarded'),
(25,12384,4608,0,0,8,0,27534,0,0,0,0,'','Augustus the Touched: sells only once Augustus'' Receipt Book is rewarded'),
(25,12384,8948,0,0,8,0,27534,0,0,0,0,'','Augustus the Touched: sells only once Augustus'' Receipt Book is rewarded'),
(25,12384,15902,0,0,8,0,27534,0,0,0,0,'','Augustus the Touched: sells only once Augustus'' Receipt Book is rewarded');
DELETE FROM `creature_text` WHERE `CreatureID`=12384;
INSERT INTO `creature_text` (`CreatureID`,`GroupID`,`ID`,`Text`,`Type`,`Language`,`Probability`,`Emote`,`Duration`,`Sound`,`BroadcastTextID`,`MinTimer`,`MaxTimer`,`SpellID`,`comment`) VALUES
(12384,0,0,'You won''t find better prices anywhere!',14,0,100,22,0,0,7627,0,0,0,'Augustus the Touched'),
(12384,0,1,'I''m Augustus, and my prices are INSANE!',14,0,100,22,0,0,7628,0,0,0,'Augustus the Touched'),
(12384,0,2,'I''m Augustus!  You want it, I got it!  You wanna sell it, then I want it!',14,0,100,22,0,0,7629,0,0,0,'Augustus the Touched'),
(12384,0,3,'Commerce!  I crave it!',14,0,100,22,0,0,7622,0,0,0,'Augustus the Touched');
DELETE FROM `smart_scripts` WHERE `entryorguid`=12384 AND `source_type`=0;
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`Difficulties`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_param4`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(12384,0,0,0,'',1,0,100,0,1000,15000,150000,180000,0,1,0,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Augustus the Touched - Out of Combat - Say Line 0');
