-- Echo Isles: Young and Vicious opens only after Saving the Young, Mercy for the Lost and Consort of the Sea Witch, and
-- An Ancient Enemy only after No More Mercy and Territorial Fetish (each was open after any one of them).
-- Sourced: ExclusiveGroup -24623 / -24812 in TDB 4.4.2 and 12.1.0; warcraft.wiki.gg "previous" of 24626 and 24814;
-- Wowhead 24626 2011-03-25 ("requires completion of Consort of the Sea Witch").
-- Legion rule (Player::SatisfyQuestPreviousQuest, Player.cpp:20148; prevQuests filled from PrevQuestID and from every
-- NextQuestID pointing at the quest, QuestData.cpp:1141-1162): a rewarded previous quest with ExclusiveGroup >= 0 satisfies
-- at once; with a negative group every member must be rewarded. A negative group adds no "only one of them" restriction
-- (SatisfyQuestExclusiveGroup returns at once for <= 0).
-- Overwrites ExclusiveGroup 0 on the five rows below (Legion had the "any one" fault MoP had). PrevQuestID/NextQuestID kept.
UPDATE `quest_template_addon` SET `ExclusiveGroup` = -24623 WHERE `ID` IN (24623, 24624, 24625);
UPDATE `quest_template_addon` SET `ExclusiveGroup` = -24812 WHERE `ID` IN (24812, 24813);
