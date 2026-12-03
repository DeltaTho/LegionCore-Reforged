-- The Lost Isles, 14021 Miner Troubles: Foreman Dampwick's two gossip options (dossier L1 port table rows 161/236, brief
-- B-DAMPWICK). SHIPS WITH the npc_foreman_dampwick C++ change of B-DAMPWICK.
--
-- Legion today (verified): menu 10677 has option 0 "Tell me again about kaja'mith." (BroadcastText 36520) and option 1
-- "Uh, Blotch, I need another miner ..." (36020), both with ActionMenuID 0 and no condition. npc_foreman_dampwick's
-- OnGossipSelect closes the window for every option and spawns a miner only for action 1, but the core passes
-- AsUnderlyingType(OptionNpc) = 0 as the action (Player.cpp:18304): the "another miner" option never does anything, and
-- the kaja'mite option never shows its text.
-- Now (TDB 12.1 menu 10677: "Er, Dampwick, I need another miner...." -> 10712 / npc_text 14869 "What?! You think I'm made
-- out of miners?..."; "Refresh my memory on the whole kaja'mite thing." -> 10823 / npc_text 15007; comment 2011-02-07 [+29]):
-- both options open their reply; the miner option is shown only while 14021 is in the log and incomplete (ours, as MoP
--), or failed (ElseGroup 1: none of QUEST_NONE / QUESTTAKEN / QUEST_COMPLETE / QUESTREWARDED holds = status FAILED,
-- ConditionMgr.cpp; Legion has no failed-state condition): characters whose 14021 Legion's old miner script failed get
-- their miner back (the script sets the quest incomplete again). Legion's option ids are kept (0 = kaja'mite, 1 = miner) so the frFR gossip_menu_option_locale rows stay matched;
-- TDB lists them the other way round (order in the window only).
-- Idempotent: DELETE + INSERT on full keys.

DELETE FROM `gossip_menu_option` WHERE `MenuID` = 10677 AND `OptionID` IN (0, 1);
INSERT INTO `gossip_menu_option` (`MenuID`,`OptionID`,`OptionNpc`,`OptionText`,`OptionBroadcastTextID`,`ActionMenuID`,`ActionPoiID`,`BoxCoded`,`BoxMoney`,`BoxText`,`BoxBroadcastTextID`,`VerifiedBuild`) VALUES
(10677,0,0,'Refresh my memory on the whole kaja''mite thing.',36520,10823,0,0,0,'',0,0),
(10677,1,0,'Er, Dampwick, I need another miner....',36020,10712,0,0,0,'',0,0);
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId` = 15 AND `SourceGroup` = 10677 AND `SourceEntry` = 1;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`,`SourceGroup`,`SourceEntry`,`SourceId`,`ElseGroup`,`ConditionTypeOrReference`,`ConditionTarget`,`ConditionValue1`,`ConditionValue2`,`ConditionValue3`,`NegativeCondition`,`ErrorTextId`,`ScriptName`,`Comment`) VALUES
(15,10677,1,0,0,9,0,14021,0,0,0,0,'','Foreman Dampwick - "I need another miner" while Miner Troubles is in the log, incomplete'),
(15,10677,1,0,1,14,0,14021,0,0,1,0,'','Foreman Dampwick - or Miner Troubles failed: saved (not QUEST_NONE)'),
(15,10677,1,0,1,9,0,14021,0,0,1,0,'','Foreman Dampwick - or Miner Troubles failed: not incomplete'),
(15,10677,1,0,1,28,0,14021,0,0,1,0,'','Foreman Dampwick - or Miner Troubles failed: not complete'),
(15,10677,1,0,1,8,0,14021,0,0,1,0,'','Foreman Dampwick - or Miner Troubles failed: not rewarded');
