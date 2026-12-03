-- The Lost Isles, Oomlot (24925 Free the Captives): the captives stay there after Send a Message is handed in.
-- What the player sees: a player who hands in Send a Message 24929 before finishing Free the Captives still finds the
-- Goblin Captives and their Oomlot Shamans in Oomlot, can free them, and is then offered Oomlot Dealt With 24937.
-- Legion today: the 25 Goblin Captives 38643 (npc_goblin_captive: each summons its own Oomlot Shaman 38644 at Reset, the
-- shaman takes the captive's phase mask) are in 4096 only (phase 181, aura 72157 until 24929 is rewarded). After the
-- 24929 reward the player is in 8192 (72676): no captive, no shaman, 24925 cannot be finished and 24937 (needs 24925 and
-- 24929 rewarded) is never offered. Izzy 241569 already stands in 12288 for the hand-in.
-- Ours: 12288 (TDB 12.1 has the captives in 181 only).
UPDATE `creature` SET `phaseMask` = 12288 WHERE `id` = 38643 AND `map` = 648 AND `phaseMask` = 4096;

-- Scaling for the captives' summoned Oomlot Shaman 38644 (kill objective of 24925; no creature_template_scaling row,
-- legion_lint L9): the sniffed row of the wandering Oomlot Shaman 38574 (same name, VerifiedBuild 27602). Ours: the copy;
-- VerifiedBuild 0 marks it.
DELETE FROM `creature_template_scaling` WHERE `Entry` = 38644;
INSERT INTO `creature_template_scaling` (`Entry`, `LevelScalingMin`, `LevelScalingMax`, `LevelScalingDeltaMin`, `LevelScalingDeltaMax`, `LevelScalingDuration`, `VerifiedBuild`) VALUES
(38644, 5, 20, 0, 1, 0, 0);
