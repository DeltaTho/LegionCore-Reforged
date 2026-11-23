-- The Hidden Clutch: Rhea's Final Note 206504 lies just inside the cave, ends Devastation 27930 and offers it again after an
-- abandon.
--
-- Before this the note had no spawn in Legion (only its gameobject_questender row): Devastation, added by itself when a Gift is
-- handed in from the log, could not be handed in anywhere, and The Egg Lives On 27859 (PrevQuestID 27930) could never be
-- offered: the chain's end was out of reach. After an abandon nothing offered Devastation again (no starter at all in Legion).
-- Now: the note at MoP's spot (just inside the cave, 0.4 yd from 87456 RG: Summon Note's spell_target_position), and it starts
-- Devastation too (a player can take it only after a Gift: 27930 prevQuests = {27858, 27898}).
-- Sourced: the note in the cave and its text (wiki 27930 notes; quest_offer_reward 27930); gameobject_questender (both TDBs).
-- Ours (as MoP 4afe909d): the note as a starter (no starter in either TDB or on Wowhead); the spot and rotation (LoA's spawn,
--   user-tested on MoP; neither TDB has one: the note was out of the sniffers' sight).
-- Ported-From: MoP 5.4.8 4afe909d "DB/Quest: Offer Devastation again at Rhea's Final Note after an abandon"

DELETE FROM `gameobject` WHERE `guid` = 25948161;
INSERT INTO `gameobject` (`guid`, `id`, `map`, `zoneId`, `areaId`, `spawnMask`, `phaseMask`, `PhaseId`, `position_x`, `position_y`, `position_z`, `orientation`, `rotation0`, `rotation1`, `rotation2`, `rotation3`, `spawntimesecs`, `animprogress`, `AiID`, `state`, `isActive`, `personal_size`) VALUES
(25948161, 206504, 0, 3, 5592, 1, 1, '', -6473.92, -2480.95, 306.822, 1.74533, 0, 0, 0.766044, 0.642789, 300, 255, 0, 1, 0, 0);

DELETE FROM `gameobject_queststarter` WHERE `id` = 206504 AND `quest` = 27930;
INSERT INTO `gameobject_queststarter` (`id`, `quest`) VALUES (206504, 27930);
