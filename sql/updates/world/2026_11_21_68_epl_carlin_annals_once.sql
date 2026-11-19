-- Eastern Plaguelands, Heroes of Darrowshire (27388): Carlin Redpath offers the Extended Annals of Darrowshire only to a player who
-- does not carry them yet.
--
-- Before (Legion): menu 3864 option 0 needed only the quest taken (conditions 15/3864/0 QUESTTAKEN 27388), and the book 13202 is not
-- unique (ItemSparse MaxCount 0), so every click added another copy. As TDB / mop_world: the option also needs "no Extended Annals
-- in the bags or bank" (CONDITION_ITEM 2, negated). Legion's QUESTTAKEN row stays.
-- Ours: the same two conditions on Carlin's SmartAI row 0 (gossip select -> close, linked add item), because SmartAI's gossip select
-- runs before the core checks the option (NPCHandler.cpp), so a hidden option sent anyway would still add a copy.
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=15 AND `SourceGroup`=3864 AND `SourceEntry`=0 AND `ConditionTypeOrReference`=2 AND `ConditionValue1`=13202;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`,`SourceGroup`,`SourceEntry`,`SourceId`,`ElseGroup`,`ConditionTypeOrReference`,`ConditionTarget`,`ConditionValue1`,`ConditionValue2`,`ConditionValue3`,`NegativeCondition`,`ErrorTextId`,`ScriptName`,`Comment`) VALUES
(15,3864,0,0,0,2,0,13202,1,1,1,0,'','Carlin Redpath - Annals option only without Extended Annals of Darrowshire');

DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=22 AND `SourceGroup`=1 AND `SourceEntry`=11063 AND `SourceId`=0;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`,`SourceGroup`,`SourceEntry`,`SourceId`,`ElseGroup`,`ConditionTypeOrReference`,`ConditionTarget`,`ConditionValue1`,`ConditionValue2`,`ConditionValue3`,`NegativeCondition`,`ErrorTextId`,`ScriptName`,`Comment`) VALUES
(22,1,11063,0,0,9,0,27388,0,0,0,0,'','Carlin Redpath - Annals given only with Heroes of Darrowshire taken'),
(22,1,11063,0,0,2,0,13202,1,1,1,0,'','Carlin Redpath - Annals given only without Extended Annals of Darrowshire');
