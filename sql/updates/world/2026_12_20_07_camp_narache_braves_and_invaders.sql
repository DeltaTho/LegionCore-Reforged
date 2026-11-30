-- Rite of Strength 14452: the Fledgling Braves and Bristleback Invaders keep fighting, and a brave with no foe shoots at the
-- practice targets. Lands together with the C++ of event brief EB-CN2 (zone_mulgore.cpp, npc_camp_narache_sparring): the
-- ScriptName names that script, which derives from SmartAI so both entries' SmartAI rows keep running.
--
-- Legion: 36942 (112 spawns) and 36943 (127), paired at 0-3 yd as in TDB 12.1, factions 1935/2102 hostile both ways; both SmartAI
-- (36943 = TDB 12.1: Bristleback on respawn, Rend 11977 on the victim 2-4 s then every 25-28 s; 36942 Legion's own ranged-fighter
-- set: Shoot 70092 at range, Cleave 81502, War Stomp 81500). Nothing caps their damage to each other, so a pair fights until
-- one dies and the camp fills with dead braves and invaders between respawns (120/300 s).
-- Sourced: TDB 12.1 creature_template_sparring 36942 85, 36943 85 (NPC damage stops at 85 % health; players' damage does not);
-- TDB 12.1 = TDB 4.4.2 smart_scripts 36942 id 2: out of combat every 4-8 s cast Shoot Gun 70092 at the closest Romo's Half-Size
-- Bunny 37162 within 5 yd (a cosmetic dummy shot, 7.3.5 effect 0 DUMMY on TARGET_UNIT_TARGET_ANY).
-- Kept: Legion's 36942 ids 0-17 and 36943 ids 0-1. Adds 36942 id 18. Overwrites creature_template ScriptName '' on both.
DELETE FROM `smart_scripts` WHERE `entryorguid` = 36942 AND `source_type` = 0 AND `id` = 18;
INSERT INTO `smart_scripts` (`entryorguid`, `source_type`, `id`, `link`, `event_type`, `event_phase_mask`, `event_chance`, `event_flags`,
 `event_param1`, `event_param2`, `event_param3`, `event_param4`, `event_param5`, `action_type`, `action_param1`, `action_param2`, `action_param3`,
 `action_param4`, `action_param5`, `action_param6`, `target_type`, `target_param1`, `target_param2`, `target_param3`, `target_param4`,
 `target_x`, `target_y`, `target_z`, `target_o`, `comment`) VALUES
(36942, 0, 18, 0, 1, 0, 100, 0, 4000, 8000, 4000, 8000, 0, 11, 70092, 0, 0, 0, 0, 0, 19, 37162, 5, 0, 0, 0, 0, 0, 0, 'Fledgling Brave - Out of Combat - Cast Shoot Gun at the closest Romo''s Half-Size Bunny');
UPDATE `creature_template` SET `ScriptName` = 'npc_camp_narache_sparring' WHERE `entry` IN (36942, 36943);
