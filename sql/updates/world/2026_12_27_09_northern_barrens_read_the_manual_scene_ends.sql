-- Northern Barrens: Read the Manual (14006) - the explosion throws Brak and Nozzlepot away from the samophlange, and they go
-- home if Sputtervalve is killed during the scene.
-- Legion (as built in 2026_12_27_03): Brak and Nozzlepot were knocked back by cross-casting Knockback Self 5 (66033) on
-- themselves. 66033 is SPELL_EFFECT_KNOCK_BACK on TARGET_UNIT_CASTER, so the knock-back source is the goblin's own position;
-- Position::GetAngle of a point to itself is 0 and MotionMaster::MoveKnockbackFrom adds pi, so every goblin is pushed about
-- 10 yd towards -x (west). Sputtervalve, west of the device, flies away from it; Brak and Nozzlepot, east of it, flew back
-- across it. And only Sputtervalve's own lists sent the two home: if he was killed during the scene (faction 2160, an
-- Alliance player can), they stayed at the centre of camp until a restart.
-- Now: Sputtervalve keeps his own 66033; Brak and Nozzlepot each jump 7 yd straight away from the samophlange (1153,-3388) on
-- Set Data 0 3, with the knock-back's own speeds (66033: misc 100 / bp 100 -> 10 yd/s up, the spell's 10 yd at 10 yd/s
-- across, here 7 yd/s for 7 yd: same arc and time). The landing spots were checked against the spawns: open ground at the
-- camp's level 91.7, nearest solid object 5.5 yd (the campfire) and 6.7 yd (the brazier). Sputtervalve's death sends both
-- home (Set Data 0 2, their existing walk home and face); when they are already home it is a step on the spot.
-- Sourced: "the samophlange explodes (again), knocking back the three goblins" (wiki). Ours: the jump in place of the spell for
-- two of them, the 7 yd, the death row.
-- Legion rows changed: 344202 rows 13 and 14 (ours, 2026_12_27_03: the two cross-casts) become Set Data 0 3. New: Sputtervalve
-- 3442 rows 4-5, Brak 34674 row 10, Nozzlepot 34698 row 6 (free ids; Sputtervalve 0-3, Brak 0-9, Nozzlepot 0-5 are S11's).

DELETE FROM `smart_scripts` WHERE (`source_type` = 9 AND `entryorguid` = 344202 AND `id` IN (13, 14))
  OR (`source_type` = 0 AND ((`entryorguid` = 3442 AND `id` IN (4, 5)) OR (`entryorguid` = 34674 AND `id` = 10) OR (`entryorguid` = 34698 AND `id` = 6)));
INSERT INTO `smart_scripts` (`entryorguid`, `source_type`, `id`, `link`, `Difficulties`, `event_type`, `event_phase_mask`, `event_chance`, `event_flags`, `event_param1`, `event_param2`, `event_param3`, `event_param4`, `event_param5`, `action_type`, `action_param1`, `action_param2`, `action_param3`, `action_param4`, `action_param5`, `action_param6`, `target_type`, `target_param1`, `target_param2`, `target_param3`, `target_param4`, `target_x`, `target_y`, `target_z`, `target_o`, `comment`) VALUES
(344202, 9, 13, 0, '', 0, 0, 100, 0, 0, 0, 0, 0, 0, 45, 0, 3, 0, 0, 0, 0, 19, 34674, 40, 0, 0, 0, 0, 0, 0, 'Sputtervalve - On Script - Set Data 0 3 (Brak Blusterpipe is thrown back)'),
(344202, 9, 14, 0, '', 0, 0, 100, 0, 0, 0, 0, 0, 0, 45, 0, 3, 0, 0, 0, 0, 19, 34698, 40, 0, 0, 0, 0, 0, 0, 'Sputtervalve - On Script - Set Data 0 3 (Nozzlepot is thrown back)'),
(3442, 0, 4, 0, '', 6, 0, 100, 0, 0, 0, 0, 0, 0, 45, 0, 2, 0, 0, 0, 0, 19, 34674, 40, 0, 0, 0, 0, 0, 0, 'Sputtervalve - On Death - Set Data 0 2 (Brak Blusterpipe goes home)'),
(3442, 0, 5, 0, '', 6, 0, 100, 0, 0, 0, 0, 0, 0, 45, 0, 2, 0, 0, 0, 0, 19, 34698, 40, 0, 0, 0, 0, 0, 0, 'Sputtervalve - On Death - Set Data 0 2 (Nozzlepot goes home)'),
(34674, 0, 10, 0, '', 38, 0, 100, 0, 0, 3, 0, 0, 0, 97, 7, 10, 0, 0, 0, 0, 8, 0, 0, 0, 0, 1160.56, -3394.93, 91.72, 0, 'Brak Blusterpipe - On Data Set 0 3 - Jump Away From The Samophlange'),
(34698, 0, 6, 0, '', 38, 0, 100, 0, 0, 3, 0, 0, 0, 97, 7, 10, 0, 0, 0, 0, 8, 0, 0, 0, 0, 1161.05, -3381.5, 91.7, 0, 'Nozzlepot - On Data Set 0 3 - Jump Away From The Samophlange');
