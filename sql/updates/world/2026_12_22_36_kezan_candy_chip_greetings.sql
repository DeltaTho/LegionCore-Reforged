-- Kezan: Candy Cane and Chip Endale greet the player by who is whose partner. Candy is the male goblin's girlfriend, Chip the
-- female's boyfriend (the 26712/14109/14113 and 26711/14110/14153 chains). Your partner greets you warmly, says "we need to
-- talk, but later" between The Uninvited Guest (14116) and 447 (14125), and turns cold once 447 is done; the other goblin's
-- partner is cold to you throughout.
--
-- Legion: Candy's menu 10611 has only her warm text 14681 and Chip's menu 10612 only his cold text 14694 ("Beat it, pal..."):
-- one sniffing character saw both at once, which fits a male player (his girlfriend warm, the other's boyfriend cold). That
-- base stays for a male; a female had the wrong text from both, and nobody had the 14120 lines.
-- Sourced: TDB 4.4.2 / 12.1.0 gossip_menu 10611 -> 14681, 14693 and 10612 -> 14683, 14694 (unconditioned, both genders
-- merged); wiki A Bazillion Macaroons?! (Candy: "Heya, hon. Um... we need to talk, but later. Okay?"); BroadcastText 49364
-- (Candy), 49365 (Chip), addressed to the partner.
-- Inferred: warm/cold by gender, from Legion's single-text sniff. Ours (as MoP): the 14116..447 window and the
-- partner's switch to cold after 447. GetGossipTextId keeps the last text whose conditions pass, loaded in TextID order:
-- warm < cold < talk, and the gender rows keep each case to one passing set.
-- Legion today shows Candy (35053) and Chip (35054) in phase masks 1/2/4 only (before 14116); the later chapters are KP's.
-- npc_text 14699261/14699262 are new.
DELETE FROM `npc_text` WHERE `ID` IN (14699261, 14699262);
INSERT INTO `npc_text` (`ID`, `Probability0`, `BroadcastTextID0`) VALUES (14699261, 1, 49364), (14699262, 1, 49365);
DELETE FROM `gossip_menu` WHERE (`MenuID` = 10611 AND `TextID` IN (14693, 14699261)) OR (`MenuID` = 10612 AND `TextID` IN (14683, 14699262));
INSERT INTO `gossip_menu` (`MenuID`, `TextID`) VALUES (10611, 14693), (10611, 14699261), (10612, 14683), (10612, 14699262);
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId` = 14 AND ((`SourceGroup` = 10611 AND `SourceEntry` IN (14681, 14693, 14699261)) OR (`SourceGroup` = 10612 AND `SourceEntry` IN (14683, 14694, 14699262)));
INSERT INTO `conditions` (`SourceTypeOrReferenceId`, `SourceGroup`, `SourceEntry`, `SourceId`, `ElseGroup`, `ConditionTypeOrReference`, `ConditionTarget`, `ConditionValue1`, `ConditionValue2`, `ConditionValue3`, `NegativeCondition`, `ErrorTextId`, `ScriptName`, `Comment`) VALUES
-- warm: the partner (Candy -> male 0, Chip -> female 1)
(14, 10611, 14681, 0, 0, 20, 0, 0, 0, 0, 0, 0, '', 'Candy Cane: warm greeting to her boyfriend (male player)'),
(14, 10612, 14683, 0, 0, 20, 0, 1, 0, 0, 0, 0, '', 'Chip Endale: warm greeting to his girlfriend (female player)'),
-- cold: not the partner, or 447 complete (28) / rewarded (8)
(14, 10611, 14693, 0, 0, 20, 0, 1, 0, 0, 0, 0, '', 'Candy Cane: cold greeting to a female player'),
(14, 10611, 14693, 0, 1, 28, 0, 14125, 0, 0, 0, 0, '', 'Candy Cane: cold greeting once 447 is complete'),
(14, 10611, 14693, 0, 2, 8, 0, 14125, 0, 0, 0, 0, '', 'Candy Cane: cold greeting once 447 is rewarded'),
(14, 10612, 14694, 0, 0, 20, 0, 0, 0, 0, 0, 0, '', 'Chip Endale: cold greeting to a male player'),
(14, 10612, 14694, 0, 1, 28, 0, 14125, 0, 0, 0, 0, '', 'Chip Endale: cold greeting once 447 is complete'),
(14, 10612, 14694, 0, 2, 8, 0, 14125, 0, 0, 0, 0, '', 'Chip Endale: cold greeting once 447 is rewarded'),
-- we need to talk: the partner, 14116 rewarded, 447 neither complete nor rewarded
(14, 10611, 14699261, 0, 0, 20, 0, 0, 0, 0, 0, 0, '', 'Candy Cane: we need to talk - to her boyfriend'),
(14, 10611, 14699261, 0, 0, 8, 0, 14116, 0, 0, 0, 0, '', 'Candy Cane: we need to talk - after The Uninvited Guest'),
(14, 10611, 14699261, 0, 0, 28, 0, 14125, 0, 0, 1, 0, '', 'Candy Cane: we need to talk - 447 not complete'),
(14, 10611, 14699261, 0, 0, 8, 0, 14125, 0, 0, 1, 0, '', 'Candy Cane: we need to talk - 447 not rewarded'),
(14, 10612, 14699262, 0, 0, 20, 0, 1, 0, 0, 0, 0, '', 'Chip Endale: we need to talk - to his girlfriend'),
(14, 10612, 14699262, 0, 0, 8, 0, 14116, 0, 0, 0, 0, '', 'Chip Endale: we need to talk - after The Uninvited Guest'),
(14, 10612, 14699262, 0, 0, 28, 0, 14125, 0, 0, 1, 0, '', 'Chip Endale: we need to talk - 447 not complete'),
(14, 10612, 14699262, 0, 0, 8, 0, 14125, 0, 0, 1, 0, '', 'Chip Endale: we need to talk - 447 not rewarded');
