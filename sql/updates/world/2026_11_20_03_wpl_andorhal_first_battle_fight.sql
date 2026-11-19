-- Western Plaguelands, the first battle for Andorhal (phase 259): the Desiccated Scourge and the Opengut Behemoths fight the
-- Deathguards and Defenders beside them without end until a player joins in; no NPC takes another below 85% of its health, and a
-- Behemoth fighting a soldier one-shots it with Opengut Cleave (never a player).
-- Legion before: nobody fought. The Scourge's faction 974 is hostile only to players, the soldiers' 2213 / 2202 only to the other
-- faction (7.3.5 FactionTemplate: 974 EnemyGroup 1; 2213 FactionGroup 4 EnemyGroup 2; 2202 FactionGroup 2 EnemyGroup 4), and Legion
-- lets two creatures fight only when one is hostile to the other (Unit::_IsValidAttackTarget, "CvC case"). Legion has no
-- NPC-damage cap (no creature_sparring_template, no static-flag support). The five entries had no AIName: the generic AI cast their
-- creature_template_spell lists (44315 Frostbolt 11538 + Blast Wave 79847; 44316 Shadowed Spear 85644 only; 44562 Cleave 40504 +
-- Scourge Hook 50335; 44326 Might of the Forsaken 85524; 44328 Lordaeron's Call 85525) on a cd..2cd timer at any health.
-- Sourced: Wowhead 27159 "set not to deal damage to them beyond ~80% of their life ... in perpetual conflict until a player or
-- abomination breaks this up", "the abominations will, after a few seconds, use a one-shot ability on horde/alliance NPCs - but never
-- on players"; War Machines 26923 text "throwing my deathguards around like ragdolls"; a retail video (MoP user) of the Behemoths
-- one-shotting soldiers; both TDBs and the 4.3.4 sniff spawn every Scourge 1.7-4.7 yd from a soldier, facing it (Legion = TDB 4.4.2
-- here, spawn for spawn); the abilities and timers of rows 0-1 of 44315 and 44562 and
-- row 0 of 44326 / 44328 are the TDBs' SmartAI (MoP 4fc919e1 / e2f283a5 carry them unchanged). Neither TDB has rows for the Spearman
-- 44316: its row 0 (Shadowed Spear, the only spell of its Legion creature_template_spell list) has LoA's timer (mop_world); LoA's
-- Throw 85746 row is not ported (no source, not in Legion's list).
-- Ours (as MoP): FactionTemplate 1988 for the Scourge and the Behemoths (7.3.5 DB2: Scourge faction 20, monster group, friend 20,
-- EnemyGroup 7 = players + Alliance + Horde: Blizzard's own Scourge-vs-faction template); the out-of-combat attack on the soldier
-- within 5 yd (rows 2-3); the 85% cap and the Opengut Cleave one-shot, which are C++ (npc_wpl_andorhal_sparring,
-- npc_wpl_opengut_behemoth, spell_wpl_opengut_cleave: see the dossier's event brief). MoP's sight filter of the Behemoth is NOT needed
-- here: in phase 259 the Scourge see only what is in 259 with them (WorldObject::InSamePhaseId); players and their units they saw
-- as enemies already under 974.
-- Overwrites creature_template 44315/44316/44562 faction 974 -> 1988, AIName '' -> SmartAI and ScriptName '' -> the scripts on
-- 44315/44316/44326/44328/44562. Inserts smart_scripts 44315 0-3, 44316 0-2, 44326 0, 44328 0, 44562 0-3 (none existed). Their
-- creature_template_spell rows stay (unused by SmartAI). Needs the C++ of the same commit: without it the ScriptNames fall back
-- to SmartAI (no cap: the soldiers and Scourge would kill each other).
UPDATE `creature_template` SET `faction` = 1988 WHERE `entry` IN (44315,44316,44562);
UPDATE `creature_template` SET `AIName` = 'SmartAI', `ScriptName` = 'npc_wpl_andorhal_sparring' WHERE `entry` IN (44315,44316,44326,44328);
UPDATE `creature_template` SET `AIName` = 'SmartAI', `ScriptName` = 'npc_wpl_opengut_behemoth' WHERE `entry` = 44562;
DELETE FROM `smart_scripts` WHERE `entryorguid` IN (44315,44316,44326,44328,44562) AND `source_type` = 0;
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_param4`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(44315,0,0,0,0,0,100,0,0,0,3400,4700,0,11,11538,64,0,0,0,0,2,0,0,0,0,0,0,0,0,'Desiccated Magus - In Combat - Cast Frostbolt'),
(44315,0,1,0,9,0,100,0,0,8,15000,25000,0,11,79847,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Desiccated Magus - Within 0-8 yd - Cast Blast Wave'),
(44315,0,2,0,1,0,100,0,1000,3000,5000,8000,0,49,0,0,0,0,0,0,19,44326,5,0,0,0,0,0,0,'Desiccated Magus - Out of Combat - Attack the Andorhal Deathguard within 5 yd'),
(44315,0,3,0,1,0,100,0,1000,3000,5000,8000,0,49,0,0,0,0,0,0,19,44328,5,0,0,0,0,0,0,'Desiccated Magus - Out of Combat - Attack the Andorhal Defender within 5 yd'),
(44316,0,0,0,1,0,100,0,1000,2000,30000,30000,0,11,85644,32,0,0,0,0,1,0,0,0,0,0,0,0,0,'Desiccated Spearman - Out of Combat - Cast Shadowed Spear'),
(44316,0,1,0,1,0,100,0,1000,3000,5000,8000,0,49,0,0,0,0,0,0,19,44326,5,0,0,0,0,0,0,'Desiccated Spearman - Out of Combat - Attack the Andorhal Deathguard within 5 yd'),
(44316,0,2,0,1,0,100,0,1000,3000,5000,8000,0,49,0,0,0,0,0,0,19,44328,5,0,0,0,0,0,0,'Desiccated Spearman - Out of Combat - Attack the Andorhal Defender within 5 yd'),
(44326,0,0,0,2,0,100,0,0,55,15000,18000,0,11,85524,2,0,0,0,0,1,0,0,0,0,0,0,0,0,'Andorhal Deathguard - At 0-55% HP - Cast Might of the Forsaken'),
(44328,0,0,0,2,0,100,0,0,55,15000,18000,0,11,85525,2,0,0,0,0,1,0,0,0,0,0,0,0,0,'Andorhal Defender - At 0-55% HP - Cast Lordaeron''s Call'),
(44562,0,0,0,0,0,100,0,5000,8000,12000,15000,0,11,40504,0,0,0,0,0,2,0,0,0,0,0,0,0,0,'Opengut Behemoth - In Combat - Cast Cleave'),
(44562,0,1,0,9,0,100,0,8,40,10000,12000,0,11,50335,0,0,0,0,0,2,0,0,0,0,0,0,0,0,'Opengut Behemoth - Within 8-40 yd - Cast Scourge Hook'),
(44562,0,2,0,1,0,100,0,1000,3000,5000,8000,0,49,0,0,0,0,0,0,19,44326,5,0,0,0,0,0,0,'Opengut Behemoth - Out of Combat - Attack the Andorhal Deathguard within 5 yd'),
(44562,0,3,0,1,0,100,0,1000,3000,5000,8000,0,49,0,0,0,0,0,0,19,44328,5,0,0,0,0,0,0,'Opengut Behemoth - Out of Combat - Attack the Andorhal Defender within 5 yd');
DELETE FROM `spell_script_names` WHERE `spell_id` = 83136 AND `ScriptName` = 'spell_wpl_opengut_cleave';
INSERT INTO `spell_script_names` (`spell_id`,`ScriptName`) VALUES (83136,'spell_wpl_opengut_cleave');
