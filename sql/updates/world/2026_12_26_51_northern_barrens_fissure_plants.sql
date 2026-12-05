-- Northern Barrens, The Stagnant Oasis (877): planting the seeds at the Bubbling Fissure makes five Fissure Plants grow
-- round it for two minutes; each can be picked for a Fissure Plant (5066).
--
-- Sourced: Wowhead 877 comment 2011-04-10 [+8] ("Right click the bushes that appear around it ... You will receive item
-- 5066 for each bush collected"), older comments 2005-2008 and 2019 the same; Fissure Plant 3743 (type 3, loot 2603 =
-- 5066 at 99.5%) and the fissure's goober event 525 (gameobject_template 3737 Data2), which nothing handled in Legion;
-- the five plant spots are the vanilla spawns MoP keeps round the fissure (Legion's fissure 3737 guid 32492 stands at the
-- same spot, -1275.5,-3012.4,71.24). Neither TDB spawns 3743 at the oasis.
-- Ours: the 120 s the plants stay, and SmartAI on the fissure in place of MoP's event_scripts (event_scripts.datalong is a
-- mediumint: it cannot hold this port's gameobject guids, so the plants are summoned, not respawned spawns).
-- The quest credit is the fissure's own (goober quest 877 -> KillCreditGO) and is untouched.

UPDATE `gameobject_template` SET `AIName` = 'SmartGameObjectAI' WHERE `entry` = 3737 AND `ScriptName` = '';

DELETE FROM `smart_scripts` WHERE `entryorguid` = 3737 AND `source_type` = 1 AND `id` BETWEEN 0 AND 4;
INSERT INTO `smart_scripts` (`entryorguid`, `source_type`, `id`, `link`, `Difficulties`, `event_type`, `event_phase_mask`, `event_chance`, `event_flags`, `event_param1`, `event_param2`, `event_param3`, `event_param4`, `event_param5`, `action_type`, `action_param1`, `action_param2`, `action_param3`, `action_param4`, `action_param5`, `action_param6`, `target_type`, `target_param1`, `target_param2`, `target_param3`, `target_param4`, `target_x`, `target_y`, `target_z`, `target_o`, `comment`) VALUES
(3737, 1, 0, 0, '', 71, 0, 100, 0, 525, 0, 0, 0, 0, 50, 3743, 120, 0, 0, 0, 0, 8, 0, 0, 0, 0, -1278.97, -3008.10, 72.0716, 0.86185, 'Bubbling Fissure - On Event 525 (seeds planted) - Summon Fissure Plant for 120 s'),
(3737, 1, 1, 0, '', 71, 0, 100, 0, 525, 0, 0, 0, 0, 50, 3743, 120, 0, 0, 0, 0, 8, 0, 0, 0, 0, -1274.86, -3016.20, 72.6146, 1.63939, 'Bubbling Fissure - On Event 525 (seeds planted) - Summon Fissure Plant for 120 s'),
(3737, 1, 2, 0, '', 71, 0, 100, 0, 525, 0, 0, 0, 0, 50, 3743, 120, 0, 0, 0, 0, 8, 0, 0, 0, 0, -1277.91, -3016.50, 72.6990, 0.889334, 'Bubbling Fissure - On Event 525 (seeds planted) - Summon Fissure Plant for 120 s'),
(3737, 1, 3, 0, '', 71, 0, 100, 0, 525, 0, 0, 0, 0, 50, 3743, 120, 0, 0, 0, 0, 8, 0, 0, 0, 0, -1279.63, -3014.32, 71.7535, 0.539832, 'Bubbling Fissure - On Event 525 (seeds planted) - Summon Fissure Plant for 120 s'),
(3737, 1, 4, 0, '', 71, 0, 100, 0, 525, 0, 0, 0, 0, 50, 3743, 120, 0, 0, 0, 0, 8, 0, 0, 0, 0, -1275.40, -3006.46, 72.5618, 1.29382, 'Bubbling Fissure - On Event 525 (seeds planted) - Summon Fissure Plant for 120 s');
