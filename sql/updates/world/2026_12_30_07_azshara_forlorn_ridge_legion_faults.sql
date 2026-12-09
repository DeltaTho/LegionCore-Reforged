-- Azshara, Forlorn Ridge: Warlord Krellian hits his target, Glix is left alone by the naga, High Priestess Silthera
-- casts her own spells. Legion-only faults found in the C1 triage (no MoP commit).

-- 1. Warlord Krellian 8408 (Military Breakthrough 14470): SmartAI 8408/0/1 cast 15496 Cleave at himself (target 1
--    SELF); Legion lets a caster target itself with an enemy spell (legion_lint L8). TDB 12.1.0 has the same row on
--    SELF, where the core redirects it; mop_world has VICTIM.
UPDATE `smart_scripts` SET `target_type` = 2 WHERE `entryorguid` = 8408 AND `source_type` = 0 AND `id` = 1 AND `action_param1` = 15496;

-- 2. Glix Grindlock 36744: IMMUNE_TO_NPC, as TDB 12.1.0 and mop_world (0x200); Commander Molotov beside him has it.
UPDATE `creature_template` SET `unit_flags` = `unit_flags` | 512 WHERE `entry` = 36744;

-- 3. High Priestess Silthera 36873 (beside the Heart of Arkkoroc, Still Beating Heart 14487): AIName '' with 15
--    never-run UWOW caster-template rows (phase juggling, stop / start moving, a "Say Text at 15% HP" with no
--    creature_text row). She fought on the generic AI. Now the three rows of TDB 12.1.0, which mop_world also has:
--    Holy Smite (cast flag 64: she keeps her distance while casting), Shadow Word: Pain, flee for help once at 15 %
--    (action rows copied from both TDBs, 4.4.2 and 12.1.0, which agree). Legion rows removed: smart_scripts 36873/0/0-14.
--    Not ported: mop_world's "on respawn cast 69456 Subjugation at an Enslaved Son" (ours there, not in TDB; a
--    nearby-entry channel that needs a target condition and a walk on Legion).
DELETE FROM `smart_scripts` WHERE `entryorguid` = 36873 AND `source_type` = 0;
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`Difficulties`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_param4`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(36873,0,0,0,'',0,0,100,0,0,0,3400,4700,0,11,9734,64,0,0,0,0,2,0,0,0,0,0,0,0,0,
 'High Priestess Silthera - In Combat - Cast Holy Smite'),
(36873,0,1,0,'',2,0,100,1,0,15,0,0,0,25,1,0,0,0,0,0,0,0,0,0,0,0,0,0,0,
 'High Priestess Silthera - Between 0-15% Health - Flee For Assist (No Repeat)'),
(36873,0,2,0,'',0,0,100,0,5000,7000,25000,28000,0,11,11639,0,0,0,0,0,2,0,0,0,0,0,0,0,0,
 'High Priestess Silthera - In Combat - Cast Shadow Word: Pain');
UPDATE `creature_template` SET `AIName` = 'SmartAI' WHERE `entry` = 36873;
