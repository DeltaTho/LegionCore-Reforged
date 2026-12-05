-- Northern Barrens: giraffes and Savannah Patriarchs speed up when attacked; the Venture Co. foreman, patrollers and mutated
-- drones at their tower (quest 2478, around 1230,-2925) strike and web.
-- These five entries had no SmartAI rows, no AIName and an empty creature_template_spell list (legion_lint L19), so they
-- only meleed. Rows as MoP's 6d8f6c15 (LoA PR 15 abilities) and AzerothCore's identical rows (WotLK); TDB 12.1 has none.
-- 7.3.5 spells (spell_diff, area 17): Speed 17498 = +5% run speed on self (aura 129, 5.4.8 aura 31, same effect), Strike
-- 12057 = weapon damage +8 at the enemy, Web 745 = root + trigger 11920 at the enemy; none is missing or area-limited.
--   3241 Savannah Patriarch (6) and 3248 Barrens Giraffe (53): on aggro cast Speed on self.
--   7288 Grand Foreman Puzik Gallywix (1): Strike at the victim, first after 2.4-2.8 s, then every 12.4-12.8 s.
--   7308 Venture Co. Patroller (2): on aggro Web at the attacker.
--   7310 Mutated Venture Co. Drone (2): Strike at the victim, first after 2.5-3 s, then every 13-14 s.
-- All spawns are zone 17; no guid SmartAI on any of them. Removes no Legion row (none existed).
-- Not added: Deviate Coiler Hatchling 20797 (MoP's 24844 is not in 7.3.5; Legion's list already casts Hunter's Rush 223971).
DELETE FROM `smart_scripts` WHERE `entryorguid` IN (3241, 3248, 7288, 7308, 7310) AND `source_type` = 0 AND `id` = 0;
INSERT INTO `smart_scripts` (`entryorguid`, `source_type`, `id`, `link`, `Difficulties`, `event_type`, `event_phase_mask`, `event_chance`, `event_flags`, `event_param1`, `event_param2`, `event_param3`, `event_param4`, `event_param5`, `action_type`, `action_param1`, `action_param2`, `action_param3`, `action_param4`, `action_param5`, `action_param6`, `target_type`, `target_param1`, `target_param2`, `target_param3`, `target_param4`, `target_x`, `target_y`, `target_z`, `target_o`, `comment`) VALUES
(3241, 0, 0, 0, '', 4, 0, 100, 0, 0, 0, 0, 0, 0, 11, 17498, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 'Savannah Patriarch - On Aggro - Cast Speed'),
(3248, 0, 0, 0, '', 4, 0, 100, 0, 0, 0, 0, 0, 0, 11, 17498, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 'Barrens Giraffe - On Aggro - Cast Speed'),
(7288, 0, 0, 0, '', 0, 0, 100, 0, 2400, 2800, 12400, 12800, 0, 11, 12057, 0, 0, 0, 0, 0, 2, 0, 0, 0, 0, 0, 0, 0, 0, 'Grand Foreman Puzik Gallywix - In Combat - Cast Strike'),
(7308, 0, 0, 0, '', 4, 0, 100, 0, 0, 0, 0, 0, 0, 11, 745, 0, 0, 0, 0, 0, 2, 0, 0, 0, 0, 0, 0, 0, 0, 'Venture Co. Patroller - On Aggro - Cast Web'),
(7310, 0, 0, 0, '', 0, 0, 100, 0, 2500, 3000, 13000, 14000, 0, 11, 12057, 0, 0, 0, 0, 0, 2, 0, 0, 0, 0, 0, 0, 0, 0, 'Mutated Venture Co. Drone - In Combat - Cast Strike');
UPDATE `creature_template` SET `AIName` = 'SmartAI' WHERE `entry` IN (3241, 3248, 7288, 7308, 7310) AND `ScriptName` = '';
