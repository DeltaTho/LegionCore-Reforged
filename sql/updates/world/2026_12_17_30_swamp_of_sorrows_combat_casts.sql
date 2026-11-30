-- Swamp of Sorrows: ten mobs get MoP's combat SmartAI (mop_world smart_scripts) where it adds behaviour the generic AI lacks.
-- legion_lint L19 listed 23 entries as "melee only", but all of them have creature_template_spell lists with the same spells, which
-- the generic AggressorAI (no AIName/ScriptName) already casts on a cd..2*cd timer at any health. The 12 entries whose MoP rows are
-- plain in-combat timers (922, 1088, 45809, 45914, 45934, 45950, 46146, 46365, 46368, 46369, 48248, 48249) stay on it, and so does
-- 866 (the Splinterspear grunt dossier keeps its generic AI). The ten here gain what the generic list cannot do: privateers,
-- bruisers, sentries and the second Stonard Grunt stand and shoot (cast flag 0x40 COMBAT_MOVE) instead of running in, Net and the
-- traps fire only at their range, Sprint and Leaping Rush on aggro, Backstab from behind, Thick Hide below 35 %, Murkdwellers and
-- Enthralled Murlocs flee at 15 % (46367 also Lightning Shield and Wrath), and 51918 gets MoP's Shoot, missing from its list.
-- Events 0 IC, 1 OOC, 2 HEALTH_PCT, 4 AGGRO, 9 RANGE, 16 FRIENDLY_MISSING_BUFF, 67 IS_BEHIND_TARGET, actions 1 TALK, 11 CAST,
-- 25 FLEE_FOR_ASSIST and targets 1 SELF / 2 VICTIM have the same numbers and parameter order in both cores; cast flags 0x02, 0x20,
-- 0x40 likewise. MoP's 46367 flee/say rows sit behind event phase 1, which a creature never enters (phase 0 matches no mask), so
-- they never fired in MoP; here they carry no phase, like 46366. Every spell exists in 7.3.5 with the same effect kinds (spell_diff:
-- only base points scaled). Spells of the old lists that SmartAI no longer casts: 213738 Taste of Blood (46367, a 7.x self aura)
-- and 22910 Immolation Trap (46714, the summon-style twin of 78578). No ScriptName on any entry, no other smart_scripts row.
-- 46367 has no creature_text in Legion: group 0 gets MoP's line (broadcast 1150).
UPDATE `creature_template` SET `AIName` = 'SmartAI' WHERE `entry` IN (45701, 45807, 45825, 45887, 45967, 46190, 46367, 46714, 50837, 51918) AND `ScriptName` = '';
DELETE FROM `smart_scripts` WHERE `entryorguid` IN (45701, 45807, 45825, 45887, 45967, 46190, 46367, 46714, 50837, 51918) AND `source_type` = 0;
INSERT INTO `smart_scripts` (`entryorguid`, `source_type`, `id`, `link`, `Difficulties`, `event_type`, `event_phase_mask`, `event_chance`, `event_flags`, `event_param1`, `event_param2`, `event_param3`, `event_param4`, `event_param5`, `action_type`, `action_param1`, `action_param2`, `action_param3`, `action_param4`, `action_param5`, `action_param6`, `target_type`, `target_param1`, `target_param2`, `target_param3`, `target_param4`, `target_x`, `target_y`, `target_z`, `target_o`, `comment`) VALUES
(45701, 0, 0, 0, '', 0, 0, 100, 0, 2000, 4500, 12000, 16500, 0, 11, 14873, 0, 0, 0, 0, 0, 2, 0, 0, 0, 0, 0, 0, 0, 0, 'Gilblin Stalker - In Combat - Cast ''Sinister Strike'''),
(45701, 0, 1, 0, '', 67, 0, 100, 0, 9000, 12000, 0, 0, 0, 11, 37685, 0, 0, 0, 0, 0, 2, 0, 0, 0, 0, 0, 0, 0, 0, 'Gilblin Stalker - Is Behind Target - Cast ''Backstab'''),
(45807, 0, 0, 0, '', 0, 0, 100, 0, 5000, 5000, 15000, 15000, 0, 11, 48287, 0, 0, 0, 0, 0, 2, 0, 0, 0, 0, 0, 0, 0, 0, 'Sawtooth Crocolisk - In Combat - Cast ''Powerful Bite'''),
(45807, 0, 1, 0, '', 2, 0, 100, 0, 0, 35, 22000, 25000, 0, 11, 87228, 2, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 'Sawtooth Crocolisk - Between 0-35% Health - Cast ''Thick Hide'''),
(45825, 0, 0, 0, '', 4, 0, 100, 1, 0, 0, 0, 0, 0, 11, 66060, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 'Swampstrider - On Aggro - Cast ''Sprint'' (No Repeat)'),
(45825, 0, 1, 0, '', 0, 0, 100, 0, 5000, 5000, 12000, 17500, 0, 11, 81678, 0, 0, 0, 0, 0, 2, 0, 0, 0, 0, 0, 0, 0, 0, 'Swampstrider - In Combat - Cast ''Eye Peck'''),
(45887, 0, 0, 0, '', 0, 0, 100, 0, 0, 0, 2300, 3900, 0, 11, 6660, 64, 0, 0, 0, 0, 2, 0, 0, 0, 0, 0, 0, 0, 0, 'Bogpaddle Privateer - In Combat - Cast ''Shoot'''),
(45887, 0, 1, 0, '', 9, 0, 100, 0, 0, 8, 13600, 14500, 0, 11, 12024, 0, 0, 0, 0, 0, 2, 0, 0, 0, 0, 0, 0, 0, 0, 'Bogpaddle Privateer - Within 0-8 Range - Cast ''Net'''),
(46190, 0, 0, 0, '', 0, 0, 100, 0, 0, 0, 2300, 3900, 0, 11, 6660, 64, 0, 0, 0, 0, 2, 0, 0, 0, 0, 0, 0, 0, 0, 'Bogpaddle Bruiser - In Combat - Cast ''Shoot'''),
(46190, 0, 1, 0, '', 9, 0, 100, 0, 0, 8, 13600, 14500, 0, 11, 12024, 0, 0, 0, 0, 0, 2, 0, 0, 0, 0, 0, 0, 0, 0, 'Bogpaddle Bruiser - Within 0-8 Range - Cast ''Net'''),
(45967, 0, 0, 0, '', 2, 0, 100, 1, 0, 15, 0, 0, 0, 25, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 'Marshfin Murkdweller - Between 0-15% Health - Flee For Assist (No Repeat)'),
(45967, 0, 1, 0, '', 0, 0, 100, 0, 5000, 8000, 17000, 24500, 0, 11, 7357, 0, 0, 0, 0, 0, 2, 0, 0, 0, 0, 0, 0, 0, 0, 'Marshfin Murkdweller - In Combat - Cast ''Poisonous Stab'''),
(46367, 0, 0, 0, '', 1, 0, 100, 0, 500, 1000, 600000, 600000, 0, 11, 12550, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 'Enthralled Murloc - Out of Combat - Cast ''Lightning Shield'''),
(46367, 0, 1, 0, '', 16, 0, 100, 0, 12550, 1, 15000, 30000, 0, 11, 12550, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 'Enthralled Murloc - Friendly Missing Buff - Cast ''Lightning Shield'''),
(46367, 0, 2, 0, '', 0, 0, 100, 0, 0, 0, 3400, 4700, 0, 11, 9739, 64, 0, 0, 0, 0, 2, 0, 0, 0, 0, 0, 0, 0, 0, 'Enthralled Murloc - In Combat - Cast ''Wrath'''),
(46367, 0, 3, 0, '', 2, 0, 100, 1, 0, 15, 0, 0, 0, 25, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 'Enthralled Murloc - Between 0-15% Health - Flee For Assist (No Repeat)'),
(46367, 0, 4, 0, '', 2, 0, 100, 1, 0, 15, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 'Enthralled Murloc - Between 0-15% Health - Say Line 0 (No Repeat)'),
(46714, 0, 0, 0, '', 0, 0, 100, 0, 0, 0, 2300, 3900, 0, 11, 6660, 64, 0, 0, 0, 0, 2, 0, 0, 0, 0, 0, 0, 0, 0, 'Marshtide Sentry - In Combat - Cast ''Shoot'''),
(46714, 0, 1, 0, '', 9, 0, 100, 0, 0, 10, 19000, 25000, 0, 11, 78578, 0, 0, 0, 0, 0, 2, 0, 0, 0, 0, 0, 0, 0, 0, 'Marshtide Sentry - Within 0-10 Range - Cast ''Immolation Trap'''),
(46714, 0, 2, 0, '', 9, 0, 100, 0, 5, 30, 18000, 22000, 0, 11, 80009, 0, 0, 0, 0, 0, 2, 0, 0, 0, 0, 0, 0, 0, 0, 'Marshtide Sentry - Within 5-30 Range - Cast ''Serpent Sting'''),
(46714, 0, 3, 0, '', 9, 0, 100, 0, 5, 30, 10000, 20000, 0, 11, 80012, 0, 0, 0, 0, 0, 2, 0, 0, 0, 0, 0, 0, 0, 0, 'Marshtide Sentry - Within 5-30 Range - Cast ''Chimera Shot'''),
(50837, 0, 0, 0, '', 4, 0, 100, 1, 0, 0, 0, 0, 0, 11, 75002, 0, 0, 0, 0, 0, 2, 0, 0, 0, 0, 0, 0, 0, 0, 'Kash - On Aggro - Cast ''Leaping Rush'' (No Repeat)'),
(51918, 0, 0, 0, '', 0, 0, 100, 0, 2000, 4000, 8000, 12000, 0, 11, 12170, 0, 0, 0, 0, 0, 2, 0, 0, 0, 0, 0, 0, 0, 0, 'Stonard Grunt - In Combat - Cast ''Revenge'''),
(51918, 0, 1, 0, '', 0, 0, 100, 0, 3000, 6000, 15000, 20000, 0, 11, 12169, 32, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 'Stonard Grunt - In Combat - Cast ''Shield Block'''),
(51918, 0, 2, 0, '', 0, 0, 100, 0, 4000, 7000, 12000, 16000, 0, 11, 95826, 0, 0, 0, 0, 0, 2, 0, 0, 0, 0, 0, 0, 0, 0, 'Stonard Grunt - In Combat - Cast ''Shoot''');
DELETE FROM `creature_text` WHERE `CreatureID` = 46367 AND `GroupID` = 0;
INSERT INTO `creature_text` (`CreatureID`, `GroupID`, `ID`, `Text`, `Type`, `Language`, `Probability`, `Emote`, `Duration`, `Sound`, `BroadcastTextID`, `MinTimer`, `MaxTimer`, `SpellID`, `comment`) VALUES
(46367, 0, 0, '%s attempts to run away in fear!', 16, 0, 100, 0, 0, 0, 1150, 0, 0, 0, 'Enthralled Murloc - Combat Flee');
