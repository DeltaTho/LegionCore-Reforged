-- Eastern Plaguelands, the Noxious Glade: Garginox, the elite flesh giant of Argent Call: The Noxious Glade, is up once, at
-- one of his sniffed spots, and stamps the ground when players close in.
-- Legion: nine spawns of 45681 in area 2270, all standing: 289, 1559, 3324, 5242, 101154 (wander 7), 137414 on the TDB's six
-- distinct spots, plus 344416 (0.0 yd from 3324, the second layer), 39692 (0.0 yd from 3324, phaseMask 2) and 339551 (0.0 yd
-- from 5242, PhaseId of the Light's Hope class-hall phases: a class-hall copy). A player saw up to seven Garginox at once.
-- No AIName: his only spell, War Stomp 60960, is listed with Difficulties '1,3' (CreatureSpell::CanUseInDifficulty, Creature.cpp
-- 63-73: never in the open world), so he only melees.
-- Sourced: TDB 12.1.0 = 4.4.2 hold seven rows of him on these six spots (one mob seen at several points of its round; MoP's
-- spawns dossier S.1 #12) and his SmartAI "War Stomp on close" (0-15 yd, 15-25 s); the quest's comments (2011-05-27,
-- 2011-07-30) and its text speak of one elite patrolling the glade. Ours: one of the six spots at random per respawn (a pool,
-- max 1) instead of a guessed patrol path; pool entry 700139 (free: max pool_template entry 700074).
-- Class-hall content stays untouched: 339551 (PhaseId list of the Light's Hope class-hall phases, 5143 5126 ...) is neither
-- deleted nor pooled; a paladin in one of those phases may see it beside the pooled Garginox, as the class-hall layer has it.
-- Legion rows removed: creature 344416, 39692 (exact copies of 3324, reasons above). Overwritten: creature_template 45681
-- AIName '' -> SmartAI (replaces the generic AI, which casts nothing for him).
DELETE FROM `creature` WHERE (`guid`,`id`) IN ((344416,45681),(39692,45681));
DELETE FROM `pool_creature` WHERE `guid` IN (289,1559,3324,5242,101154,137414) AND `pool_entry`=700139;
DELETE FROM `pool_template` WHERE `entry`=700139;
INSERT INTO `pool_template` (`entry`,`max_limit`,`description`) VALUES (700139,1,'Garginox (45681), Noxious Glade, Eastern Plaguelands');
INSERT INTO `pool_creature` (`guid`,`pool_entry`,`chance`,`description`) VALUES
(289,700139,0,'Garginox'),(1559,700139,0,'Garginox'),(3324,700139,0,'Garginox'),
(5242,700139,0,'Garginox'),(101154,700139,0,'Garginox'),(137414,700139,0,'Garginox');
UPDATE `creature_template` SET `AIName`='SmartAI' WHERE `entry`=45681 AND `ScriptName`='';
DELETE FROM `smart_scripts` WHERE `entryorguid`=45681 AND `source_type`=0 AND `id`=0;
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`Difficulties`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_param4`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(45681,0,0,0,'',9,0,100,0,0,15,15000,25000,0,11,60960,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Garginox - Within 0-15 Range - Cast ''War Stomp''');
