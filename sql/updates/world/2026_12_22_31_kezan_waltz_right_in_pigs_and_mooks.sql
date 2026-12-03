-- Kezan, Waltz Right In (14123): the Keensnout Potbelly pigs guard Gallywix's villa and smell through Hobart's cap, and the
-- villa is watched by its retail mooks, most of them wandering.
--
-- Legion: no Keensnout Potbelly (35613) is spawned anywhere, so nothing in the villa can see through the disguise and the
-- quest text's "beware the Keensnout Potbelly pigs" has no pigs; 35613 also has an empty AIName, so its one SmartAI row
-- (Boar Charge on aggro) never ran. Only 7 of the 23 retail Villa Mooks (35609) are spawned, all standing still.
-- Sourced: TDB 4.4.2 / 12.1.0 creature (phase 383 = this chapter): pigs 253115 and 253251 (wander 10; 253251 by the pool
-- beside mook 253250), the 23 Villa Mook spots, 20 of them wandering 10 yd; quest text; Wowhead 14123 2010-12-12 [+3]
-- ("stay away from the one patrolling the pool with the boar... the disguise drops"), 2011-08-18 [+2], 2011-10-30 [+2].
-- Ours (as on MoP, b6b62650): the strip itself. Hobart's cap 67435 triggers 70467 every 5 s, a server-side spell
-- that is not in the 7.3.5 data; instead a pig that engages a player removes 67435 from him, so the mooks (faction 2102,
-- reaction forced to neutral by the cap) turn hostile. spell_area 67435 (area 4768, 14123 incomplete/complete) gives the cap
-- back on the next area change into the villa or quest status change. A pet that pulls the pig is the invoker: no strip.
-- New guids 146992600-146992617, phase mask 16 (KP bit 16 = retail 383, 14120 rewarded .. the heist; KP 2026_12_22_50/51).
-- Legion's 6 Villa Mooks on TDB spots (189858, 189860-189864) get wander 10 in KP draft 2026_12_22_51 (not repeated here).
UPDATE `creature_template` SET `AIName` = 'SmartAI' WHERE `entry` = 35613 AND `ScriptName` = '';
DELETE FROM `smart_scripts` WHERE `entryorguid` = 35613 AND `source_type` = 0 AND `id` = 1;
INSERT INTO `smart_scripts` (`entryorguid`, `source_type`, `id`, `link`, `Difficulties`, `event_type`, `event_phase_mask`, `event_chance`, `event_flags`, `event_param1`, `event_param2`, `event_param3`, `event_param4`, `event_param5`, `action_type`, `action_param1`, `action_param2`, `action_param3`, `action_param4`, `action_param5`, `action_param6`, `target_type`, `target_param1`, `target_param2`, `target_param3`, `target_param4`, `target_x`, `target_y`, `target_z`, `target_o`, `comment`) VALUES
(35613, 0, 1, 0, '', 4, 0, 100, 0, 0, 0, 0, 0, 0, 28, 67435, 0, 0, 0, 0, 0, 7, 0, 0, 0, 0, 0, 0, 0, 0, 'Keensnout Potbelly - On Aggro - Remove Hobart''s Ingenious Cap of Mook Foolery from the player it engaged');

DELETE FROM `creature` WHERE `guid` BETWEEN 146992600 AND 146992617;
INSERT INTO `creature` (`guid`, `id`, `map`, `zoneId`, `areaId`, `spawnMask`, `phaseMask`, `PhaseId`, `modelid`, `equipment_id`, `position_x`, `position_y`, `position_z`, `orientation`, `spawntimesecs`, `spawndist`, `MovementType`) VALUES
(146992600, 35613, 648, 4737, 4767, 1, 16, '', 0, 0, -8123.16, 1872.96, 55.742, 3.97422, 300, 10, 1), -- TDB 253115
(146992601, 35613, 648, 4737, 4768, 1, 16, '', 0, 0, -8080.37, 1906.44, 54.7875, 5.49888, 300, 10, 1), -- TDB 253251, by the pool
(146992602, 35609, 648, 4737, 4773, 1, 16, '', 0, 0, -8098.31, 1809.82, 33.5187, 4.20624, 300, 10, 1), -- TDB 253104
(146992603, 35609, 648, 4737, 4767, 1, 16, '', 0, 0, -8114.49, 1882.48, 54.8727, 3.6374, 300, 10, 1), -- TDB 253112
(146992604, 35609, 648, 4737, 4767, 1, 16, '', 0, 0, -8074.46, 1829.55, 42.7487, 3.71755, 300, 10, 1), -- TDB 253113
(146992605, 35609, 648, 4737, 4768, 1, 16, '', 0, 0, -8047.76, 1850.6, 52.2575, 3.14159, 300, 0, 0), -- TDB 253245
(146992606, 35609, 648, 4737, 4768, 1, 16, '', 0, 0, -8068.77, 1883.82, 54.5105, 6.24828, 300, 10, 1), -- TDB 253246
(146992607, 35609, 648, 4737, 4768, 1, 16, '', 0, 0, -8007.96, 1867.14, 52.5988, 1.67552, 300, 10, 1), -- TDB 253247
(146992608, 35609, 648, 4737, 4768, 1, 16, '', 0, 0, -8067.9, 1912.33, 54.2757, 6.23217, 300, 10, 1), -- TDB 253248
(146992609, 35609, 648, 4737, 4768, 1, 16, '', 0, 0, -8043.04, 1917.37, 53.3584, 2.28638, 300, 10, 1), -- TDB 253249
(146992610, 35609, 648, 4737, 4768, 1, 16, '', 0, 0, -8082.49, 1908.56, 54.8766, 5.49887, 300, 10, 1), -- TDB 253250
(146992611, 35609, 648, 4737, 4768, 1, 16, '', 0, 0, -8004.49, 1891.11, 53.3583, 5.48033, 300, 10, 1), -- TDB 253252
(146992612, 35609, 648, 4737, 4768, 1, 16, '', 0, 0, -8042.97, 1890.87, 53.3585, 3.85718, 300, 10, 1), -- TDB 253255
(146992613, 35609, 648, 4737, 4768, 1, 16, '', 0, 0, -8032.75, 1867.61, 52.6117, 1.481, 300, 10, 1), -- TDB 253256
(146992614, 35609, 648, 4737, 4768, 1, 16, '', 0, 0, -7985.3, 1909.59, 52.5988, 3.29867, 300, 10, 1), -- TDB 253259
(146992615, 35609, 648, 4737, 4768, 1, 16, '', 0, 0, -7984.94, 1896.24, 52.5844, 3.08923, 300, 10, 1), -- TDB 253260
(146992616, 35609, 648, 4737, 4768, 1, 16, '', 0, 0, -8004.44, 1917.33, 53.3584, 0.715585, 300, 10, 1), -- TDB 253261
(146992617, 35609, 648, 4737, 4768, 1, 16, '', 0, 0, -7971.27, 1825.87, 11.627, 2.86234, 300, 0, 0); -- TDB 253266

