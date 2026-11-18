-- The Hinterlands, Rescue OOX-09/HL! (836): the Marauding Owlbeasts of the robot's ambush go for the nearest player, enrage at half
-- health and leave a minute after the fight; a second player can no longer take the quest from a running robot and restart it.
-- Legion (its own escort, kept: 16-point path 7806, lines, credit and lift-off as they are): action list 780600 ids 1-3 summon three
-- 7808 as TEMPSUMMON_MANUAL_DESPAWN (8), so owls a player leaves behind stay for good and pile up three per run; 7808 has no AI
-- (generic AI: Enrage 8599 at full health) and doesn't attack on spawn. The walking robot (a 7806 summoned by the spawn) keeps the
-- template's npcflag 3: a second player can take 836 from it, which runs id 1 on it (a new robot from point 1, the first one gone).
-- Sourced: TDB 4.4.2 and 12.1.0: the owls are summoned TIMED_DESPAWN_OUT_OF_COMBAT, 60 s (creature_summon_groups 7806 group 0);
-- smart_scripts 7808 ids 0-2 (on summon attack the closest player within 50 yd; at 0-50 % cast Enrage once and emote line 0,
-- BroadcastText 1191 "%s goes into a frenzy!", frFR in hotfixes_legion); the robot loses its questgiver flag when the escort starts
-- (780600 id 6, REMOVE_NPC_FLAG). Legion numbers (enum_map, SmartScript.cpp): event 54 JUST_SUMMONED, 2 HEALTH_PCT, 61 LINK;
-- action 49 ATTACK_START, 11 CAST, 1 TALK, 83 REMOVE_NPC_FLAG; target 21 CLOSEST_PLAYER (maxDist), 1 SELF.
-- Ours: the flag removal sits on the walking robot's JUST_SUMMONED chain (Legion's design summons it), and removes 3 (Legion's
-- template adds the gossip flag the TDB template lacks). The spawn's own flags are untouched (it despawns and respawns with them).
-- id 7 links on to id 10 (the walker's unit flags), which 2026_11_19_13 adds; until it does, the link only logs an error.
-- Overwrites Legion rows: smart_scripts 780600 ids 1-3 action_param2/3 (8, 0 -> 4, 60000); smart_scripts 7806 id 5 link (0 -> 7);
-- creature_template 7808 AIName ('' -> SmartAI; only summoned, no spawns). Adds smart_scripts 7806 id 7, 7808 ids 0-2 and
-- creature_text 7808 group 0.
UPDATE `smart_scripts` SET `action_param2`=4,`action_param3`=60000 WHERE `entryorguid`=780600 AND `source_type`=9 AND `id` IN (1,2,3) AND `action_type`=12 AND `action_param1`=7808;
UPDATE `smart_scripts` SET `link`=7 WHERE `entryorguid`=7806 AND `source_type`=0 AND `id`=5;
DELETE FROM `smart_scripts` WHERE `entryorguid`=7806 AND `source_type`=0 AND `id`=7;
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`Difficulties`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_param4`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(7806,0,7,10,'',61,0,100,0,0,0,0,0,0,83,3,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Homing Robot OOX-09/HL - On Link - Remove NPC Flags Gossip and Questgiver');
UPDATE `creature_template` SET `AIName`='SmartAI' WHERE `entry`=7808;
DELETE FROM `smart_scripts` WHERE `entryorguid`=7808 AND `source_type`=0 AND `id` IN (0,1,2);
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`Difficulties`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_param4`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(7808,0,0,0,'',54,0,100,0,0,0,0,0,0,49,0,0,0,0,0,0,21,50,0,0,0,0,0,0,0,'Marauding Owlbeast - On Just Summoned - Start Attacking Closest Player'),
(7808,0,1,2,'',2,0,100,1,0,50,0,0,0,11,8599,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Marauding Owlbeast - Between 0-50% Health - Cast Enrage (No Repeat)'),
(7808,0,2,0,'',61,0,100,0,0,0,0,0,0,1,0,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Marauding Owlbeast - On Link - Say Line 0');
DELETE FROM `creature_text` WHERE `CreatureID`=7808 AND `GroupID`=0;
INSERT INTO `creature_text` (`CreatureID`,`GroupID`,`ID`,`Text`,`Type`,`Language`,`Probability`,`Emote`,`Duration`,`Sound`,`BroadcastTextID`,`MinTimer`,`MaxTimer`,`SpellID`,`comment`) VALUES
(7808,0,0,'%s goes into a frenzy!',16,0,100,0,0,0,1191,0,0,0,'Marauding Owlbeast');
