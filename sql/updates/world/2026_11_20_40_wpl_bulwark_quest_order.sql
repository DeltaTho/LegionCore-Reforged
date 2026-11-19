-- Western Plaguelands, the Bulwark: High Executor Derrington offers Lower the Boom only after the Bulwark's three lines, and
-- Strange New Faces only after Lower the Boom.
-- Before: Lower the Boom 26936 and Strange New Faces 26979 had no prerequisite, so Derrington offered both to a Horde player on
-- arrival; Lower the Boom has no objectives (QuestType 0) and is turned in at once, which plagues Felstone Field (2026_11_20_44)
-- before Foes Before Hoes and Who Needs Cauldrons? are done there.
-- Sourced (Wowhead comments, MoP research evidence\quest_26936.md / quest_26979.md): Lower the Boom needs After the Crusade 26930
-- and Who Needs Cauldrons? 26978 (2012), and Foes Before Hoes 26933 (2014); Strange New Faces: "Prerequisites are: Latent
-- Disease, Who Needs Cauldrons?, and Lower the Boom" (2012), its text "Now that Felstone is ours". Neither TDB links them.
-- Ours: the form. 26930, 26933 and 26978 point at 26936 with ExclusiveGroup -26930 (Player::SatisfyQuestPreviousQuest: a
-- negative group needs every member rewarded); 26979 gets PrevQuestID 26936. All five addon rows exist in Legion; only these
-- columns change (Legion had NextQuestID 0 / ExclusiveGroup 0 on 26930, 26933, 26978 and PrevQuestID 0 on 26979; 26930 keeps
-- PrevQuestID 26926, 26933 keeps 26931, 26978 keeps 26934, 26979 keeps NextQuestID 26937).
-- Ported-From: MoP 5.4.8 f4f5a9d1 "DB/Quest: Offer Lower the Boom after the Bulwark's three lines and Strange New Faces after it"
UPDATE `quest_template_addon` SET `NextQuestID`=26936, `ExclusiveGroup`=-26930 WHERE `ID` IN (26930,26933,26978);
UPDATE `quest_template_addon` SET `PrevQuestID`=26936 WHERE `ID`=26979;
