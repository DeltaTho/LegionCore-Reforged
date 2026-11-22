-- Burning Steppes: the Morgan's Vigil / Flame Crest quests come in their order, from the camp quests to the Assault.
--
-- What was wrong in Legion: none of these quests had a prerequisite (quest_template_addon PrevQuestID/NextQuestID/
-- ExclusiveGroup all 0): Blackened Ashes, Latent Demons of the Land and A Heap of Delicious Worg were offered before Morgan's
-- Vigil / Flame Crest was handed in, the Blood Tour group with them, the three deliveries at any time, and Assault on
-- Dreadmaul Rock before any of them. Placing the Pawns and Locked and Loaded had no gate at all (and no starter: they are
-- radioed in by the zone script, which relies on these gates through Player::CanTakeQuest).
--
-- What the player sees now (both factions):
--   Morgan's Vigil 28310 / Flame Crest 28442 rewarded -> 28311-28313 / 28443-28445;
--   all three rewarded -> Blood Tour 28314 / 28446, Draconic Vanguard 28315 / 28447, A Deal With a Dragon 28316 / 28448;
--   all three rewarded -> Placing the Pawns 28326 / 28449 (radio, C++);
--   Placing the Pawns rewarded -> the three deliveries 28317-28319 / 28450-28452;
--   all three rewarded -> Locked and Loaded 28327 / 28453 (radio, C++);
--   Locked and Loaded rewarded -> Assault on Dreadmaul Rock 28320 / 28454.
--
-- Sourced: wiki "previous=" on every quest page (MoP research burning-steppes evidence/wiki); wiki 28326 / 28449 / 28327 /
--   28453 "start=Automatic" after all three of the set before. TDB 4.4.2 and 12.1 carry no prerequisites for any of these.
-- Ours: the encoding, as TrinityCore reads it and Legion's Player::SatisfyQuestPreviousQuest does (verified, Player.cpp
--   ~19972): NextQuestID + a negative ExclusiveGroup = every member of the group rewarded; a positive PrevQuestID that is a
--   member of a negative group needs the whole group.
-- Ported-From: MoP 5.4.8 c5bc89cb (and the delivery / Placing the Pawns / Locked and Loaded gates mop_world already had).
--
-- Legion rows overwritten: quest_template_addon PrevQuestID / NextQuestID / ExclusiveGroup of the 22 quests below, all 0
--   today (28320 / 28454 keep NextQuestID 28321 / 28455). No row is deleted.
-- Idempotent: absolute UPDATEs (every quest has an addon row in Legion).

-- the camp quests after Morgan's Vigil / Flame Crest; together they open Blood Tour
UPDATE `quest_template_addon` SET `PrevQuestID` = 28310, `NextQuestID` = 28314, `ExclusiveGroup` = -28311 WHERE `ID` IN (28311, 28312, 28313);
UPDATE `quest_template_addon` SET `PrevQuestID` = 28442, `NextQuestID` = 28446, `ExclusiveGroup` = -28443 WHERE `ID` IN (28443, 28444, 28445);

-- the Blood Tour group after all three camp quests; together they open Placing the Pawns
UPDATE `quest_template_addon` SET `PrevQuestID` = 0,     `NextQuestID` = 28326, `ExclusiveGroup` = -28314 WHERE `ID` = 28314;
UPDATE `quest_template_addon` SET `PrevQuestID` = 28311, `NextQuestID` = 28326, `ExclusiveGroup` = -28314 WHERE `ID` IN (28315, 28316);
UPDATE `quest_template_addon` SET `PrevQuestID` = 0,     `NextQuestID` = 28449, `ExclusiveGroup` = -28446 WHERE `ID` = 28446;
UPDATE `quest_template_addon` SET `PrevQuestID` = 28443, `NextQuestID` = 28449, `ExclusiveGroup` = -28446 WHERE `ID` IN (28447, 28448);

-- the deliveries after Placing the Pawns; together they open Locked and Loaded
UPDATE `quest_template_addon` SET `PrevQuestID` = 28326, `NextQuestID` = 28327, `ExclusiveGroup` = -28317 WHERE `ID` IN (28317, 28318, 28319);
UPDATE `quest_template_addon` SET `PrevQuestID` = 28449, `NextQuestID` = 28453, `ExclusiveGroup` = -28450 WHERE `ID` IN (28450, 28451, 28452);

-- the Assault after Locked and Loaded (quest 28320 / 28454 itself is scope E's; only its prerequisite is set here)
UPDATE `quest_template_addon` SET `PrevQuestID` = 28327 WHERE `ID` = 28320;
UPDATE `quest_template_addon` SET `PrevQuestID` = 28453 WHERE `ID` = 28454;

-- Placing the Pawns and Locked and Loaded arrive by radio (zone PlayerScript, event brief D-E1). Should the radio be missed
-- (log full at the hand-in, the quest abandoned), Troteman / Eitrigg also offer them once the set before is done: ours, as
-- mop_world keeps them (TDB: no NPC starter, PortraitGiver 33272 / 36191). Legion had no starter at all: both quests were
-- unobtainable. No Legion row removed.
DELETE FROM `creature_queststarter` WHERE (`id`, `quest`) IN ((48307, 28326), (48307, 28327), (48569, 28449), (48569, 28453));
INSERT INTO `creature_queststarter` (`id`, `quest`) VALUES
(48307, 28326), (48307, 28327), (48569, 28449), (48569, 28453);
