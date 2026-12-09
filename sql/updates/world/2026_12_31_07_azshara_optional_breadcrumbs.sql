-- Azshara: Need More Science 14424 and My Favorite Subject 14442 are optional breadcrumbs, like Report to Horzak 14162
-- (2026_12_30_65). Assistant Greely 36077 offers When Science Attacks 14308 and Subject Nine 36500 offers Nine's Plan
-- 14408 to a player who walks up without the breadcrumb.
-- Sourced: 7.3.5 QuestLineXQuest line 500 lists 14308 and 14408 but neither breadcrumb; Wowhead 2010-11-30 (Nine gives
-- 14408 without it); MoP. Both TDBs keep the PrevQuestID links; ruled against them (walk W15 W1).
-- Legion has no BreadcrumbForQuestId; the breadcrumb closes itself through quest_template.RewardNextQuest (14424 -> 14308
-- and 14442 -> 14408, kept): Player::SatisfyQuestNextChain refuses the breadcrumb once its follow-up is taken or done,
-- and SatisfyQuestPrevChain holds the follow-up back only while the breadcrumb is in the log (Player.cpp:20692-20735).
-- What made them compulsory: the follow-up's PrevQuestID and the breadcrumb's NextQuestID, which QuestData.cpp:1149 and
-- 1161 both put into the follow-up's prevQuests.

-- 1. 14424 -> 14308 (B4 draft 2026_12_29_71).
UPDATE `quest_template_addon` SET `PrevQuestID` = 0 WHERE `ID` = 14308 AND `PrevQuestID` = 14424;
UPDATE `quest_template_addon` SET `NextQuestID` = 0 WHERE `ID` = 14424 AND `NextQuestID` = 14308;

-- 2. 14442 -> 14408 (B5 draft 2026_12_29_80 block 1). 14442 is offered after Bad Science! Bad! 14322 (wiki infobox
--    "previous"; Wowhead 2012-02-04), as on MoP; Legion had no prerequisite on it.
UPDATE `quest_template_addon` SET `PrevQuestID` = 14322, `NextQuestID` = 0 WHERE `ID` = 14442;
UPDATE `quest_template_addon` SET `PrevQuestID` = 0 WHERE `ID` = 14408;
