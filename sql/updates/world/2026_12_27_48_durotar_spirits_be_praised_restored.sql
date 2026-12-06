-- Durotar: Spirits Be Praised (25189) offered again, by the user's choice (2026-12-06), although Blizzard removed it in 6.2.4.
-- Grandmatron Tekla (39325) gives it as a side quest while Watershed Patrol (25188) is active (PrevQuestID -25188, kept),
-- as in Cataclysm; Watershed Patrol keeps its three 7.3.5 objectives (Tekla is not added back to it). Her escort SmartAI,
-- waypoints and Raggaran's turn-in were kept by 62104f4b and are unchanged. Undoes 62104f4b's starter delete and npcflag change.
DELETE FROM `creature_queststarter` WHERE `id` = 39325 AND `quest` = 25189;
INSERT INTO `creature_queststarter` (`id`, `quest`) VALUES (39325, 25189);
UPDATE `creature_template` SET `npcflag` = `npcflag` | 2 WHERE `entry` = 39325;
