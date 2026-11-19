-- Western Plaguelands, the second battle for Andorhal (phase 261): the Deathguards and the Defenders, and the Provincial Minutemen
-- and the Opengut Behemoths at the Forsaken camp, hold each other at bay until a player joins in: no NPC takes another below 85% of
-- its health. The mounted War-Captains and Force-Commanders cannot be killed by the soldiers either, and still attack players.
-- Legion before: no NPC-damage cap (no creature_sparring_template). Legion spawned only the Deathguards 44447 and the commanders
-- 44449 / 44450 of this battle; with the Defenders 44448, minutemen 44944 and Behemoths 44946 that 2026_11_20_27 adds, the lines
-- would kill each other off and respawn, so the targets of Supporting the Troops (27085 / 27198) and The Farmers' Militia would come
-- and go, and the War-Captains / Force-Commanders (Ashes to Ashes 27199 / 27086, 3 each) would die to the other side's soldiers
-- without a player. The six entries had no AIName: the generic AI cast their creature_template_spell lists (44447 Might of the
-- Forsaken 85524, 44448 Lordaeron's Call 85525, 44449 / 44450 Rallying Cry 85527, 44944 Boot Toss 85681, 44946 Cleave 40504 +
-- Scourge Hook 50335) on a cd..2cd timer at any health.
-- Sourced: Supporting the Troops 27198 "Our defenders are equally matched with their deathguards"; the abilities and timers of the
-- rows below are both TDBs' (4.4.2 = 12.1.0) SmartAI rows for these entries (hand-written there, not sniffed), unchanged.
-- Ours: reuse of scope A's npc_wpl_andorhal_sparring (2026_11_20_03, wpl_sparring.h: a SmartAI, NPC damage clamped at 85 %, damage
-- from players and their units never touched) on these six entries.
-- The commanders spar too rather than carry MoP's UNIT_FLAG_IMMUNE_TO_NPC (Thassarian's "they do not fight", 27199): in Legion a
-- creature with that flag never starts an attack (Creature::canStartAttack), so they would stand still before players too, who were
-- attacked on sight ("packs of around 3-4", Wowhead 27089, 2010). Not npc_wpl_opengut_behemoth on 44946: its Opengut Cleave
-- one-shots any NPC soldier, and here its soldiers are The Farmers' Militia's eleven minutemen (300 s respawn), which seven
-- Behemoths would keep dead (MoP gave 44946 no script either). Lesser Val'kyr 45239, Forsaken Troopers 45243 and Aradne 45235 keep
-- their AI: in phase 272 no NPC of the other side is with them.
-- Overwrites creature_template AIName '' -> 'SmartAI' and ScriptName '' -> 'npc_wpl_andorhal_sparring' on 44447, 44448, 44449,
-- 44450, 44944, 44946. Inserts smart_scripts 44447 0, 44448 0, 44449 0, 44450 0, 44944 0, 44946 0-1 (none existed).
-- Their creature_template_spell rows stay (unused by SmartAI). Needs scope A's C++ (zone_wpl_andorhal_first.cpp): without it the
-- ScriptName falls back to SmartAI without the cap.
UPDATE `creature_template` SET `AIName` = 'SmartAI', `ScriptName` = 'npc_wpl_andorhal_sparring' WHERE `entry` IN (44447,44448,44449,44450,44944,44946);
DELETE FROM `smart_scripts` WHERE `entryorguid` IN (44447,44448,44449,44450,44944,44946) AND `source_type` = 0;
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`Difficulties`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_param4`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(44447,0,0,0,'',2,0,100,0,0,55,15000,18000,0,11,85524,2,0,0,0,0,1,0,0,0,0,0,0,0,0,'Andorhal Deathguard - At 0-55% HP - Cast Might of the Forsaken'),
(44448,0,0,0,'',2,0,100,0,0,55,15000,18000,0,11,85525,2,0,0,0,0,1,0,0,0,0,0,0,0,0,'Andorhal Defender - At 0-55% HP - Cast Lordaeron''s Call'),
(44449,0,0,0,'',2,0,100,1,0,40,0,0,0,11,85527,2,0,0,0,0,1,0,0,0,0,0,0,0,0,'Deathguard War-Captain - At 0-40% HP - Cast Rallying Cry (once)'),
(44450,0,0,0,'',2,0,100,1,0,40,0,0,0,11,85527,2,0,0,0,0,1,0,0,0,0,0,0,0,0,'Andorhal Force-Commander - At 0-40% HP - Cast Rallying Cry (once)'),
(44944,0,0,0,'',0,0,100,0,5000,8000,12000,15000,0,11,85681,0,0,0,0,0,2,0,0,0,0,0,0,0,0,'Provincial Minuteman - In Combat - Cast Boot Toss'),
(44946,0,0,0,'',0,0,100,0,5000,8000,12000,15000,0,11,40504,0,0,0,0,0,2,0,0,0,0,0,0,0,0,'Opengut Behemoth - In Combat - Cast Cleave'),
(44946,0,1,0,'',9,0,100,0,8,40,10000,12000,0,11,50335,0,0,0,0,0,2,0,0,0,0,0,0,0,0,'Opengut Behemoth - Within 8-40 yd - Cast Scourge Hook');
