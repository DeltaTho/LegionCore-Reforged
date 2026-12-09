-- Orgrimmar: Machines of War (26293) and Where Is My Warfleet? (26324) are offered by High Overlord Saurfang 14720.
--
-- world_legion lists only Garrosh 39605 and Vol'jin 86832 as their starters and spawns neither (7.3.5 Grommash Hold
-- has no warchief on the throne), so nobody offered the two quests and the Twilight Highlands mobilization stopped at
-- the board quest 28717. Saurfang (guid 264165, Grommash Hold) already ends 28717 and Weapons of Mass Dysfunction
-- 26294 in world_legion, the quests on either side of these two; their RewardNextQuest (28717 -> 26293,
-- 26294 -> 26324) now chains at him.
-- INFERRED (user ruling U8, 2026-12-08): no 7.3.5 sniff of the starter rows was found. The old starter rows are kept.
-- Idempotent: DELETE + INSERT of exactly the two rows added.
DELETE FROM `creature_queststarter` WHERE `id` = 14720 AND `quest` IN (26293, 26324);
INSERT INTO `creature_queststarter` (`id`,`quest`) VALUES (14720,26293),(14720,26324);
