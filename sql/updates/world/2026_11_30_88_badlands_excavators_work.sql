-- Badlands: the Reliquary and Explorers' League excavators at the Dustwind Dig chip at the rock with their picks.
-- Legion (read 2026-11-22): creature_template_addon 46772 / 46773 emote 0: the 20 + 22 excavators (idle, MovementType 0, no
--   creature_addon rows) stand still with their picks.
-- Sourced: Wowhead 27792 comment [+10] (2011) "at least 10 of them chipping away with their picks"; mop_world template addon emote
--   233 on both. TDB 12.1.0 has emote 0 (no sniffed emote state). 233 is EMOTE_STATE_WORK_MINING in Legion (SharedDefines.h).
--   Legion clears an emote state only at death and when a move spline starts (Unit.cpp:16149, MoveSplineInit.cpp:107-110), so an
--   excavator attacked in melee range would keep mining while it fights: an aggro row sets emote state 0 (ours). The template
--   addon's emote comes back at home after an evade (HomeMovementGenerator.cpp:82) and at respawn.
-- Enums by name, same numbers in Legion: event AGGRO 4; action SET_EMOTE_STATE 17; target SELF 1. Row id 2 (below 50: this
--   section's range of the entries, after 2026_11_30_80's ids 0-1; AIName SmartAI comes from that file).
-- Overwrites: creature_template_addon 46772 and 46773 emote 0 -> 233 (the rest of the rows kept). Inserts smart_scripts
--   (46772, 0, 2) and (46773, 0, 2) (none existed).
UPDATE `creature_template_addon` SET `emote`=233 WHERE `entry` IN (46772,46773) AND `emote`=0;
DELETE FROM `smart_scripts` WHERE `entryorguid` IN (46772,46773) AND `source_type`=0 AND `id`=2;
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`Difficulties`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_param4`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(46772,0,2,0,'',4,0,100,0,0,0,0,0,0,17,0,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Reliquary Excavator - On Aggro - Stop mining (emote state 0)'),
(46773,0,2,0,'',4,0,100,0,0,0,0,0,0,17,0,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Explorers'' League Excavator - On Aggro - Stop mining (emote state 0)');
