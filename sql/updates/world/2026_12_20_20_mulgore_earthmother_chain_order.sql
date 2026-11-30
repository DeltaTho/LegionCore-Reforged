-- Mulgore: the Earthmother chain in its retail order.
-- Mull Thunderhorn offers Winterhoof Cleansing only after Poison Water is handed in (the totem is made from its paws and talons);
-- Una Wildmane offers Wildmane Totem after Thunderhorn Cleansing, so a player who abandons Rite of Vision after drinking need not
-- walk back to Bloodhoof for the Water of Vision.
-- Sourced: TDB 12.1.0 and 4.4.2 quest_template_addon (24440 PrevQuestID 20440; 24523 PrevQuestID 24456; 20441 NextQuestID 0);
-- Wowhead comment 2011-09-11 [+2] on 20441 ("The follow-up (Wildmane Totem) does NOT require you to finish this"). Ported from MoP
-- (A-01, A-03). (Rite of Wisdom 773 after Rite of Vision, MoP, is scope C's file 2026_12_20_60.) Idempotent.
-- Legion values replaced: 24440 PrevQuestID 0; 24523 PrevQuestID 20441; 20441 NextQuestID 24523 (in Legion a NextQuestID adds the
-- quest to the next quest's OR-ed prerequisites, QuestData.cpp ~1152-1161, so it would keep 20441 as a prerequisite of 24523).
-- Kept: 20441 RewardNextQuest 24523: with it Legion's SatisfyQuestNextChain refuses 20441 while Wildmane Totem is in the log, as
-- the same 2011 comment describes ("This quest will not be available if you have Wildmane Totem in your log").
UPDATE `quest_template_addon` SET `PrevQuestID` = 20440 WHERE `ID` = 24440;
UPDATE `quest_template_addon` SET `PrevQuestID` = 24456 WHERE `ID` = 24523;
UPDATE `quest_template_addon` SET `NextQuestID` = 0 WHERE `ID` = 20441;
