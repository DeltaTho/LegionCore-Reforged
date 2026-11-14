-- Tirisfal Glades: the Tirisfal Farmers throw dirt every 12-20 s, the Farmhands not at all; both flee at 15 % health
-- Sourced (TDB 4.4.2 smart_scripts 1934/1935): Farmer 1934 id 0 Flee For Assist at 0-15 % health (no repeat), id 1 in
-- combat Dirt Toss 80382 on the victim, first after 4-4.5 s, then every 12-20 s; Farmhand 1935 id 0 the same flee and no
-- Dirt Toss (TDB 12.1.0 has no Dirt Toss on either; Legion's own creature_template_spell lists 80382 for 1934 only).
-- Replaces Legion's rows: 1934 and 1935 id 0 (Dirt Toss on a 0-10 yd range event, first at once, then every 7.5-9.5 s)
-- and id 1 (Dirt Toss on aggro): together a toss on the pull, another at once, then one every ~8 s from every farmer and
-- farmhand (a 2 s cast that slows and confuses), which played as no cooldown at all.
DELETE FROM `smart_scripts` WHERE `entryorguid` IN (1934, 1935) AND `source_type` = 0 AND `id` IN (0, 1);
INSERT INTO `smart_scripts` (`entryorguid`, `source_type`, `id`, `link`, `Difficulties`, `event_type`, `event_phase_mask`, `event_chance`, `event_flags`, `event_param1`, `event_param2`, `event_param3`, `event_param4`, `event_param5`, `action_type`, `action_param1`, `action_param2`, `action_param3`, `action_param4`, `action_param5`, `action_param6`, `target_type`, `target_param1`, `target_param2`, `target_param3`, `target_param4`, `target_x`, `target_y`, `target_z`, `target_o`, `comment`) VALUES
(1934, 0, 0, 0, '', 2, 0, 100, 1, 0, 15, 0, 0, 0, 25, 1, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 'Tirisfal Farmer - Between 0-15% Health - Flee For Assist (No Repeat)'),
(1934, 0, 1, 0, '', 0, 0, 100, 0, 4000, 4500, 12000, 20000, 0, 11, 80382, 0, 0, 0, 0, 0, 2, 0, 0, 0, 0, 0, 0, 0, 0, 'Tirisfal Farmer - In Combat - Cast Dirt Toss'),
(1935, 0, 0, 0, '', 2, 0, 100, 1, 0, 15, 0, 0, 0, 25, 1, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 'Tirisfal Farmhand - Between 0-15% Health - Flee For Assist (No Repeat)');
