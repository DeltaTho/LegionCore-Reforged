-- Durotar, Sen'jin Village: Breaking the Chain (25167) is offered to every Horde player at Master Gadrin; Sen'jin Village (25073,
-- Vol'jin) is a breadcrumb to it; the orc and troll hand-overs no longer exclude each other.
-- Legion before: 25073 and 25133 both NextQuestID 25167 + ExclusiveGroup 25073 (QuestData.cpp:1153-1166 puts both into 25167's
-- prevQuests; SatisfyQuestPreviousQuest needs one rewarded), so a Horde player who reached Sen'jin any other way never got 25167
-- nor 25168/25169/25171/Razor Hill; the positive group made 25073 untakeable after 25133.
-- Sourced: both TDBs give 25167 no prerequisite, 25073 BreadcrumbForQuestId 25167, 25073/25133 no NextQuestID or group
-- (Wowhead 25073 2014-08-26 [+7]). Legion has no BreadcrumbForQuestId column: the breadcrumb is Legion's RewardNextQuest chain
-- (Player::SatisfyQuestNextChain: 25073 closes once 25167 is taken or rewarded; SatisfyQuestPrevChain: 25167 is not offered while
-- 25073 is in the log - the same two rules as MoP's BreadcrumbForQuestId, 2026_11_28_01). Side effect (ours): Gadrin offers 25167
-- on the spot when 25073 is handed in (same giver), as TDB 1210 does for 25133 (RewardNextQuest 25167).
-- 25133 gets that TDB 12.1 RewardNextQuest 25167 too: the orc hand-over pops Breaking the Chain at Gadrin, and Zureetha's
-- auto-given 25133 is closed once 25167 is taken (SatisfyQuestNextChain); 25167 waits while either breadcrumb is in the log.
-- 25133 is scope A's quest; the two rows must change together (clearing one leaves 25167 requiring the other).
UPDATE `quest_template_addon` SET `NextQuestID` = 0, `ExclusiveGroup` = 0 WHERE `ID` IN (25073, 25133);
UPDATE `quest_template` SET `RewardNextQuest` = 25167 WHERE `ID` IN (25073, 25133);
