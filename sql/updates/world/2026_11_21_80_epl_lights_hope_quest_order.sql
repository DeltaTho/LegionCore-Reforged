-- Eastern Plaguelands, Light's Hope Chapel: three quests are offered in their place in the story, not at once.
--  * Argent Call: Northdale 27466 (Tarenar Sunstrike 45729): no prerequisite, so it was offered before the Trial of the Crypt.
--    Sourced: the wiki's previous quest is Argent Call: The Noxious Glade 27465; Wowhead comments 2011-01-15, 2012-01-19 and
--    2013-12-09 ("must complete Argent Call: The Noxious Glade to get this quest"; "once I turned in these two, Tarenar
--    immediately offered Argent Call: Northdale"). Buried Blades is not required: nothing in Legion, mop or either TDB links them.
--  * An Opportune Alliance 27457 (Rimblat Earthshatter 16134): offered as soon as Gathering Some Grub(s) 27456 was handed in.
--    Sourced: comments 2011-03-28 with its reply and 2012-01-19 ("completing 27465 made it available again"; "I had to turn in
--    [27465]: the next quests were An Opportune Alliance and Argent Call: Northdale"). PrevQuestID 27456 stays; the quest-accept
--    condition adds 27465 rewarded.
--  * Buried Blades 27467 (Master Craftsman Omarion 16365): no prerequisite, while comments place it after the Trial ("becomes
--    available after you complete The Trial of the Crypt", 2010-11-24; "you have to do a lot of the Fiona's Caravan quests to
--    unlock this one", 2010-12-03, 2012-07-16) and see it offered alongside 27465 (2011-03-28).
--    Ours: PrevQuestID 27464 (the latest point the comments allow; no data source holds the gate).
-- Legion rows overwritten: quest_template_addon 27466 and 27467 PrevQuestID 0 -> 27465 / 27464 (the rest of each row stays).
-- Ported-from: MoP 5.4.8 654af90d.
UPDATE `quest_template_addon` SET `PrevQuestID`=27465 WHERE `ID`=27466;
UPDATE `quest_template_addon` SET `PrevQuestID`=27464 WHERE `ID`=27467;

DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=19 AND `SourceGroup`=0 AND `SourceEntry`=27457 AND `ConditionTypeOrReference`=8 AND `ConditionValue1`=27465;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`,`SourceGroup`,`SourceEntry`,`SourceId`,`ElseGroup`,`ConditionTypeOrReference`,`ConditionTarget`,`ConditionValue1`,`ConditionValue2`,`ConditionValue3`,`NegativeCondition`,`ErrorTextId`,`ScriptName`,`Comment`) VALUES
(19,0,27457,0,0,8,0,27465,0,0,0,0,'','An Opportune Alliance is offered once Argent Call: The Noxious Glade is rewarded');
