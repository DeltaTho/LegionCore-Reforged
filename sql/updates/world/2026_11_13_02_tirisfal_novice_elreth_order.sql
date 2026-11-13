-- Deathknell: Novice Elreth comes after the class practice quest, and the class quest can no longer be lost to it
-- Recruitment (26800) had NextQuestID 28651, which in Legion's core (Player::SatisfyQuestPreviousQuest: any rewarded quest that names it
-- as NextQuestID, or is its PrevQuestID, unlocks it) made the class trainers offer Novice Elreth (28651) right after Recruitment. The
-- trainers are also where the class quest starts, and every class quest (24964-24969) has RewardNextQuest 28651:
-- Player::SatisfyQuestNextChain hides a quest once its RewardNextQuest is taken, so a player who took Novice Elreth first never saw the
-- class quest again. The TDBs' PrevQuestID 26801 has the same trap from Scourge on our Perimeter on.
-- With no PrevQuestID, 28651 is unlocked only by the class quests' NextQuestID 28651 (Legion's and both TDBs' rows), so it comes after
-- the class quest, as MoP's rows have it.
-- Overwrites Legion's quest_template_addon 28651 PrevQuestID 24968 -> 0 (Dark Deeds, the warlock quest: one more of the same unlocks).
UPDATE `quest_template_addon` SET `PrevQuestID` = 0 WHERE `ID` = 28651;
-- Overwrites Legion's quest_template_addon 26800 NextQuestID 28651 -> 28653 (Shadow Priest Sarvis, Recruitment's RewardNextQuest, as MoP).
UPDATE `quest_template_addon` SET `NextQuestID` = 28653 WHERE `ID` = 26800;
-- Undead monks: Tiger Palm (31147) is their class quest, but its NextQuestID was 31148, the monk Novice Elreth that no one gives (Ting is
-- no starter of it, and RewardNextQuest is offered only by a starter). 31147 NextQuestID 28651 (MoP) unlocks Novice Elreth after Tiger
-- Palm. 31147 keeps RewardNextQuest 31148, so it is not in 28651's chain and cannot be hidden by it.
-- Overwrites Legion's quest_template_addon 31147 NextQuestID 31148 -> 28651.
UPDATE `quest_template_addon` SET `NextQuestID` = 28651 WHERE `ID` = 31147;
