-- The Lost Isles (25109 / 25110 / 25122): the mine Greely (38124, guid 242591) no longer vanishes for everyone when one
-- player hands in Kaja'Cola Gives You IDEAS! (25110). Legion's 38124 SmartAI id 6 put 65050 Quest Invisibility on her on
-- ANY player's 25110 reward (39199 id 5 took it off on 25122), so every other player lost the 25109 ender and the 25110 giver.
-- Now she carries 68231 (invisibility type 5) and 73617 Intimidated (TDB 12.1's aura on her); a player detects type 5
-- through 73568 when he enters Sky Falls (4923) or the Gallywix Labor Mine (4924) with 25109 taken, until he rewards 25110;
-- then his own follower Greely (39199) stands in. 73568's RequiredAreasID 2533 (4923/4924/4951) lets the aura exist only
-- there, so the rows are keyed on those subareas, as MoP's (UpdateAreaDependentAuras casts subarea rows on area entry;
-- a zone-keyed row is cast only on a zone update and fails outside the group).
-- The guid addon keeps the template addon's bytes1 65536 / bytes2 1 (a guid row replaces the template addon whole).
DELETE FROM `smart_scripts` WHERE `entryorguid` = 38124 AND `source_type` = 0 AND `id` = 6;
DELETE FROM `smart_scripts` WHERE `entryorguid` = 39199 AND `source_type` = 0 AND `id` = 5;
DELETE FROM `creature_addon` WHERE `guid` = 242591;
INSERT INTO `creature_addon` (`guid`,`path_id`,`mount`,`bytes1`,`bytes2`,`emote`,`auras`) VALUES
(242591,0,0,65536,1,0,'68231 73617');
-- quest_start_status 74 = COMPLETE | INCOMPLETE | REWARDED; quest_end_status 11 = NONE | COMPLETE | INCOMPLETE.
DELETE FROM `spell_area` WHERE `spell` = 73568 AND `area` IN (4720, 4923, 4924);
INSERT INTO `spell_area` (`spell`,`area`,`quest_start`,`quest_end`,`aura_spell`,`racemask`,`classmask`,`active_event`,`gender`,`autocast`,`quest_start_status`,`quest_end_status`) VALUES
(73568,4923,25109,25110,0,0,0,0,2,1,74,11),
(73568,4924,25109,25110,0,0,0,0,2,1,74,11);
