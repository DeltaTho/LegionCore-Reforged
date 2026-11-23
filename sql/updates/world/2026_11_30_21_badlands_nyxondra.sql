-- Rhea's Camp: Nyxondra 46658 is hidden until Lifting the Veil is handed in, is beaten into submission for Third Sample:
-- Implanted Eggs 27771 instead of killed, and her implanted eggs lie at her spot.
--
-- Before this: the captive Nyxondra 250311 lay asleep at her spot for everyone (template addon stand state 3) and was killed for
-- 27771; her death summoned three Nyxondra's Eggs 206321 (rows 3-5) and there were no egg spawns. Lifting the Veil already showed
-- her the sourced way: Rhea summons a second Nyxondra for 15 s under Nyxondra's Prison 87169 (the "glowing red bubble") and
-- that copy credits the players within 50 yd (46654 id 0, 46658 ids 0-2): kept.
-- Now:
-- - 250311 carries Generic Quest Invisibility 11 (83305, type 19) and stands (stand state 0); the player gets See Quest Invis 11
--   (87007, type 19, AreaGroup {339, 5519}) from Lifting the Veil rewarded until Third Sample is rewarded. The bubble copy is the
--   reveal; she waits at her spot for 27771 after the hand-in. While hidden she cannot see, and so cannot pull, anyone without
--   the detection (WorldObject::CanDetectInvisibilityOf, Object.cpp:2587-2592).
-- - npc_badlands_nyxondra (zone_badlands_rhea.cpp, derived from SmartAI so her rows keep running) keeps her above 1 hp; at about a
--   third of her health she stops fighting, turns friendly and lies down ("%s slumps down in exhaustion.", group 0, BT 46759),
--   15 s later she gets up ("%s appears to be waking up!", group 1, BT 46760), hostile, back at her spot at full health. Both
--   texts are Legion's own rows, never used before.
-- - Flame Breath 8873 in combat (both TDBs' entry script; Legion's creature_template_spell row is ignored by SmartAI).
-- - Eleven Nyxondra's Eggs at her spot (MoP's spawns, respawn 300 s): quest-only loot (62393 x3), 10 s to open, taken while she
--   lies down or is crowd-controlled.
-- - Her row 1 is removed: it cast 87197 "Return to Blam: Summon Nyxondra's Egg" (summons the titans' egg creature 46829 for the
--   caster, at Agmond's End once a spell_target_position exists) from the bubble copy; row 0 now links straight to the credit.
-- Sourced: wiki 27771 notes, Wowhead comments 2010-11-27 [+15], 2011-01-29 [+3] ("only reduces her health to 1"), quest text
--   "beat her into submission", BT 46759 / 46760, the eggs at her spot (comment 2011-01-06), 87007's AreaGroup; the bubble (wiki
--   27770, 87169 visual 18416).
-- Ours (as MoP 3b0c0bda / 63d24a10): 36 %, 15 s, lying down, the 1 hp floor, the bounds (MoP showed her from the accept; here from
--   the hand-in), the 339 row, the egg spots. A player who hands Lifting the Veil in within the vision's 15 s sees both for a moment.
-- Legion rows replaced: creature_addon none (new guid row; it replaces the template addon for 250311: stand state 3 -> 0, auras
--   '' -> 83305, bytes2 1 kept); smart_scripts 46658 id 1 deleted (above), id 0 link 1 -> 2. Rows 0, 2-5 and creature_text stay.
-- Ported-From: MoP 5.4.8 3b0c0bda "DB/Creature: Let Nyxondra be beaten into submission instead of killed"
-- Ported-From: MoP 5.4.8 63d24a10 "DB/Creature: Hide Nyxondra until Rhea lifts the veil"

UPDATE `creature_template` SET `AIName` = 'SmartAI', `ScriptName` = 'npc_badlands_nyxondra' WHERE `entry` = 46658;

DELETE FROM `creature_addon` WHERE `guid` = 250311;
INSERT INTO `creature_addon` (`guid`, `path_id`, `mount`, `bytes1`, `bytes2`, `emote`, `auras`) VALUES
(250311, 0, 0, 0, 1, 0, '83305');

DELETE FROM `spell_area` WHERE `spell` = 87007;
INSERT INTO `spell_area` (`spell`, `area`, `quest_start`, `quest_end`, `aura_spell`, `racemask`, `classmask`, `active_event`, `gender`, `autocast`, `quest_start_status`, `quest_end_status`) VALUES
(87007, 5519, 27770, 27771, 0, 0, 0, 0, 2, 1, 64, 11),  -- Lifting the Veil rewarded .. Third Sample not yet rewarded
(87007,  339, 27770, 27771, 0, 0, 0, 0, 2, 1, 64, 11);  -- the same, seen from Lethlor Ravine

DELETE FROM `smart_scripts` WHERE `entryorguid` = 46658 AND `source_type` = 0 AND `id` IN (1, 6);
UPDATE `smart_scripts` SET `link` = 2 WHERE `entryorguid` = 46658 AND `source_type` = 0 AND `id` = 0;
INSERT INTO `smart_scripts` (`entryorguid`, `source_type`, `id`, `link`, `Difficulties`, `event_type`, `event_phase_mask`, `event_chance`, `event_flags`, `event_param1`, `event_param2`, `event_param3`, `event_param4`, `event_param5`, `action_type`, `action_param1`, `action_param2`, `action_param3`, `action_param4`, `action_param5`, `action_param6`, `target_type`, `target_param1`, `target_param2`, `target_param3`, `target_param4`, `target_x`, `target_y`, `target_z`, `target_o`, `comment`) VALUES
(46658, 0, 6, 0, '', 0, 0, 100, 0, 5000, 8000, 17000, 20000, 0, 11, 8873, 0, 0, 0, 0, 0, 2, 0, 0, 0, 0, 0, 0, 0, 0, 'Nyxondra - In combat - Cast Flame Breath');

DELETE FROM `gameobject` WHERE `guid` BETWEEN 25948150 AND 25948160;
INSERT INTO `gameobject` (`guid`, `id`, `map`, `zoneId`, `areaId`, `spawnMask`, `phaseMask`, `PhaseId`, `position_x`, `position_y`, `position_z`, `orientation`, `rotation0`, `rotation1`, `rotation2`, `rotation3`, `spawntimesecs`, `animprogress`, `AiID`, `state`, `isActive`, `personal_size`) VALUES
(25948150, 206321, 0, 3, 5519, 1, 1, '', -7015.33, -3921.41, 263.889, 0, 0, 0, 0, 1, 300, 255, 0, 1, 0, 0),
(25948151, 206321, 0, 3, 5519, 1, 1, '', -7015.36, -3923.74, 263.889, 0, 0, 0, 0, 1, 300, 255, 0, 1, 0, 0),
(25948152, 206321, 0, 3, 5519, 1, 1, '', -7014.79, -3927.26, 263.889, 0, 0, 0, 0, 1, 300, 255, 0, 1, 0, 0),
(25948153, 206321, 0, 3, 5519, 1, 1, '', -7019.2, -3922.26, 263.889, 0, 0, 0, 0, 1, 300, 255, 0, 1, 0, 0),
(25948154, 206321, 0, 3, 5519, 1, 1, '', -7016.68, -3926.96, 263.889, 0, 0, 0, 0, 1, 300, 255, 0, 1, 0, 0),
(25948155, 206321, 0, 3, 5519, 1, 1, '', -7012.53, -3926.61, 263.889, 0, 0, 0, 0, 1, 300, 255, 0, 1, 0, 0),
(25948156, 206321, 0, 3, 5519, 1, 1, '', -7018.14, -3926.01, 263.889, 0, 0, 0, 0, 1, 300, 255, 0, 1, 0, 0),
(25948157, 206321, 0, 3, 5519, 1, 1, '', -7014.44, -3922.8, 263.889, 0, 0, 0, 0, 1, 300, 255, 0, 1, 0, 0),
(25948158, 206321, 0, 3, 5519, 1, 1, '', -7012.88, -3924.58, 263.889, 0, 0, 0, 0, 1, 300, 255, 0, 1, 0, 0),
(25948159, 206321, 0, 3, 5519, 1, 1, '', -7019.31, -3923.92, 263.889, 0, 0, 0, 0, 1, 300, 255, 0, 1, 0, 0),
(25948160, 206321, 0, 3, 5519, 1, 1, '', -7017.96, -3924.69, 263.889, 0, 0, 0, 0, 1, 300, 255, 0, 1, 0, 0);
