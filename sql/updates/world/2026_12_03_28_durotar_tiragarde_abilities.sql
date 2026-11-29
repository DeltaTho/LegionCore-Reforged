-- Durotar, Tiragarde Keep and its beach: the Foaming Sea Elementals, the marines' Ticking Time Bombs and Lieutenant Palliter
-- fight as both TDBs script them.
--
-- 1) Foaming Sea Elemental (39272, Storming the Beaches 25177) and Ticking Time Bomb (42776, summoned by 79726 from Northwatch
--    Marines 39267 and Sergeant Curtis 5809) have Legion smart_scripts rows identical to both TDBs (39272: Water Bolt 32011
--    in combat 2-4.5 s then 12-15 s, Wave Crash 79831 7-9 s then 24-27 s; 42776: on spawn cast Explosion 79728, despawn
--    3 s) but an empty AIName, so the rows never run: the elementals fall back to the generic AI (creature_template_spell on
--    cooldown timers) and a bomb never explodes (generic AI casts only in combat) and stands until its 79726 duration ends.
--    Both TDBs have AIName SmartAI on both. Only AIName changes (ScriptName empty on both).
-- 2) Lieutenant Palliter (39269, From Bad to Worse 25173): Legion's four rows (UWOW, comments "Teniente Palliter") cast
--    Leaping Cleave once per 15 min, Commanding Shout on a 130-140 s combat timer, Shield Bash 7-8 s then every 14 s, and
--    never flex out of combat. Replaced by both TDBs' five rows: out of combat Play Emote 23 (flex: comments 2010-12-04
--    [+12], 2012-04-17 "flexing"), on aggro Commanding Shout 79733 + his line, Leaping Cleave 78894 every 10 s, Shield Bash
--    79732 4-5 s then 12-14 s. His line stays Legion's creature_text group 1 (bt 39476; the TDBs' group 0), so the TALK row
--    names group 1. Removes Legion's smart_scripts 39269 ids 0-3 (reasons above).
UPDATE `creature_template` SET `AIName` = 'SmartAI' WHERE `entry` IN (39272, 42776) AND `ScriptName` = '';
UPDATE `creature_template` SET `AIName` = 'SmartAI' WHERE `entry` = 39269 AND `ScriptName` = '';
DELETE FROM `smart_scripts` WHERE `entryorguid` = 39269 AND `source_type` = 0;
INSERT INTO `smart_scripts` (`entryorguid`, `source_type`, `id`, `link`, `Difficulties`, `event_type`, `event_phase_mask`, `event_chance`, `event_flags`, `event_param1`, `event_param2`, `event_param3`, `event_param4`, `event_param5`, `action_type`, `action_param1`, `action_param2`, `action_param3`, `action_param4`, `action_param5`, `action_param6`, `target_type`, `target_param1`, `target_param2`, `target_param3`, `target_param4`, `target_x`, `target_y`, `target_z`, `target_o`, `comment`) VALUES
(39269,0,0,0,'',1,0,100,0,2000,2000,16000,18000,0,5,23,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Lieutenant Palliter - Out of Combat - Play Emote 23 (flex)'),
(39269,0,1,2,'',4,0,100,0,0,0,0,0,0,11,79733,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Lieutenant Palliter - On Aggro - Cast Commanding Shout'),
(39269,0,2,0,'',61,0,100,0,0,0,0,0,0,1,1,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Lieutenant Palliter - Linked - Say Line 1'),
(39269,0,3,0,'',0,0,100,0,100,100,10000,10000,0,11,78894,0,0,0,0,0,2,0,0,0,0,0,0,0,0,'Lieutenant Palliter - In Combat - Cast Leaping Cleave'),
(39269,0,4,0,'',0,0,100,0,4000,5000,12000,14000,0,11,79732,0,0,0,0,0,2,0,0,0,0,0,0,0,0,'Lieutenant Palliter - In Combat - Cast Shield Bash');
