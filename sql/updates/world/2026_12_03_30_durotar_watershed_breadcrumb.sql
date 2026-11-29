-- Durotar: Lost in the Floods (25187) is offered by Thonk without Gail Nozzywig's breadcrumb "Thonk" (25227), and Thonk can no
-- longer be attacked by Alliance players.
-- Legion had 25187 PrevQuestID 25227 and 25227 NextQuestID 25187 (QuestData.cpp:1149-1161 both add 25227 to 25187's prevQuests;
-- Player::SatisfyQuestPreviousQuest needs it rewarded), and 25227 itself needs Gail's Tiragarde chain (PrevQuestID 25178): a player
-- who skipped Gail was never offered the Southfury Watershed. Sourced: both TDBs (25187 PrevQuestID 0; 25227 a breadcrumb for
-- 25187: BreadcrumbForQuestId in 12.1), Wowhead 25227 2010-12-01 replies.
-- No condition is needed in Legion: 25227's RewardNextQuest 25187 already closes the breadcrumb once 25187 is in the log or rewarded
-- (Player::SatisfyQuestNextChain), and keeps 25187 closed while the breadcrumb is in the log until it is handed in to Thonk, who
-- then offers 25187 (Player::SatisfyQuestPrevChain). MoP's conditions (types 14 and 47 QUESTSTATE, which is TERRAIN_SWAP in
-- Legion) are not ported.
-- Thonk 39323: faction 1074 is hostile to the Alliance; both TDBs give him IMMUNE_TO_PC | IMMUNE_TO_NPC (768). Legion had 32768.
-- Overwrites Legion's quest_template_addon 25187 PrevQuestID 25227, 25227 NextQuestID 25187, creature_template 39323 unit_flags.
UPDATE `quest_template_addon` SET `PrevQuestID` = 0 WHERE `ID` = 25187;
UPDATE `quest_template_addon` SET `NextQuestID` = 0 WHERE `ID` = 25227;
UPDATE `creature_template` SET `unit_flags` = `unit_flags` | 768 WHERE `entry` = 39323;
