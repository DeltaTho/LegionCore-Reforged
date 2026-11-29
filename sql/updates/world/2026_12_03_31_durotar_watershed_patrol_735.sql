-- Durotar: Watershed Patrol (25188) as in 7.3.5: three people to help (Raggaran, Misha Tor'kren, Zen'Taji), each marked on the map
-- where they stand; Spirits Be Praised (25189, Grandmatron Tekla's escort) is no longer offered.
-- CHANGED in patch 6.2.4: "Spirits Be Praised: Removed", "Watershed Patrol: Grandmatron Tekla requirement removed" (warcraft.wiki.gg
-- patch notes). Corroborated: TDB 12.1 marks 25189 QUEST_FLAGS_UNAVAILABLE (Flags 16386; 4.4.2 had 2) and keeps the Tekla objective
-- only as a stale row (VerifiedBuild 20444, 6.2.2); Legion's own 25189 row was never rescaled for 7.x (QuestLevel 8,
-- QuestMaxScalingLevel 255, where every sibling has -1 / 20). Legion's quest data for this hub is from build 19865 (6.1), before
-- the removal.
-- Removes Legion rows: quest_objectives 256506 (Help Grandmatron Tekla); creature_queststarter 39325/25189. Raggaran stays the
-- ender of 25189 (creature_questender 39326/25189 kept), so a character that already holds it can still hand it in. Tekla's
-- SmartAI escort (smart_scripts 39325 ids 0-14, waypoints 39325) and Raggaran's rows 0 and 2 are left as they are: they only
-- run on accepting or handing in 25189.
DELETE FROM `quest_objectives` WHERE `ID` = 256506 AND `QuestID` = 25188;
DELETE FROM `creature_queststarter` WHERE `id` = 39325 AND `quest` = 25189;
-- Tekla starts and ends no other quest and has no gossip menu or SmartAI npcflag use: drop her QUESTGIVER bit (npcflag 3 -> 1).
UPDATE `creature_template` SET `npcflag` = `npcflag` & ~2 WHERE `entry` = 39325;
-- Map areas (MoP 63d5f734's fault in its 7.x form): Legion's quest_poi_points (VerifiedBuild 22908, 7.1.5) have blob 1 at Raggaran,
-- 2 at Misha, 3 at Zen'Taji, as TDB 12.1, but the quest_poi rows (21154) still put the Tekla objective on blob 1, Raggaran's on 2,
-- Misha's on 3 and Zen'Taji's on 4 (which has no points and is never sent): each area showed the wrong objective and Zen'Taji's
-- none. Blobs 1-3 as TDB 12.1 (Raggaran, Misha, Zen'Taji, ObjectiveIndex 0-2); the turn-in blob 0 gets its point on Thonk's tower
-- (TDB 12.1: 392,-4585; Legion had none, so the turn-in area was never drawn).
-- Overwrites Legion's quest_poi 25188 Idx1 1-3; removes quest_poi 25188 Idx1 4 (Zen'Taji's objective on a blob without points).
UPDATE `quest_poi` SET `ObjectiveIndex` = 0, `QuestObjectiveID` = 256507, `QuestObjectID` = 39332 WHERE `QuestID` = 25188 AND `Idx1` = 1;
UPDATE `quest_poi` SET `ObjectiveIndex` = 1, `QuestObjectiveID` = 256508, `QuestObjectID` = 39333 WHERE `QuestID` = 25188 AND `Idx1` = 2;
UPDATE `quest_poi` SET `ObjectiveIndex` = 2, `QuestObjectiveID` = 256509, `QuestObjectID` = 39334 WHERE `QuestID` = 25188 AND `Idx1` = 3;
DELETE FROM `quest_poi` WHERE `QuestID` = 25188 AND `Idx1` = 4 AND `ObjectiveIndex` = 2;
DELETE FROM `quest_poi_points` WHERE `QuestID` = 25188 AND `Idx1` = 0;
INSERT INTO `quest_poi_points` (`QuestID`, `Idx1`, `Idx2`, `X`, `Y`, `VerifiedBuild`) VALUES (25188, 0, 0, 392, -4585, 0);
