-- Mulgore: Rite of Wisdom (773, Lorekeeper Raintotem -> Ancestral Spirit) is offered after Rite of Vision (20441, ends with Una Wildmane).
-- Before: 773 PrevQuestID was 772 (the vanilla Rite of Vision), which nobody can start (no creature, gameobject or item starts it: Water of the
-- Seers 4823 only gives it as StartItem on accept), and 772 NextQuestID 773 made 772 a second previous quest. A player could never be rewarded
-- 772, so Raintotem never offered 773 (Player::SatisfyQuestPreviousQuest, Legion's QuestData.cpp adds both PrevQuestID and the NextQuestID
-- of the other quest to prevQuests, and needs one of them rewarded).
-- Sourced: TDB 12.1 and TDB 4.4.2 quest_template_addon 773 PrevQuestID 20441, NextQuestID 0; 772 NextQuestID 0 (RewardNextQuest 773 stays on
-- 772 in both: it only fires when 772 is turned in). 773.NextQuestID 775 is cleared as in both (775 keeps PrevQuestID 773, no starter, Cairne has no spawn).
-- Guarded by the old value, so it applies once and never overwrites a later change.
UPDATE `quest_template_addon` SET `PrevQuestID` = 20441, `NextQuestID` = 0 WHERE `ID` = 773 AND `PrevQuestID` = 772;
UPDATE `quest_template_addon` SET `NextQuestID` = 0 WHERE `ID` = 772 AND `NextQuestID` = 773;
