-- Badlands: the Lost Vikings' training quests follow The Swift, the Fierce, and the Stout (Alliance), and The Wrath of a
-- Dragonflight (27829 / 27894) is offered only once all three training quests of the faction are handed in, at the last of them.
--
-- Legion (read 2026-11-22): Eric 27828, Baelog 27834 and Olaf 27835 had PrevQuestID 0 (offered without 27827; the Horde three
--   already follow The Bad Dogs 27890), and all six training quests had ExclusiveGroup 0. Each of them names 27829 / 27894 as
--   NextQuestID, so the loader adds all three to its previous quests and Player::SatisfyQuestPreviousQuest accepts ANY ONE of
--   them rewarded (Player.cpp:19985-19990); with Legion's RewardNextQuest 27829 / 27894 (kept) the first companion handed in
--   offered The Wrath at once, with two training quests still open.
-- Sourced: all three are needed (wiki 27829 notes "Upon completing the three previous quests, Rhea speaks telepathically";
--   Wowhead 27829 series lists the three together; Adelorna 2010-12-01 [+30]); the previous quest 27827 (wiki infobox).
--   A negative ExclusiveGroup is "each from all": 27829 / 27894 then need every member rewarded (Player.cpp:19992-20019), and
--   it does not exclude the members from each other (SatisfyQuestExclusiveGroup returns true for groups <= 0).
-- Legion rows overwritten: quest_template_addon 27828 / 27834 / 27835 PrevQuestID 0 -> 27827, ExclusiveGroup 0 -> -27828;
--   27891 / 27892 / 27893 ExclusiveGroup 0 -> -27891 (PrevQuestID already 27890). NextQuestID and RewardNextQuest stay Legion's.

UPDATE `quest_template_addon` SET `PrevQuestID` = 27827, `ExclusiveGroup` = -27828 WHERE `ID` IN (27828, 27834, 27835);
UPDATE `quest_template_addon` SET `PrevQuestID` = 27890, `ExclusiveGroup` = -27891 WHERE `ID` IN (27891, 27892, 27893);
