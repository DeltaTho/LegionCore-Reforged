-- Eastern Plaguelands, Fiona's Caravan: Fiona's and Beezil's greetings follow the story, Beezil can be asked to join the
-- caravan, and the freed Gidwin carries IMMUNE_TO_PC as both TDBs have it.
--
--  * Before (Legion): Fiona's menu 12022 held two greetings ("Where are those lunkheads?" and "Why would he run off like
--    that?!") with no conditions, so the last one loaded showed for the whole zone; three of her five greetings (16945, 16946,
--    16948) existed as npc_text but were in no menu. Beezil 46022 had no gossip menu at all (creature_template gossip_menu_id
--    0, so his menu 12081 with its two greetings was never shown) and no option to join; his answer 16957 / menu 12082 did not
--    exist. Gidwin 45431 had unit_flags 0 (his faction 35 already kept players from attacking him).
--  * Sourced: the texts and Beezil's option (menu 12081 option 0 broadcast 46119 -> menu 12082 npc_text 16957, broadcast 46118,
--    TDB 4.4.2); Beezil's menu 12081 on his template (MoP, TDB); 45431 IMMUNE_TO_PC (both TDBs).
--  * Ours (MoP's, user-tested): when each greeting shows, read from what it says:
--      16848 "Where are those lunkheads?"                  while Gidwin (27369) or Tarenar (27372) is not back
--      16945 "Looks like they found their way back home."  both back, Onward not yet taken
--      16946 "I'd like to set up shop in Light's Hope..."  on the road (Onward taken), until Gidwin runs off
--      16947 "Why would he run off like that?!"            Ix'lar 27487 or Impatience 27488 handed in, until 27526 is handed in
--      16948 "Good to see you again, $n!"                  from Gidwin's Fate Revealed 27526 rewarded
--    MoP's QUESTSTATE (47) conditions on 27373 become QUEST_NONE 14 here (enum-flags.md: Legion 47 is TERRAIN_SWAP;
--    ConditionMgr.cpp: QUEST_NONE is GetQuestStatus == NONE, QUESTREWARDED == REWARDED).
--    Beezil: 16956 until he has joined, 16958 "Hey boss" after; "joined" = [FLAG] Beezil's Flag 27563 rewarded (a
--    non-repeatable tracking quest, so QUESTREWARDED reads it), which the Beezil gossip script sets when the option is chosen
--    (npc_epl_beezil); the option shows until then. Options and npc_text carry broadcast ids, whose frFR text comes from the
--    client data (hotfixes_legion broadcast_text 46118, 46119).
--  * Kept from Legion: the quest map point of Boys Will Be Boys 27455 (2281,-5346 in the chapel, VerifiedBuild 22908, a 7.x
--    sniff; MoP moved it to the statue Gidwin: back-port lead); RewardNextQuest 27373 on 27369 / 27372 and 45729's gossip flag
--    (Legion has both already). Onward's wait for both boys (ExclusiveGroup -27369 on 27369 / 27372) is scope B's file.

-- Fiona's greetings.
DELETE FROM `gossip_menu` WHERE `MenuID`=12022 AND `TextID` IN (16848,16945,16946,16947,16948);
INSERT INTO `gossip_menu` (`MenuID`,`TextID`) VALUES (12022,16848),(12022,16945),(12022,16946),(12022,16947),(12022,16948);
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=14 AND `SourceGroup`=12022;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`,`SourceGroup`,`SourceEntry`,`SourceId`,`ElseGroup`,`ConditionTypeOrReference`,`ConditionTarget`,`ConditionValue1`,`ConditionValue2`,`ConditionValue3`,`NegativeCondition`,`ErrorTextId`,`ScriptName`,`Comment`) VALUES
(14,12022,16848,0,0,8,0,27369,0,0,1,0,'','Fiona: "Where are those lunkheads?" while Gidwin is not back'),
(14,12022,16848,0,1,8,0,27372,0,0,1,0,'','Fiona: "Where are those lunkheads?" while Tarenar is not back'),
(14,12022,16945,0,0,8,0,27369,0,0,0,0,'','Fiona: both are back (Gidwin)'),
(14,12022,16945,0,0,8,0,27372,0,0,0,0,'','Fiona: both are back (Tarenar)'),
(14,12022,16945,0,0,14,0,27373,0,0,0,0,'','Fiona: Onward not taken yet'),
(14,12022,16946,0,0,14,0,27373,0,0,1,0,'','Fiona: on the road (Onward taken, complete or rewarded)'),
(14,12022,16946,0,0,8,0,27487,0,0,1,0,'','Fiona: Gidwin has not run off yet (Ix''lar)'),
(14,12022,16946,0,0,8,0,27488,0,0,1,0,'','Fiona: Gidwin has not run off yet (Impatience)'),
(14,12022,16947,0,0,8,0,27487,0,0,0,0,'','Fiona: "Why would he run off like that?!" (Ix''lar handed in)'),
(14,12022,16947,0,0,8,0,27526,0,0,1,0,'','Fiona: "Why would he run off like that?!" until Gidwin is back'),
(14,12022,16947,0,1,8,0,27488,0,0,0,0,'','Fiona: "Why would he run off like that?!" (Impatience handed in)'),
(14,12022,16947,0,1,8,0,27526,0,0,1,0,'','Fiona: "Why would he run off like that?!" until Gidwin is back'),
(14,12022,16948,0,0,8,0,27526,0,0,0,0,'','Fiona: "Good to see you again" once Gidwin is back');

-- Beezil: his menu, the offer to join, his answer, and his two greetings.
UPDATE `creature_template` SET `gossip_menu_id`=12081 WHERE `entry`=46022;
DELETE FROM `npc_text` WHERE `ID`=16957;
INSERT INTO `npc_text` (`ID`,`Probability0`,`BroadcastTextID0`,`VerifiedBuild`) VALUES (16957,1,46118,0);
DELETE FROM `gossip_menu` WHERE `MenuID`=12082 AND `TextID`=16957;
INSERT INTO `gossip_menu` (`MenuID`,`TextID`) VALUES (12082,16957);
DELETE FROM `gossip_menu_option` WHERE `MenuID`=12081 AND `OptionID`=0;
INSERT INTO `gossip_menu_option` (`MenuID`,`OptionID`,`OptionNpc`,`OptionText`,`OptionBroadcastTextID`,`ActionMenuID`,`ActionPoiID`,`BoxCoded`,`BoxMoney`,`BoxText`,`BoxBroadcastTextID`,`VerifiedBuild`) VALUES
(12081,0,0,'You know, if you''re looking for a place to hide out, you''re free to join us in our caravan.',46119,12082,0,0,0,'',0,0);
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId` IN (14,15) AND `SourceGroup`=12081;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`,`SourceGroup`,`SourceEntry`,`SourceId`,`ElseGroup`,`ConditionTypeOrReference`,`ConditionTarget`,`ConditionValue1`,`ConditionValue2`,`ConditionValue3`,`NegativeCondition`,`ErrorTextId`,`ScriptName`,`Comment`) VALUES
(15,12081,0,0,0,8,0,27563,0,0,1,0,'','Beezil: offer a place in the caravan until he has joined'),
(14,12081,16956,0,0,8,0,27563,0,0,1,0,'','Beezil: hiding at Light''s Hope (not joined)'),
(14,12081,16958,0,0,8,0,27563,0,0,0,0,'','Beezil: "Hey boss" (joined)');

-- The freed Gidwin's IMMUNE_TO_PC (both TDBs).
UPDATE `creature_template` SET `unit_flags`=256 WHERE `entry`=45431;   -- Legion 0
