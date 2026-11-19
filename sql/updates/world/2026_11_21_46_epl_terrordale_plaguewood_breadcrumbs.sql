-- Eastern Plaguelands: Argent Apothecary Judkins offers Counter-Plague Research (27531) and Augustus offers A Fate Worse
-- Than Butchery (27533) to anyone who walks up; The Plaguewood Tower (27532) and Just a Little Touched (27535) are their
-- breadcrumbs.
-- Sourced: Wowhead comments 2012-02-25 [+8], 2012-08-04 (27532), 2011-03-03 [+11] (27535); MoP ruling R4, user question 8
--   ("Built: yes"). Both TDBs list the breadcrumbs as prerequisites instead (and so did Legion).
-- Legion needs no condition rows for "not offered once the target is taken or done": SatisfyQuestNextChain (Player.cpp:20225)
--   refuses a quest whose RewardNextQuest (27532 -> 27531, 27535 -> 27533) is taken or rewarded, and RewardNextQuest still
--   offers the target at the breadcrumb's turn-in. (MoP's rows used QUESTSTATE 47, which is TERRAIN_SWAP in Legion.)
-- Overwrites: quest_template_addon PrevQuestID 27532 -> 0 on 27531, 27535 -> 0 on 27533; NextQuestID 27531 -> 0 on 27532,
--   27533 -> 0 on 27535 (a positive NextQuestID is a required previous quest of its target, QuestData.cpp:1134-1143).
UPDATE `quest_template_addon` SET `PrevQuestID`=0 WHERE `ID` IN (27531,27533);
UPDATE `quest_template_addon` SET `NextQuestID`=0 WHERE `ID` IN (27532,27535);
