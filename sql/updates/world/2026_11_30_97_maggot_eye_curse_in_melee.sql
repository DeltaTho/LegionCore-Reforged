-- Maggot Eye (1753), Tirisfal Glades: Curse of Thule (3237) is cast once the victim is in melee range, not on aggro.
-- In the 7.3.5 data the curse has a 2 s cast and range index 1 ("Self Only") on an enemy target, and Spell::CheckRange
-- returns OK for range index 1 without a distance test, so the curse reaches any distance. On aggro from a ranged pull
-- (a mage's Frostbolt at 35-40 yd) the gnoll therefore stood still at its spawn and played the 2 s cast at the player
-- instead of coming in to fight, and a mage who out-levels it kills it during that cast (reported in game: "stuck in a
-- casting animation and did not fight back"). MoP and the Cataclysm TDB cast the curse 1 s into combat at any range and
-- recast it every 100 s; gated on 0-5 yd it keeps that cadence but only once the gnoll has closed in.
-- Life Harvest (3243) already has melee range (Combat Range, 5 yd) and stays as it is.
DELETE FROM `smart_scripts` WHERE `entryorguid` = 1753 AND `source_type` = 0 AND `id` = 0;
INSERT INTO `smart_scripts` (`entryorguid`, `source_type`, `id`, `link`, `Difficulties`, `event_type`, `event_phase_mask`, `event_chance`, `event_flags`, `event_param1`, `event_param2`, `event_param3`, `event_param4`, `event_param5`, `action_type`, `action_param1`, `action_param2`, `action_param3`, `action_param4`, `action_param5`, `action_param6`, `target_type`, `target_param1`, `target_param2`, `target_param3`, `target_param4`, `target_x`, `target_y`, `target_z`, `target_o`, `comment`) VALUES
(1753, 0, 0, 0, '', 9, 0, 100, 0, 0, 5, 100000, 100000, 0, 11, 3237, 0, 0, 0, 0, 0, 2, 0, 0, 0, 0, 0, 0, 0, 0, 'Maggot Eye - Within 0-5 Range - Cast ''Curse of Thule''');
