-- Durotar: the Razor Hill Grunts, Sen'jin Watchers and Kor'kron Deathbringers fight with their abilities, the Kul Tiras
-- Marines shield-bash and flee, and the Burning Blade Apprentices flee for help at low health.
--
-- 1) Razor Hill Grunt 5953 (39 spawns), Sen'jin Watcher 3297 (33) and Kor'kron Deathbringer 42946 (3) have smart_scripts
--    rows in Legion (grunts and watchers: shoot at range, close in when out of range; the grunts also Enrage + emote at 30 % and
--    Cleave; the Deathbringers: Battle Shout on aggro, Cleave) but an empty AIName, so the core never runs them
--    (SmartAI is chosen by AIName only); with no creature_template_spell either, they only melee. Both TDBs (4.4.2 and
--    12.1.0) give each entry these casts under SmartAI. Legion's rows are kept as they are; only AIName is set.
-- 2) Kul Tiras Marine 3129 (2 spawns, Tiragarde Keep) has AIName SmartAI and no rows: it casts nothing. Rows as both TDBs
--    (Shield Bash 11972 on a casting victim and in combat, Flee For Assist at 15 %).
-- 3) Burning Blade Apprentice 3198: Legion has three of both TDBs' four rows; the TDBs' Flee For Assist at 15 % is added
--    as id 3. Legion's id 0 casts Summon Voidwalker 12746 in combat (UPDATE_IC 1/1/9999999) with target NONE, which never
--    casts in Legion (no invoker); it becomes the TDBs' row: out of combat after 3-5 s, once, on itself (overwrites Legion's
--    id 0, which did nothing). Ids 1-2 are scope E's (its draft keeps 3198/1) and stay untouched here.
-- Spells checked in 7.3.5 (spell_diff.py): 11972, 95826, 40505, 8599, 15496 unchanged; 77808 base points only.

UPDATE `creature_template` SET `AIName` = 'SmartAI' WHERE `entry` IN (3297, 5953, 42946) AND `AIName` = '' AND `ScriptName` = '';

-- 4) Kor'kron Deathbringer 42946: its only three spawns stand ~3 yd from three Burning Blade Fanatics 3197 at Skull Rock (both
--    TDBs: the same three pairs, 310681/310684/310688 with 310683/310687/310691, two of them facing their Fanatic). The factions are
--    hostile both ways (FactionTemplate 2664 lists the Burning Blade 429 as enemy; 554's EnemyGroup 7 includes Horde 4), so in
--    Legion they fought on every respawn (the generic AggressorAI before, SmartAI now): a level-12 Deathbringer killed a Fanatic
--    every 2 minutes beside the Skull Rock quest area, the kill gave no player loot or credit, and with the Fanatics' Felblood death
--    row (file _39) each such death would burst Felblood on any player within 6-10 yd. Neither TDB has a sparring row for these
--    entries and no source describes the fight; MoP kept a 5.4 Kor'kron fight there (sparring at 85 %, MoP 2a113fff), which R1
--    leaves out of 7.3.5. Ours: the Deathbringers get UNIT_FLAG_IMMUNE_TO_NPC (0x200), so they and the Fanatics never engage
--    (Unit::_IsValidAttackTarget refuses either way when one side has it and the attacker is not player-controlled); they stand at
--    their sniffed spots as a staged stand-off. Players and their pets fight both as before.
UPDATE `creature_template` SET `unit_flags` = `unit_flags` | 512 WHERE `entry` = 42946;

DELETE FROM `smart_scripts` WHERE `entryorguid` = 3129 AND `source_type` = 0 AND `id` IN (0, 1, 2);
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`Difficulties`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_param4`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(3129,0,0,0,'',13,0,100,0,30000,30000,0,0,0,11,11972,0,0,0,0,0,2,0,0,0,0,0,0,0,0,'Kul Tiras Marine - Victim Casting - Cast Shield Bash'),
(3129,0,1,0,'',0,0,100,0,2000,8000,5000,32000,0,11,11972,0,0,0,0,0,2,0,0,0,0,0,0,0,0,'Kul Tiras Marine - In Combat - Cast Shield Bash'),
(3129,0,2,0,'',2,0,100,1,0,15,0,0,0,25,1,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Kul Tiras Marine - Between 0-15% Health - Flee For Assist (No Repeat)');
UPDATE `creature_template` SET `AIName` = 'SmartAI' WHERE `entry` = 3129 AND `ScriptName` = '';

DELETE FROM `smart_scripts` WHERE `entryorguid` = 3198 AND `source_type` = 0 AND `id` = 3;
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`Difficulties`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_param4`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(3198,0,3,0,'',2,0,100,1,0,15,0,0,0,25,1,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Burning Blade Apprentice - Between 0-15% Health - Flee For Assist (No Repeat)');
UPDATE `smart_scripts` SET `event_type` = 1, `event_flags` = 1, `event_param1` = 3000, `event_param2` = 5000, `event_param3` = 0, `event_param4` = 0,
  `target_type` = 1, `comment` = 'Burning Blade Apprentice - Out of Combat - Cast Summon Voidwalker (No Repeat)'
  WHERE `entryorguid` = 3198 AND `source_type` = 0 AND `id` = 0 AND `action_type` = 11 AND `action_param1` = 12746;
