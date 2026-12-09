-- Azshara (A3): Survey the Lakeshore (14202). ADAPT of MoP (the TrinityCore surveyor / marker / shade machine with
-- the MoP fixes), rebuilt for Legion: marker rows keyed by Legion's spawn guids, SmartAI phases in place of the condition
-- type SAI_PHASE (MoP 101, not in Legion), no COMBAT_STOP (MoP 203 is SET_KD here), the surveyor held at the marker by a
-- follow in place of the attack start.
-- Legion today (UWOW's own rows): the surveyor casts Surveying once per summon when it comes within 10 yd of a marker
-- (UPDATE_OOC flagged NOT_REPEATABLE), says four lines and credits by standing near a hidden credit spawn. No Shade of
-- Hate is ever summoned (nothing casts 67581), a second marker needs a second summon, nothing gives Escorting a Surveyor.
-- Sourced: Wowhead 14202 2010-12-20 (protect him from a few mobs at each marker, he follows again), the broadcast texts.
-- The two SpellScripts of file _22 are not needed for credit: without them every player within the spell's radius of the
-- marker who has the objective is credited, and the surveyor is not dismissed when the buff goes.

UPDATE `creature_template` SET `AIName` = 'SmartAI' WHERE `entry` = 35503 AND `ScriptName` = '';
-- TDB 12.1 and 4.4.2: IMMUNE_TO_PC | IMMUNE_TO_NPC; with Legion's 0 the marker could be attacked
UPDATE `creature_template` SET `unit_flags` = `unit_flags` | 768 WHERE `entry` = 35484;
-- the shades are fought: they scale with the zone like its other mobs
DELETE FROM `creature_template_scaling` WHERE `Entry` = 35503;
INSERT INTO `creature_template_scaling` (`Entry`, `LevelScalingMin`, `LevelScalingMax`, `LevelScalingDeltaMin`, `LevelScalingDeltaMax`, `LevelScalingDuration`, `VerifiedBuild`) VALUES
(35503, 10, 60, 0, 0, 0, 0);

-- Legion's old script: its four NEAR_CREATURE conditions sit on ids 0, 5, 6, 7 and would gate the new rows of those ids
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId` = 22 AND `SourceEntry` = 35485 AND `SourceGroup` IN (1, 6, 7, 8) AND `ConditionTypeOrReference` = 29;
-- the hidden credit spawns those conditions looked for (no TDB spawns them; they draw a second Survey Equipment model,
-- display 29821, inside each marker): credit now comes from North / West / East Survey Complete 67585-67587
DELETE FROM `creature` WHERE `guid` IN (258081, 258082, 258083) AND `id` IN (35487, 35488, 35489);

DELETE FROM `smart_scripts` WHERE `entryorguid` = 35485 AND `source_type` = 0;
DELETE FROM `smart_scripts` WHERE `entryorguid` = 35503 AND `source_type` = 0;
DELETE FROM `smart_scripts` WHERE `entryorguid` IN (-98625, -98228, -98370) AND `source_type` = 0;
DELETE FROM `smart_scripts` WHERE `entryorguid` = 3548400 AND `source_type` = 9;
-- Surveyor: phase 0 idle, phase 1 surveying. The summoner casts 67570 on himself (flags 0x10 | 0x02): the spell has
-- spell_area rows below and a creature caster has no quest log to pass them with.
INSERT INTO `smart_scripts` (`entryorguid`, `source_type`, `id`, `link`, `Difficulties`, `event_type`, `event_phase_mask`, `event_chance`, `event_flags`, `event_param1`, `event_param2`, `event_param3`, `event_param4`, `event_param5`, `action_type`, `action_param1`, `action_param2`, `action_param3`, `action_param4`, `action_param5`, `action_param6`, `target_type`, `target_param1`, `target_param2`, `target_param3`, `target_param4`, `target_x`, `target_y`, `target_z`, `target_o`, `comment`) VALUES
(35485, 0, 0, 1, '', 54, 0, 100, 0, 0, 0, 0, 0, 0, 64, 1, 0, 0, 0, 0, 0, 7, 0, 0, 0, 0, 0, 0, 0, 0, 'Goblin Surveyor Jr. Grade - On Just Summoned - Store summoner'),
(35485, 0, 1, 2, '', 61, 0, 100, 0, 0, 0, 0, 0, 0, 11, 67570, 18, 0, 0, 0, 0, 12, 1, 0, 0, 0, 0, 0, 0, 0, 'Goblin Surveyor Jr. Grade - Linked - Summoner casts Escorting a Surveyor on himself'),
(35485, 0, 2, 3, '', 61, 0, 100, 0, 0, 0, 0, 0, 0, 8, 1, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 'Goblin Surveyor Jr. Grade - Linked - React defensive'),
(35485, 0, 3, 4, '', 61, 0, 100, 0, 0, 0, 0, 0, 0, 29, 1, 2, 0, 0, 0, 0, 12, 1, 0, 0, 0, 0, 0, 0, 0, 'Goblin Surveyor Jr. Grade - Linked - Follow summoner'),
(35485, 0, 4, 0, '', 61, 0, 100, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 'Goblin Surveyor Jr. Grade - Linked - Say summon line'),
(35485, 0, 5, 6, '', 38, 0, 100, 0, 0, 1, 0, 0, 0, 22, 1, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 'Goblin Surveyor Jr. Grade - On Data 0 1 (marker in reach) - Set phase 1 (surveying)'),
(35485, 0, 6, 7, '', 61, 0, 100, 0, 0, 0, 0, 0, 0, 45, 0, 1, 0, 0, 0, 0, 19, 35484, 10, 0, 0, 0, 0, 0, 0, 'Goblin Surveyor Jr. Grade - Linked - Set Data 0 1 on the marker (busy)'),
(35485, 0, 7, 8, '', 61, 0, 100, 0, 0, 0, 0, 0, 0, 117, 1, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 'Goblin Surveyor Jr. Grade - Linked - Disable evade'),
(35485, 0, 8, 9, '', 61, 0, 100, 0, 0, 0, 0, 0, 0, 29, 1, 0, 0, 0, 0, 0, 19, 35484, 10, 0, 0, 0, 0, 0, 0, 'Goblin Surveyor Jr. Grade - Linked - Stay at the marker'),
(35485, 0, 9, 10, '', 61, 0, 100, 0, 0, 0, 0, 0, 0, 8, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 'Goblin Surveyor Jr. Grade - Linked - React passive'),
(35485, 0, 10, 0, '', 61, 0, 100, 0, 0, 0, 0, 0, 0, 1, 1, 1000, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 'Goblin Surveyor Jr. Grade - Linked - Say marker line'),
(35485, 0, 11, 12, '', 52, 1, 100, 0, 1, 35485, 0, 0, 0, 11, 67588, 2, 0, 0, 0, 0, 19, 35484, 10, 0, 0, 0, 0, 0, 0, 'Goblin Surveyor Jr. Grade - On Text Over 1 - Cast Surveying on the marker'),
(35485, 0, 12, 0, '', 61, 0, 100, 0, 0, 0, 0, 0, 0, 67, 35485, 22000, 22000, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 'Goblin Surveyor Jr. Grade - Linked - Create timed event (survey done)'),
(35485, 0, 13, 14, '', 59, 1, 100, 0, 35485, 0, 0, 0, 0, 1, 2, 10000, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 'Goblin Surveyor Jr. Grade - On Timed Event - Say I got it!'),
(35485, 0, 14, 15, '', 61, 0, 100, 0, 0, 0, 0, 0, 0, 29, 1, 2, 0, 0, 0, 0, 12, 1, 0, 0, 0, 0, 0, 0, 0, 'Goblin Surveyor Jr. Grade - Linked - Follow summoner'),
(35485, 0, 15, 16, '', 61, 0, 100, 0, 0, 0, 0, 0, 0, 8, 1, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 'Goblin Surveyor Jr. Grade - Linked - React defensive'),
(35485, 0, 16, 17, '', 61, 0, 100, 0, 0, 0, 0, 0, 0, 117, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 'Goblin Surveyor Jr. Grade - Linked - Enable evade'),
(35485, 0, 17, 0, '', 61, 0, 100, 0, 0, 0, 0, 0, 0, 45, 0, 2, 0, 0, 0, 0, 19, 35484, 10, 0, 0, 0, 0, 0, 0, 'Goblin Surveyor Jr. Grade - Linked - Set Data 0 2 on the marker (complete)'),
(35485, 0, 18, 0, '', 52, 1, 100, 0, 2, 35485, 0, 0, 0, 22, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 'Goblin Surveyor Jr. Grade - On Text Over 2 - Set phase 0'),
(35485, 0, 19, 0, '', 38, 0, 30, 0, 0, 2, 0, 0, 0, 1, 3, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 'Goblin Surveyor Jr. Grade - On Data 0 2 (a shade died) - Say quip'),
(35485, 0, 20, 0, '', 6, 0, 100, 0, 0, 0, 0, 0, 0, 28, 67570, 0, 0, 0, 0, 0, 23, 0, 0, 0, 0, 0, 0, 0, 0, 'Goblin Surveyor Jr. Grade - On Death - Remove Escorting a Surveyor from owner'),
(35485, 0, 21, 0, '', 7, 0, 100, 0, 0, 0, 0, 0, 0, 29, 1, 2, 0, 0, 0, 0, 23, 0, 0, 0, 0, 0, 0, 0, 0, 'Goblin Surveyor Jr. Grade - On Evade - Follow owner');

-- Markers 98625 North (2749,-5287), 98228 West (2563,-5263), 98370 East (2637,-5434): phase 1 idle, 2 busy, 3 done.
-- SmartScript::OnReset zeroes the phase and fires RESET (spawn, respawn), so id 0 puts an idle marker in phase 1; the
-- masked rows never fire in phase 0. Phase 3 keeps the script's own Data 0 2 (22 s) from casting the credit twice.
INSERT INTO `smart_scripts` (`entryorguid`, `source_type`, `id`, `link`, `Difficulties`, `event_type`, `event_phase_mask`, `event_chance`, `event_flags`, `event_param1`, `event_param2`, `event_param3`, `event_param4`, `event_param5`, `action_type`, `action_param1`, `action_param2`, `action_param3`, `action_param4`, `action_param5`, `action_param6`, `target_type`, `target_param1`, `target_param2`, `target_param3`, `target_param4`, `target_x`, `target_y`, `target_z`, `target_o`, `comment`) VALUES
(-98625, 0, 0, 0, '', 25, 0, 100, 0, 0, 0, 0, 0, 0, 22, 1, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 'Survey Equipment (North) - On Reset - Set phase 1 (idle)'),
(-98625, 0, 1, 0, '', 75, 1, 100, 0, 0, 35485, 7, 3000, 0, 45, 0, 1, 0, 0, 0, 0, 19, 35485, 7, 0, 0, 0, 0, 0, 0, 'Survey Equipment (North) - Idle, Surveyor Within 7 yd - Set Data 0 1 on it'),
(-98625, 0, 2, 3, '', 38, 1, 100, 0, 0, 1, 0, 0, 0, 22, 2, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 'Survey Equipment (North) - On Data 0 1 - Set phase 2 (busy)'),
(-98625, 0, 3, 0, '', 61, 0, 100, 0, 0, 0, 0, 0, 0, 67, 35486, 10000, 10000, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 'Survey Equipment (North) - Linked - Create timed event (survey never started)'),
(-98625, 0, 4, 5, '', 8, 2, 100, 0, 67588, 0, 0, 0, 0, 80, 3548400, 2, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 'Survey Equipment (North) - On Spellhit Surveying - Run script'),
(-98625, 0, 5, 0, '', 61, 0, 100, 0, 0, 0, 0, 0, 0, 74, 35486, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 'Survey Equipment (North) - Linked - Remove timed event'),
(-98625, 0, 6, 7, '', 38, 2, 100, 0, 0, 2, 0, 0, 0, 11, 45775, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 'Survey Equipment (North) - On Data 0 2 - Cast Cosmetic - Divine Shield Blue'),
(-98625, 0, 7, 8, '', 61, 0, 100, 0, 0, 0, 0, 0, 0, 11, 67585, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 'Survey Equipment (North) - Linked - Cast North Survey Complete'),
(-98625, 0, 8, 9, '', 61, 0, 100, 0, 0, 0, 0, 0, 0, 22, 3, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 'Survey Equipment (North) - Linked - Set phase 3 (done)'),
(-98625, 0, 9, 0, '', 61, 0, 100, 0, 0, 0, 0, 0, 0, 67, 35484, 30000, 30000, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 'Survey Equipment (North) - Linked - Create timed event (free again)'),
(-98625, 0, 10, 11, '', 59, 4, 100, 0, 35484, 0, 0, 0, 0, 28, 45775, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 'Survey Equipment (North) - On Timed Event - Remove Cosmetic - Divine Shield Blue'),
(-98625, 0, 11, 0, '', 61, 0, 100, 0, 0, 0, 0, 0, 0, 22, 1, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 'Survey Equipment (North) - Linked - Set phase 1 (idle)'),
(-98625, 0, 12, 0, '', 59, 2, 100, 0, 35486, 0, 0, 0, 0, 22, 1, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 'Survey Equipment (North) - On Timed Event (survey never started) - Set phase 1 (idle)'),
(-98228, 0, 0, 0, '', 25, 0, 100, 0, 0, 0, 0, 0, 0, 22, 1, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 'Survey Equipment (West) - On Reset - Set phase 1 (idle)'),
(-98228, 0, 1, 0, '', 75, 1, 100, 0, 0, 35485, 7, 3000, 0, 45, 0, 1, 0, 0, 0, 0, 19, 35485, 7, 0, 0, 0, 0, 0, 0, 'Survey Equipment (West) - Idle, Surveyor Within 7 yd - Set Data 0 1 on it'),
(-98228, 0, 2, 3, '', 38, 1, 100, 0, 0, 1, 0, 0, 0, 22, 2, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 'Survey Equipment (West) - On Data 0 1 - Set phase 2 (busy)'),
(-98228, 0, 3, 0, '', 61, 0, 100, 0, 0, 0, 0, 0, 0, 67, 35486, 10000, 10000, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 'Survey Equipment (West) - Linked - Create timed event (survey never started)'),
(-98228, 0, 4, 5, '', 8, 2, 100, 0, 67588, 0, 0, 0, 0, 80, 3548400, 2, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 'Survey Equipment (West) - On Spellhit Surveying - Run script'),
(-98228, 0, 5, 0, '', 61, 0, 100, 0, 0, 0, 0, 0, 0, 74, 35486, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 'Survey Equipment (West) - Linked - Remove timed event'),
(-98228, 0, 6, 7, '', 38, 2, 100, 0, 0, 2, 0, 0, 0, 11, 45775, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 'Survey Equipment (West) - On Data 0 2 - Cast Cosmetic - Divine Shield Blue'),
(-98228, 0, 7, 8, '', 61, 0, 100, 0, 0, 0, 0, 0, 0, 11, 67586, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 'Survey Equipment (West) - Linked - Cast West Survey Complete'),
(-98228, 0, 8, 9, '', 61, 0, 100, 0, 0, 0, 0, 0, 0, 22, 3, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 'Survey Equipment (West) - Linked - Set phase 3 (done)'),
(-98228, 0, 9, 0, '', 61, 0, 100, 0, 0, 0, 0, 0, 0, 67, 35484, 30000, 30000, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 'Survey Equipment (West) - Linked - Create timed event (free again)'),
(-98228, 0, 10, 11, '', 59, 4, 100, 0, 35484, 0, 0, 0, 0, 28, 45775, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 'Survey Equipment (West) - On Timed Event - Remove Cosmetic - Divine Shield Blue'),
(-98228, 0, 11, 0, '', 61, 0, 100, 0, 0, 0, 0, 0, 0, 22, 1, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 'Survey Equipment (West) - Linked - Set phase 1 (idle)'),
(-98228, 0, 12, 0, '', 59, 2, 100, 0, 35486, 0, 0, 0, 0, 22, 1, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 'Survey Equipment (West) - On Timed Event (survey never started) - Set phase 1 (idle)'),
(-98370, 0, 0, 0, '', 25, 0, 100, 0, 0, 0, 0, 0, 0, 22, 1, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 'Survey Equipment (East) - On Reset - Set phase 1 (idle)'),
(-98370, 0, 1, 0, '', 75, 1, 100, 0, 0, 35485, 7, 3000, 0, 45, 0, 1, 0, 0, 0, 0, 19, 35485, 7, 0, 0, 0, 0, 0, 0, 'Survey Equipment (East) - Idle, Surveyor Within 7 yd - Set Data 0 1 on it'),
(-98370, 0, 2, 3, '', 38, 1, 100, 0, 0, 1, 0, 0, 0, 22, 2, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 'Survey Equipment (East) - On Data 0 1 - Set phase 2 (busy)'),
(-98370, 0, 3, 0, '', 61, 0, 100, 0, 0, 0, 0, 0, 0, 67, 35486, 10000, 10000, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 'Survey Equipment (East) - Linked - Create timed event (survey never started)'),
(-98370, 0, 4, 5, '', 8, 2, 100, 0, 67588, 0, 0, 0, 0, 80, 3548400, 2, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 'Survey Equipment (East) - On Spellhit Surveying - Run script'),
(-98370, 0, 5, 0, '', 61, 0, 100, 0, 0, 0, 0, 0, 0, 74, 35486, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 'Survey Equipment (East) - Linked - Remove timed event'),
(-98370, 0, 6, 7, '', 38, 2, 100, 0, 0, 2, 0, 0, 0, 11, 45775, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 'Survey Equipment (East) - On Data 0 2 - Cast Cosmetic - Divine Shield Blue'),
(-98370, 0, 7, 8, '', 61, 0, 100, 0, 0, 0, 0, 0, 0, 11, 67587, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 'Survey Equipment (East) - Linked - Cast East Survey Complete'),
(-98370, 0, 8, 9, '', 61, 0, 100, 0, 0, 0, 0, 0, 0, 22, 3, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 'Survey Equipment (East) - Linked - Set phase 3 (done)'),
(-98370, 0, 9, 0, '', 61, 0, 100, 0, 0, 0, 0, 0, 0, 67, 35484, 30000, 30000, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 'Survey Equipment (East) - Linked - Create timed event (free again)'),
(-98370, 0, 10, 11, '', 59, 4, 100, 0, 35484, 0, 0, 0, 0, 28, 45775, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 'Survey Equipment (East) - On Timed Event - Remove Cosmetic - Divine Shield Blue'),
(-98370, 0, 11, 0, '', 61, 0, 100, 0, 0, 0, 0, 0, 0, 22, 1, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 'Survey Equipment (East) - Linked - Set phase 1 (idle)'),
(-98370, 0, 12, 0, '', 59, 2, 100, 0, 35486, 0, 0, 0, 0, 22, 1, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 'Survey Equipment (East) - On Timed Event (survey never started) - Set phase 1 (idle)');

INSERT INTO `smart_scripts` (`entryorguid`, `source_type`, `id`, `link`, `Difficulties`, `event_type`, `event_phase_mask`, `event_chance`, `event_flags`, `event_param1`, `event_param2`, `event_param3`, `event_param4`, `event_param5`, `action_type`, `action_param1`, `action_param2`, `action_param3`, `action_param4`, `action_param5`, `action_param6`, `target_type`, `target_param1`, `target_param2`, `target_param3`, `target_param4`, `target_x`, `target_y`, `target_z`, `target_o`, `comment`) VALUES
(3548400, 9, 0, 0, '', 0, 0, 100, 0, 6000, 6000, 0, 0, 0, 11, 67581, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 'Survey Equipment - Script - Cast Summon Shade of Hate'),
(3548400, 9, 1, 0, '', 0, 0, 100, 0, 6000, 6000, 0, 0, 0, 11, 67581, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 'Survey Equipment - Script - Cast Summon Shade of Hate'),
(3548400, 9, 2, 0, '', 0, 0, 100, 0, 6000, 6000, 0, 0, 0, 11, 67581, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 'Survey Equipment - Script - Cast Summon Shade of Hate'),
(3548400, 9, 3, 0, '', 0, 0, 100, 0, 4000, 4000, 0, 0, 0, 45, 0, 2, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 'Survey Equipment - Script - Set Data 0 2 (survey complete)');

INSERT INTO `smart_scripts` (`entryorguid`, `source_type`, `id`, `link`, `Difficulties`, `event_type`, `event_phase_mask`, `event_chance`, `event_flags`, `event_param1`, `event_param2`, `event_param3`, `event_param4`, `event_param5`, `action_type`, `action_param1`, `action_param2`, `action_param3`, `action_param4`, `action_param5`, `action_param6`, `target_type`, `target_param1`, `target_param2`, `target_param3`, `target_param4`, `target_x`, `target_y`, `target_z`, `target_o`, `comment`) VALUES
(35503, 0, 0, 1, '', 54, 0, 100, 0, 0, 0, 0, 0, 0, 49, 0, 0, 0, 0, 0, 0, 21, 30, 0, 0, 0, 0, 0, 0, 0, 'Shade of Hate - On Just Summoned - Attack closest player'),
(35503, 0, 1, 0, '', 61, 0, 30, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 'Shade of Hate - Linked - Say'),
(35503, 0, 2, 0, '', 0, 0, 100, 0, 2000, 4500, 12000, 20000, 0, 11, 80819, 0, 0, 0, 0, 0, 2, 0, 0, 0, 0, 0, 0, 0, 0, 'Shade of Hate - In Combat - Cast Burning Hatred'),
(35503, 0, 3, 0, '', 6, 0, 100, 0, 0, 0, 0, 0, 0, 45, 0, 2, 0, 0, 0, 0, 19, 35485, 20, 0, 0, 0, 0, 0, 0, 'Shade of Hate - On Death - Set Data 0 2 on the surveyor'),
(35503, 0, 4, 0, '', 7, 0, 100, 0, 0, 0, 0, 0, 0, 41, 1000, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 'Shade of Hate - On Evade - Despawn'),
(35503, 0, 5, 0, '', 1, 0, 100, 0, 20000, 20000, 20000, 20000, 0, 41, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 'Shade of Hate - Out of Combat 20 s - Despawn');

DELETE FROM `creature_text` WHERE (`CreatureID` = 35485 AND ((`GroupID` = 0 AND `ID` IN (1, 2, 3)) OR (`GroupID` = 1 AND `ID` IN (1, 2)) OR (`GroupID` = 3 AND `ID` IN (1, 2, 3)))) OR (`CreatureID` = 35503 AND `GroupID` = 0 AND `ID` IN (1, 2));
INSERT INTO `creature_text` (`CreatureID`, `GroupID`, `ID`, `Text`, `Type`, `Language`, `Probability`, `Emote`, `Duration`, `Sound`, `BroadcastTextID`, `MinTimer`, `MaxTimer`, `SpellID`, `comment`) VALUES
(35485, 0, 1, 'Don''t botch this - I''m angling for Sr. Grade by the end of the year.', 12, 0, 100, 0, 0, 0, 35838, 0, 0, 0, 'Goblin Surveyor Jr. Grade - summoned'),
(35485, 0, 2, 'Let''s do this thing.', 12, 0, 100, 0, 0, 0, 35839, 0, 0, 0, 'Goblin Surveyor Jr. Grade - summoned'),
(35485, 0, 3, 'I ain''t ''fraid of no ghost!', 12, 0, 100, 0, 0, 0, 35836, 0, 0, 0, 'Goblin Surveyor Jr. Grade - summoned'),
(35485, 1, 1, 'There''s the survey marker!', 12, 0, 100, 0, 0, 0, 35847, 0, 0, 0, 'Goblin Surveyor Jr. Grade - at a marker'),
(35485, 1, 2, 'Here we go - keep those things off of me while I work!', 12, 0, 100, 0, 0, 0, 35848, 0, 0, 0, 'Goblin Surveyor Jr. Grade - at a marker'),
(35485, 3, 1, 'I''ll never make Sr. Grade at this rate...', 12, 0, 100, 0, 0, 0, 35863, 0, 0, 0, 'Goblin Surveyor Jr. Grade - shade killed'),
(35485, 3, 2, 'I''m going to put in for hazard pay.', 12, 0, 100, 0, 0, 0, 35864, 0, 0, 0, 'Goblin Surveyor Jr. Grade - shade killed'),
(35485, 3, 3, '...and stay dead!', 12, 0, 100, 0, 0, 0, 35865, 0, 0, 0, 'Goblin Surveyor Jr. Grade - shade killed'),
(35503, 0, 1, 'Leave ... this ... place ...', 12, 0, 100, 0, 0, 0, 35858, 0, 0, 0, 'Shade of Hate - summoned'),
(35503, 0, 2, 'Turn ... back ...', 12, 0, 100, 0, 0, 0, 35860, 0, 0, 0, 'Shade of Hate - summoned');
UPDATE `creature_text` SET `Emote` = 4 WHERE `CreatureID` = 35485 AND `GroupID` = 2 AND `ID` = 0;

-- Escorting a Surveyor is held only while 14202 is incomplete or complete (status mask 10), no autocast
DELETE FROM `spell_area` WHERE `spell` = 67570;
INSERT INTO `spell_area` (`spell`, `area`, `quest_start`, `quest_end`, `aura_spell`, `racemask`, `classmask`, `active_event`, `gender`, `autocast`, `quest_start_status`, `quest_end_status`) VALUES
(67570, 1234, 14202, 0, 0, 0, 0, 0, 2, 0, 10, 0),
(67570, 4830, 14202, 0, 0, 0, 0, 0, 2, 0, 10, 0);
