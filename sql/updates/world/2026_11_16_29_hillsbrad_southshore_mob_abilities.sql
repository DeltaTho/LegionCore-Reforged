-- Hillsbrad Foothills, Ruins of Southshore and Nethander Stead: mobs that fought with melee only now cast their spells.
-- Daggerspine Siren 2371, Mudsnout Gnoll 2372 and Mudsnout Shaman 2373 have AIName SmartAI in Legion but no smart_scripts
-- rows for their spells (2372/2373 only get the Terrible Little Creatures push, id 10, 2026_11_16_22), so SmartAI cast
-- nothing and their creature_template_spell lists were never used. The Dark Ranger 48269 has Legion SmartAI that only does
-- Helcular's Rod (ids 0-1): her Shoot never ran. (The Blight Slimes' Corrosive Ooze is in 2026_11_16_21 and _23 with their
-- quest rows.)
-- Sourced: MoP's final rows (987 waves, after TDB 4.4.2 / AzerothCore), spells checked in the 7.3.5 DB2 (all exist, none
-- area-limited; only base points changed, as 7.3.5's spell scaling does). Legion's own sniffed lists win where they add a
-- spell: the gnoll's list also has Taste of Blood 213738, cast on the generic AI's cadence (ours; as 2026_11_16_85 does for
-- the Torn Fin Oracle). Not ported: MoP's Camouflage on spawn for 48269 (Legion's template addon already carries the aura
-- 89702) and its Helcular's Rod store row (Legion's credit rows are kept).
-- The flee rows stay used up after an evade until the mob respawns: Legion's SmartAI resets its events only at (re)spawn.
-- Event 0 UPDATE_IC (first min/max, repeat min/max), 2 HEALTH_PCT (min %, max %), 9 RANGE (min, max yd, repeat min/max);
-- action 11 CAST (cast flags 64 COMBAT_MOVE), 25 FLEE_FOR_ASSIST; targets 0 NONE, 2 VICTIM, 4 HOSTILE_LAST_AGGRO (Legion's
-- numbers, the same as MoP's for every row here).
DELETE FROM `smart_scripts` WHERE `source_type` = 0 AND `entryorguid` = 2371 AND `id` IN (0, 1, 2);
DELETE FROM `smart_scripts` WHERE `source_type` = 0 AND `entryorguid` IN (2372, 2373) AND `id` IN (0, 1);
DELETE FROM `smart_scripts` WHERE `source_type` = 0 AND `entryorguid` = 48269 AND `id` = 3;
UPDATE `creature_template` SET `AIName` = 'SmartAI' WHERE `entry` IN (2371, 2372, 2373, 48269) AND `ScriptName` = '';
INSERT INTO `smart_scripts` (`entryorguid`, `source_type`, `id`, `link`, `Difficulties`, `event_type`, `event_phase_mask`, `event_chance`, `event_flags`, `event_param1`, `event_param2`, `event_param3`, `event_param4`, `event_param5`, `action_type`, `action_param1`, `action_param2`, `action_param3`, `action_param4`, `action_param5`, `action_param6`, `target_type`, `target_param1`, `target_param2`, `target_param3`, `target_param4`, `target_x`, `target_y`, `target_z`, `target_o`, `comment`) VALUES
(2371, 0, 0, 0, '', 0, 0, 100, 0, 0, 0, 3400, 4700, 0, 11, 9532, 64, 0, 0, 0, 0, 2, 0, 0, 0, 0, 0, 0, 0, 0, 'Daggerspine Siren - In Combat - Cast ''Lightning Bolt'''),
(2371, 0, 1, 0, '', 2, 0, 100, 1, 0, 15, 0, 0, 0, 25, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 'Daggerspine Siren - Between 0-15% Health - Flee For Assist (No Repeat)'),
(2371, 0, 2, 0, '', 0, 0, 100, 0, 5000, 10000, 15000, 20000, 0, 11, 6728, 0, 0, 0, 0, 0, 4, 0, 0, 0, 0, 0, 0, 0, 0, 'Daggerspine Siren - In Combat - Cast ''Enveloping Winds'''),
(2372, 0, 0, 0, '', 9, 0, 100, 0, 0, 5, 30000, 30000, 0, 11, 3650, 0, 0, 0, 0, 0, 2, 0, 0, 0, 0, 0, 0, 0, 0, 'Mudsnout Gnoll - Within 0-5 Range - Cast ''Sling Mud'''),
(2372, 0, 1, 0, '', 0, 0, 100, 0, 5000, 10000, 5000, 10000, 0, 11, 213738, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 'Mudsnout Gnoll - In Combat - Cast ''Taste of Blood'''),
(2373, 0, 0, 0, '', 0, 0, 100, 0, 0, 0, 3400, 4700, 0, 11, 20805, 64, 0, 0, 0, 0, 2, 0, 0, 0, 0, 0, 0, 0, 0, 'Mudsnout Shaman - In Combat - Cast ''Lightning Bolt'''),
(2373, 0, 1, 0, '', 2, 0, 100, 1, 0, 15, 0, 0, 0, 25, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 'Mudsnout Shaman - Between 0-15% Health - Flee For Assist (No Repeat)'),
(48269, 0, 3, 0, '', 0, 0, 100, 0, 0, 0, 2300, 3900, 0, 11, 74613, 64, 0, 0, 0, 0, 2, 0, 0, 0, 0, 0, 0, 0, 0, 'Dark Ranger - In Combat - Cast ''Shoot''');
