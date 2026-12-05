-- Northern Barrens / Ashenvale border: Gorat (33294), the dying grunt of Find Gorat! (13618), greets by the quest's state.
-- Legion before: Gorat had no menu (gossip_menu_id 0) and opened on the default greeting; menu 10328 held only his "Come near"
-- text and no creature used it.
-- Now: menu 10328 with his three texts, each by 13618's state (Player::GetGossipTextId keeps the last matching row; the three
-- conditions exclude each other): before the quest "The mortally wounded orc seems to be unconscious." (14337, BT 33434),
-- while it is in the log "Come near, $c. I haven't got much time...." (14336, BT 33433), after the turn-in "<The orc's
-- lifeless body is no longer responsive....>" (14338, BT 33435).
-- Overwrites creature_template 33294 gossip_menu_id 0 -> 10328. Keeps gossip_menu (10328,14336), npc_text 14336-14338 (with
-- their BroadcastText ids), Gorat's spawn 111603 and his quests.
-- Sourced: the three texts (Legion's npc_text rows, BT 33433-33435) and Gorat's death (comment 2013-07-19 "<Gorat expires.>").
-- Ours (as MoP 292f3aa6): the menu id on Gorat (no TDB gives 33294 a menu) and the states each text belongs to.

UPDATE `creature_template` SET `gossip_menu_id`=10328 WHERE `entry`=33294;

DELETE FROM `gossip_menu` WHERE `MenuID`=10328 AND `TextID` IN (14337,14338);
INSERT INTO `gossip_menu` (`MenuID`,`TextID`) VALUES
(10328,14337),
(10328,14338);

DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=14 AND `SourceGroup`=10328 AND `SourceEntry` IN (14336,14337,14338);
INSERT INTO `conditions` (`SourceTypeOrReferenceId`,`SourceGroup`,`SourceEntry`,`SourceId`,`ElseGroup`,`ConditionTypeOrReference`,`ConditionTarget`,`ConditionValue1`,`ConditionValue2`,`ConditionValue3`,`NegativeCondition`,`ErrorTextId`,`ScriptName`,`Comment`) VALUES
(14,10328,14337,0,0,14,0,13618,0,0,0,0,'','Gorat - unconscious before Find Gorat!'),
(14,10328,14336,0,0,9,0,13618,0,0,0,0,'','Gorat - Come near while Find Gorat! is taken'),
(14,10328,14336,0,1,28,0,13618,0,0,0,0,'','Gorat - Come near while Find Gorat! is complete'),
(14,10328,14338,0,0,8,0,13618,0,0,0,0,'','Gorat - lifeless after Find Gorat! is handed in');
