-- Durotar: Gail Nozzywig offers Shipwreck Searching (25178) only once From Bad to Worse (25173) is handed in as well as
-- Exploiting the Situation (25176).
-- Sourced: comment 2011-05-24 on 25178 ("you need to complete From Bad to Worse and Exploiting the Situation"); both TDBs
-- link 25173 and 25176 to 25178 with ExclusiveGroup -25173. Ours (as on MoP 7667cc8d): the mechanism. The TDB links are not
-- copied: in Legion a negative group on 25173 would make Storming the Beaches (25177) and Loss Reduction (25179), whose
-- PrevQuestID is 25173, need 25176 too (Player::SatisfyQuestPreviousQuest, each-from-all group), and Gar'Thok's
-- RewardNextQuest 25177 would fail at the 25173 turn-in.
-- A quest-accept condition (source 19) is read by CanTakeQuest (SatisfyQuestConditions: gossip list, accept, share,
-- RewardNextQuest from 25176) and by GetQuestDialogStatus for the quests an NPC starts, so Gail shows no "!" for 25178
-- until both are done. Legion's ender loop checks only QUEST_SHOW_MARK conditions, so her "?" for a 25178 already in the
-- log stays: MoP's second row (ElseGroup 1, MoP type 47 QUESTSTATE, which is TERRAIN_SWAP in Legion) is not needed.
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId` = 19 AND `SourceGroup` = 0 AND `SourceEntry` = 25178 AND `SourceId` = 0
  AND `ElseGroup` = 0 AND `ConditionTypeOrReference` = 8 AND `ConditionValue1` = 25173;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`, `SourceGroup`, `SourceEntry`, `SourceId`, `ElseGroup`, `ConditionTypeOrReference`, `ConditionTarget`, `ConditionValue1`, `ConditionValue2`, `ConditionValue3`, `NegativeCondition`, `ErrorTextId`, `ScriptName`, `Comment`) VALUES
(19, 0, 25178, 0, 0, 8, 0, 25173, 0, 0, 0, 0, '', 'Shipwreck Searching - needs From Bad to Worse rewarded too');
