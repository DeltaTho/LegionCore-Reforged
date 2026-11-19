-- Eastern Plaguelands, Frederick's Fish Fancy (27450) at Light's Shield Tower: Puffer Breath, and the Argent Parachutes.
--
-- 1. Taking a Plague Puffer 45650 from the lake bottom gave no breath. What the player should see: "Puffer Breath", 20 s of water
--    breathing, each time he picks up a puffer, so he can stay down by taking puffers between the others. Sourced: comments
--    2010-11-25 [+14] and later, wiki notes; spell 85354 "Puffer Breath" (7.3.5 DB2: aura WATER_BREATHING, 20 s, self). Legion's
--    pickup (spell-click event -> add item 61292, linked despawn) stays; ours: the clicking player casts the breath, triggered,
--    between the item and the despawn (row 0's link now leads to the new row 2, which links to Legion's despawn row 1).
-- 2. The box of Argent Parachutes 205873 (Crown Guard, Light's Shield, Eastwall, Northpass) casts 85882 "Parachute": "A portable
--    parachute, automatically activates when the caster begins falling": 5 s of feather fall and a periodic dummy whose base
--    points name 85883 "Parachute" (feather fall until landing). 85882 is bound to spell_gen_parachute, which the C++ half of
--    this change (Scripts/Spells) teaches to read the buff from effect 0's base points (44795 for 45472 as before) and, for
--    85882, not to take the parachute away while the player walks to the edge. Sourced: the spells (DB2) and comments
--    2011-10-30 [+6] ("the parachute often shows only when you jump off"), 2014-07-24 [+3].
--    THIS FILE NEEDS THE C++ CHANGE: without it the binding fails Validate (85882/85883 unknown to the script's enum) or runs the
--    45472 branch; land them together.
-- Not touched: the second box at Light's Shield, 115873 (PhaseId '5143 5126', the Death Knight and Paladin class hall quest phases
-- of 7.x), which is Legion-era content.

UPDATE `smart_scripts` SET `link` = 2 WHERE `entryorguid` = 45650 AND `source_type` = 0 AND `id` = 0 AND `event_type` = 73;
DELETE FROM `smart_scripts` WHERE `entryorguid` = 45650 AND `source_type` = 0 AND `id` = 2;
INSERT INTO `smart_scripts` (`entryorguid`, `source_type`, `id`, `link`, `Difficulties`, `event_type`, `event_phase_mask`, `event_chance`, `event_flags`, `event_param1`, `event_param2`, `event_param3`, `event_param4`, `event_param5`, `action_type`, `action_param1`, `action_param2`, `action_param3`, `action_param4`, `action_param5`, `action_param6`, `target_type`, `target_param1`, `target_param2`, `target_param3`, `target_param4`, `target_x`, `target_y`, `target_z`, `target_o`, `comment`) VALUES
(45650, 0, 2, 1, '', 61, 0, 100, 0, 0, 0, 0, 0, 0, 85, 85354, 2, 0, 0, 0, 0, 7, 0, 0, 0, 0, 0, 0, 0, 0, 'Plague Puffer - Linked - Invoker Casts Puffer Breath (triggered)');

DELETE FROM `spell_script_names` WHERE `spell_id` = 85882;
INSERT INTO `spell_script_names` (`spell_id`, `ScriptName`) VALUES (85882, 'spell_gen_parachute');
