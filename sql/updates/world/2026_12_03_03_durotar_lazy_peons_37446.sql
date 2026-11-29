-- Durotar, Lazy Peons: Foreman Thazz'ril offers Lazy Peons 37446, the quest 7.x retail offered, instead of the retired 25134.
-- Needs the npc_lazy_peon rework (event brief A-EB1) to credit 37446: today's script credits 25134 only. Drop this file if
-- the script change does not ship.
--
-- 7.3.5 evidence for 37446 (CHANGED, 6.x-7.x):
-- - 7.3.5 QuestV2 gives 37446 the completion bit of 25134 (UniqueBitFlag 11754): one replaces the other.
-- - Legion's own sniffed rows: quest_request_items 37446 VerifiedBuild 21267 (6.2) and quest_poi 37446 Idx1 2 (the turn-in
--   point) VerifiedBuild 26124 (7.3.x); every live Valley quest has that 26124 turn-in row, 25134 does not.
-- - TrinityCore moved npc_lazy_peon to 37446 on 2017-06-23 (8fb42e5ce2, the 7.2.5 era) and verified 37446 with 7.3.5.26365
--   (c22adddb96); TDB 12.1 starts and ends 37446 at 11378, marks 25134 deprecated (Flags 0x4000) and gives it no starter.
-- The prerequisite: Invaders in Our Home (25172) as the wiki questbox ("previous = Invaders in Our Home") and TDB 12.1
-- (37446 PrevQuestID 25172); Legion's 25134 had Cutting Teeth 25126. TDB 12.1's ExclusiveGroup -25131 / NextQuestID 25132
-- (Burning Blade Medallion needs Lazy Peons) is not taken: no 4.x-7.x source shows it (MoP plan R6, unknown U-1), and a wrong
-- gate would hold back the hand-over to Sen'jin.
-- 25134 keeps its ender, so a character who has it in the log can still hand it in; it loses its starter.
DELETE FROM `creature_queststarter` WHERE `id` = 11378 AND `quest` IN (25134, 37446);
INSERT INTO `creature_queststarter` (`id`, `quest`) VALUES (11378, 37446);
DELETE FROM `creature_questender` WHERE `id` = 11378 AND `quest` = 37446;
INSERT INTO `creature_questender` (`id`, `quest`) VALUES (11378, 37446);
UPDATE `quest_template_addon` SET `PrevQuestID` = 25172 WHERE `ID` = 37446;

-- Legion's sniffed completion text for 37446 is empty (enUS) and its frFR copy is in English: the texts of 25134 (same
-- quest; TDB 12.1 has the same enUS text for 37446).
UPDATE `quest_offer_reward` SET `RewardText` = 'Good, good.  Maybe they''ll think twice before slacking next time!  Thanks for the help!' WHERE `ID` = 37446;
UPDATE `quest_offer_reward_locale` AS `l` JOIN `quest_offer_reward_locale` AS `s` ON `s`.`ID` = 25134 AND `s`.`Locale` = `l`.`Locale`
SET `l`.`OfferRewardText` = `s`.`OfferRewardText` WHERE `l`.`ID` = 37446 AND `l`.`Locale` = 'frFR';

-- Legion reads the shared QuestV2 completion bit only in a condition type, not in the quest prerequisites: a character who has
-- 25134 in the log or handed it in would be offered 37446 too. Source 19 (QUEST_ACCEPT) on 37446, all three must hold (one
-- ElseGroup): 25134 not taken (QUESTTAKEN 9 is incomplete-only in Legion), not complete (QUEST_COMPLETE 28), not rewarded
-- (QUESTREWARDED 8). Ours.
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId` = 19 AND `SourceEntry` = 37446;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`, `SourceGroup`, `SourceEntry`, `SourceId`, `ElseGroup`, `ConditionTypeOrReference`, `ConditionTarget`, `ConditionValue1`, `ConditionValue2`, `ConditionValue3`, `NegativeCondition`, `ErrorTextId`, `ScriptName`, `Comment`) VALUES
(19, 0, 37446, 0, 0, 9, 0, 25134, 0, 0, 1, 0, '', 'Lazy Peons 37446 - not while the old Lazy Peons 25134 is in the log'),
(19, 0, 37446, 0, 0, 28, 0, 25134, 0, 0, 1, 0, '', 'Lazy Peons 37446 - not while the old Lazy Peons 25134 is complete'),
(19, 0, 37446, 0, 0, 8, 0, 25134, 0, 0, 1, 0, '', 'Lazy Peons 37446 - not after the old Lazy Peons 25134 was rewarded');
